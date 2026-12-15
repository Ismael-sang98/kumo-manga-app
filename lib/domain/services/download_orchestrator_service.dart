import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/domain/services/storage_eviction_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/services/download_storage.dart';

typedef DownloadChangeCallback = void Function();

/// Persisted download orchestrator backed by Drift (`download_tasks` and
/// `downloaded_chapters`), supporting incremental page-by-page resume,
/// Wi-Fi Only gating, startup reconciliation, and protected LRU eviction.
class DownloadOrchestratorService {
  DownloadOrchestratorService({
    required DownloadRepository repository,
    required DownloadStorage storage,
    required ConnectivityAdapter connectivityAdapter,
    http.Client? client,
    StorageEvictionService? evictionService,
    this.requestTimeout = const Duration(seconds: 20),
    this.onStateChanged,
    DateTime Function()? clock,
  }) : _repository = repository, // ignore: prefer_initializing_formals
       _storage = storage, // ignore: prefer_initializing_formals
       _connectivity = connectivityAdapter,
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       _evictionService = evictionService ?? const StorageEvictionService(),
       _clock = clock ?? _utcNow {
    _connectivitySub = _connectivity.onStatusChanged.listen(
      _onConnectivityChanged,
    );
  }

  static const String waitingForWifiCode = 'waitingForWifi';
  static const String waitingForWifiMessage = 'En attente de Wi-Fi';

  final DownloadRepository _repository;
  final DownloadStorage _storage;
  final ConnectivityAdapter _connectivity;
  final http.Client _client;
  final bool _ownsClient;
  final StorageEvictionService _evictionService;
  final Duration requestTimeout;
  final DownloadChangeCallback? onStateChanged;
  final DateTime Function() _clock;

  StreamSubscription<NetworkStatus>? _connectivitySub;
  bool _wifiOnly = false;
  int _maxStorageLimitGb = 0;
  bool _isProcessing = false;
  bool _quotaExceeded = false;
  final Set<String> _pausedTaskIds = <String>{};
  final Set<String> _canceledTaskIds = <String>{};

  static DateTime _utcNow() => DateTime.now().toUtc();

  bool get wifiOnly => _wifiOnly;
  int get maxStorageLimitGb => _maxStorageLimitGb;
  bool get quotaExceeded => _quotaExceeded;

  void updateSettings({bool? wifiOnly, int? maxStorageLimitGb}) {
    final prevWifiOnly = _wifiOnly;
    if (wifiOnly != null) _wifiOnly = wifiOnly;
    if (maxStorageLimitGb != null) _maxStorageLimitGb = maxStorageLimitGb;
    if (prevWifiOnly && !_wifiOnly) {
      unawaited(_resumeWifiWaitingTasks());
    }
  }

  /// Reconciles persisted state after app restart:
  /// - Resets any interrupted `downloading`/`preparing` tasks back to `pending`.
  /// - Marks completed chapters with missing local pages as `incomplete`.
  Future<void> reconcileOnStartup() async {
    final tasks = await _repository.getAllTasks();
    for (final task in tasks) {
      if (task.status == DownloadTaskStatus.downloading ||
          task.status == DownloadTaskStatus.preparing) {
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.pending,
          progress: task.progress,
          downloadedPages: task.downloadedPages,
        );
      }
    }

    final chapters = await _repository.getAllDownloadedChapters();
    for (final record in chapters) {
      if (record.manifestStatus != ManifestStatus.completed) continue;
      var present = 0;
      for (var i = 0; i < record.expectedPages; i++) {
        final path = await _storage.findPage(
          record.mangaId.toString(),
          record.chapter.id,
          i,
          legacyIndex: record.chapter.sourceIndex,
        );
        if (path != null) present++;
      }
      if (present < record.expectedPages) {
        final existingManga = AnilistManga(
          id: record.mangaId,
          titleRomaji: 'Manga #${record.mangaId}',
          coverUrl: '',
          bannerUrl: '',
          description: '',
          genres: const <String>[],
          format: 'MANGA',
          status: 'RELEASING',
        );
        await _repository.upsertDownloadedChapter(
          manga: existingManga,
          chapter: record.chapter,
          expectedPages: record.expectedPages,
          presentPages: present,
          totalSizeBytes: record.totalSizeBytes,
          manifestStatus: ManifestStatus.incomplete,
          sourceId: record.sourceId,
          isProtected: record.isProtected,
          downloadedAt: record.downloadedAt,
          lastAccessedAt: record.lastAccessedAt,
        );
      }
    }
    onStateChanged?.call();
  }

  Future<String> enqueue({
    required AnilistManga manga,
    required MangaChapter chapter,
    bool autoStart = true,
  }) async {
    final taskId = await _repository.upsertTask(
      manga: manga,
      chapter: chapter,
      sourceId: chapter.sourceId,
      status: DownloadTaskStatus.pending,
      progress: 0.0,
      downloadedPages: 0,
      totalPages: chapter.pageUrls.length,
    );
    _pausedTaskIds.remove(taskId);
    _canceledTaskIds.remove(taskId);
    onStateChanged?.call();
    if (autoStart) {
      await processQueue();
    }
    return taskId;
  }

  Future<void> pauseTask(String taskId) async {
    _pausedTaskIds.add(taskId);
    final tasks = await _repository.getAllTasks();
    final task = tasks.where((t) => t.taskId == taskId).firstOrNull;
    if (task != null) {
      await _repository.updateTaskProgress(
        taskId: taskId,
        status: DownloadTaskStatus.paused,
        progress: task.progress,
        downloadedPages: task.downloadedPages,
      );
      onStateChanged?.call();
    }
  }

  Future<void> resumeTask(String taskId, {bool autoStart = true}) async {
    _pausedTaskIds.remove(taskId);
    _canceledTaskIds.remove(taskId);
    final tasks = await _repository.getAllTasks();
    final task = tasks.where((t) => t.taskId == taskId).firstOrNull;
    if (task != null) {
      await _repository.updateTaskProgress(
        taskId: taskId,
        status: DownloadTaskStatus.pending,
        progress: task.progress,
        downloadedPages: task.downloadedPages,
      );
      onStateChanged?.call();
      if (autoStart) {
        await processQueue();
      }
    }
  }

  Future<void> cancelTask(String taskId) async {
    _canceledTaskIds.add(taskId);
    _pausedTaskIds.remove(taskId);
    await _repository.deleteTask(taskId);
    onStateChanged?.call();
  }

  Future<void> setChapterProtected(
    int mangaId,
    String chapterId,
    bool isProtected,
  ) async {
    await _repository.setChapterProtected(mangaId, chapterId, isProtected);
    onStateChanged?.call();
  }

  Future<void> touchChapterAccess(int mangaId, String chapterId) async {
    await _repository.touchChapterLastAccessed(
      mangaId,
      chapterId,
      accessedAt: _clock(),
    );
  }

  Future<void> processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      while (true) {
        final pending = await _repository.getTasksByStatuses(const {
          DownloadTaskStatus.pending,
        });
        if (pending.isEmpty) break;

        final network = await _connectivity.currentStatus();
        if (!network.isOnline) break;
        if (_wifiOnly && !network.isWifi) {
          for (final task in pending) {
            await _repository.updateTaskProgress(
              taskId: task.taskId,
              status: DownloadTaskStatus.paused,
              progress: task.progress,
              downloadedPages: task.downloadedPages,
              errorCode: waitingForWifiCode,
              errorMessage: waitingForWifiMessage,
            );
          }
          onStateChanged?.call();
          break;
        }

        final task = pending.first;
        await _executeTask(task);
      }
    } finally {
      _isProcessing = false;
      onStateChanged?.call();
    }
  }

  Future<void> _executeTask(PersistedDownloadTaskRecord task) async {
    final mangaIdStr = task.manga.id.toString();
    final pageUrls = task.chapter.pageUrls;
    if (pageUrls.isEmpty) {
      await _repository.updateTaskProgress(
        taskId: task.taskId,
        status: DownloadTaskStatus.failed,
        progress: 0.0,
        downloadedPages: 0,
        errorMessage: 'Aucune page disponible pour ce chapitre.',
      );
      return;
    }

    await _storage.prepareChapter(mangaIdStr, task.chapter.id);
    await _repository.updateTaskProgress(
      taskId: task.taskId,
      status: DownloadTaskStatus.downloading,
      progress: task.progress,
      downloadedPages: task.downloadedPages,
    );
    onStateChanged?.call();

    var completedPages = 0;
    var totalBytes = 0;

    for (var i = 0; i < pageUrls.length; i++) {
      if (_canceledTaskIds.contains(task.taskId)) {
        await _repository.deleteTask(task.taskId);
        return;
      }
      if (_pausedTaskIds.contains(task.taskId)) {
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.paused,
          progress: completedPages / pageUrls.length,
          downloadedPages: completedPages,
        );
        return;
      }

      final net = await _connectivity.currentStatus();
      if (_wifiOnly && !net.isWifi) {
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.paused,
          progress: completedPages / pageUrls.length,
          downloadedPages: completedPages,
          errorCode: waitingForWifiCode,
          errorMessage: waitingForWifiMessage,
        );
        return;
      }

      // Incremental resume: skip pages already present on disk.
      final existingPath = await _storage.findPage(
        mangaIdStr,
        task.chapter.id,
        i,
        legacyIndex: task.chapter.sourceIndex,
      );
      if (existingPath != null) {
        completedPages++;
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.downloading,
          progress: completedPages / pageUrls.length,
          downloadedPages: completedPages,
        );
        continue;
      }

      try {
        final response = await _client
            .get(pageUrls[i], headers: task.chapter.headers)
            .timeout(requestTimeout);
        if (response.statusCode < 200 ||
            response.statusCode >= 300 ||
            response.bodyBytes.isEmpty) {
          throw Exception('HTTP ${response.statusCode}');
        }
        await _storage.writePage(
          mangaIdStr,
          task.chapter.id,
          i,
          response.bodyBytes,
        );
        totalBytes += response.bodyBytes.length;
        completedPages++;
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.downloading,
          progress: completedPages / pageUrls.length,
          downloadedPages: completedPages,
        );
        onStateChanged?.call();
      } catch (error) {
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.failed,
          progress: completedPages / pageUrls.length,
          downloadedPages: completedPages,
          errorMessage: 'Erreur page ${i + 1} : $error',
        );
        return;
      }
    }

    final storageSize = await _storage.getChapterSize(
      mangaIdStr,
      task.chapter.id,
    );
    final finalSize = storageSize > 0 ? storageSize : totalBytes;
    final now = _clock();
    await _repository.upsertDownloadedChapter(
      manga: task.manga,
      chapter: task.chapter,
      expectedPages: pageUrls.length,
      presentPages: completedPages,
      totalSizeBytes: finalSize,
      manifestStatus: ManifestStatus.completed,
      sourceId: task.sourceId,
      isProtected: task.isProtected,
      downloadedAt: now,
      lastAccessedAt: now,
    );
    onStateChanged?.call();
  }

  /// Executes Formula 5 quota eviction on Drift `downloaded_chapters` & disk.
  Future<EvictionPlan> runQuotaEviction({
    required Set<String> readChapterKeys,
    int? overrideLimitBytes,
  }) async {
    final limitBytes =
        overrideLimitBytes ??
        (_maxStorageLimitGb * StorageEvictionService.bytesPerGb);
    final all = await _repository.getAllDownloadedChapters();
    final candidates = all
        .map(
          (r) => EvictionCandidate(
            mangaId: r.mangaId,
            chapterId: r.chapter.id,
            sizeBytes: r.totalSizeBytes,
            isProtected: r.isProtected,
            isRead: readChapterKeys.contains('${r.mangaId}::${r.chapter.id}'),
            lastAccessedAt: r.lastAccessedAt,
            chapterSortOrder:
                r.chapter.numericNumber ?? r.chapter.sourceIndex.toDouble(),
          ),
        )
        .toList(growable: false);

    final plan = _evictionService.planQuotaEviction(
      candidates: candidates,
      limitBytes: limitBytes,
    );

    for (final victim in plan.toEvict) {
      await _storage.deleteChapter(victim.mangaId.toString(), victim.chapterId);
      await _repository.deleteDownloadedChapter(
        victim.mangaId,
        victim.chapterId,
      );
    }

    _quotaExceeded = plan.quotaStillExceeded;
    onStateChanged?.call();
    return plan;
  }

  /// Executes `afterRead` / `delayed 24h` auto-cleanup honoring `keepLastChapters`.
  Future<List<EvictionCandidate>> runAutoCleanup({
    required int autoCleanupMode,
    required int keepLastChapters,
    required Map<String, DateTime> readAtByChapterKey,
  }) async {
    final all = await _repository.getAllDownloadedChapters();
    final candidates = all
        .map((r) {
          final key = '${r.mangaId}::${r.chapter.id}';
          final readAt = readAtByChapterKey[key];
          return EvictionCandidate(
            mangaId: r.mangaId,
            chapterId: r.chapter.id,
            sizeBytes: r.totalSizeBytes,
            isProtected: r.isProtected,
            isRead: readAt != null,
            lastAccessedAt: r.lastAccessedAt,
            readAt: readAt,
            chapterSortOrder:
                r.chapter.numericNumber ?? r.chapter.sourceIndex.toDouble(),
          );
        })
        .toList(growable: false);

    final toClean = _evictionService.planAutoCleanup(
      candidates: candidates,
      autoCleanupMode: autoCleanupMode,
      keepLastChapters: keepLastChapters,
      now: _clock(),
    );

    for (final victim in toClean) {
      await _storage.deleteChapter(victim.mangaId.toString(), victim.chapterId);
      await _repository.deleteDownloadedChapter(
        victim.mangaId,
        victim.chapterId,
      );
    }
    if (toClean.isNotEmpty) {
      onStateChanged?.call();
    }
    return toClean;
  }

  void _onConnectivityChanged(NetworkStatus status) {
    if (_wifiOnly && !status.isWifi) {
      unawaited(_pauseActiveForWifi());
    } else if (status.isOnline && (!_wifiOnly || status.isWifi)) {
      unawaited(_resumeWifiWaitingTasks());
    }
  }

  Future<void> _pauseActiveForWifi() async {
    final active = await _repository.getTasksByStatuses(const {
      DownloadTaskStatus.pending,
      DownloadTaskStatus.preparing,
      DownloadTaskStatus.downloading,
    });
    for (final task in active) {
      await _repository.updateTaskProgress(
        taskId: task.taskId,
        status: DownloadTaskStatus.paused,
        progress: task.progress,
        downloadedPages: task.downloadedPages,
        errorCode: waitingForWifiCode,
        errorMessage: waitingForWifiMessage,
      );
    }
    if (active.isNotEmpty) onStateChanged?.call();
  }

  Future<void> _resumeWifiWaitingTasks() async {
    final paused = await _repository.getTasksByStatuses(const {
      DownloadTaskStatus.paused,
    });
    var resumedAny = false;
    for (final task in paused) {
      if (task.errorCode == waitingForWifiCode) {
        await _repository.updateTaskProgress(
          taskId: task.taskId,
          status: DownloadTaskStatus.pending,
          progress: task.progress,
          downloadedPages: task.downloadedPages,
        );
        resumedAny = true;
      }
    }
    if (resumedAny) {
      onStateChanged?.call();
      await processQueue();
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
    if (_ownsClient) _client.close();
  }
}

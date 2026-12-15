import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/models/offline_download.dart';
import 'package:manga_app/services/download_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

mixin DownloadManagerMixin on ChangeNotifier {
  DownloadStorage get downloadStorage;
  http.Client get client;
  Duration get downloadTimeout;
  SharedPreferences? get preferences;
  bool get areDownloadsSupported => downloadStorage.isSupported;

  final Map<String, OfflineMangaDownload> offlineDownloads = {};
  final List<DownloadTask> downloadQueue = [];
  bool _isQueueProcessing = false;
  int maxConcurrentDownloads = 3;

  void safeNotifyListeners() {
    notifyListeners();
  }

  /// Progression page par page : au plus ~6 rafraîchissements/s, quel que
  /// soit le nombre de téléchargements parallèles. Sans cela, chaque page
  /// reconstruisait la fiche, la Bibliothèque et l'Accueil (saccades au
  /// défilement pendant un lot de chapitres). Sans minuterie : la dernière
  /// page et les changements de statut notifient toujours.
  static const Duration progressNotifyInterval = Duration(milliseconds: 160);
  final Stopwatch _progressClock = Stopwatch();

  void _notifyProgress({required bool force}) {
    if (force ||
        !_progressClock.isRunning ||
        _progressClock.elapsed >= progressNotifyInterval) {
      _progressClock
        ..reset()
        ..start();
      safeNotifyListeners();
    }
  }

  Future<void> initDownloadManager() async {
    final raw = preferences?.getString('offline_download_manifest_v1');
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded.whereType<Map<Object?, Object?>>()) {
            final download = OfflineMangaDownload.fromJson(
              Map<String, dynamic>.from(item),
            );
            if (download.chapters.isNotEmpty) {
              offlineDownloads[download.manga.id.toString()] = download;
            }
          }
        }
      } catch (error) {
        debugPrint('Offline manifest ignored because it is invalid: $error');
      }
    }
  }

  // Keys
  String downloadKey(String mangaId, MangaChapter chapter) =>
      '$mangaId::${chapter.id}';

  bool isChapterDownloaded(String mangaId, MangaChapter chapter) {
    final downloads = offlineDownloads[mangaId];
    if (downloads == null) return false;
    return downloads.chapters.any((c) => c.id == chapter.id);
  }

  bool isChapterDownloading(String mangaId, MangaChapter chapter) {
    return downloadQueue.any(
      (t) =>
          t.manga.id.toString() == mangaId &&
          t.chapter.id == chapter.id &&
          (t.status == DownloadTaskStatus.downloading ||
              t.status == DownloadTaskStatus.pending ||
              t.status == DownloadTaskStatus.preparing),
    );
  }

  DownloadTask? getDownloadTask(String mangaId, MangaChapter chapter) {
    return downloadQueue
        .where(
          (t) => t.manga.id.toString() == mangaId && t.chapter.id == chapter.id,
        )
        .firstOrNull;
  }

  Future<void> enqueueDownload(AnilistManga manga, MangaChapter chapter) async {
    if (!areDownloadsSupported) return;
    if (isChapterDownloaded(manga.id.toString(), chapter)) return;

    final existing = getDownloadTask(manga.id.toString(), chapter);
    if (existing != null &&
        existing.status != DownloadTaskStatus.failed &&
        existing.status != DownloadTaskStatus.canceled) {
      return;
    }

    if (existing != null) {
      existing.status = DownloadTaskStatus.pending;
      existing.error = null;
      existing.progress = 0;
      existing.queuedAt = DateTime.now();
    } else {
      downloadQueue.add(DownloadTask(manga: manga, chapter: chapter));
    }

    safeNotifyListeners();
    _processQueue();
  }

  Future<void> pauseDownload(String mangaId, MangaChapter chapter) async {
    final task = getDownloadTask(mangaId, chapter);
    if (task != null &&
        (task.status == DownloadTaskStatus.downloading ||
            task.status == DownloadTaskStatus.pending)) {
      task.status = DownloadTaskStatus.paused;
      safeNotifyListeners();
    }
  }

  Future<void> resumeDownload(String mangaId, MangaChapter chapter) async {
    final task = getDownloadTask(mangaId, chapter);
    if (task != null &&
        (task.status == DownloadTaskStatus.paused ||
            task.status == DownloadTaskStatus.failed)) {
      task.status = DownloadTaskStatus.pending;
      task.error = null;
      safeNotifyListeners();
      _processQueue();
    }
  }

  Future<void> cancelDownload(String mangaId, MangaChapter chapter) async {
    final task = getDownloadTask(mangaId, chapter);
    if (task != null) {
      task.status = DownloadTaskStatus.canceled;
      downloadQueue.remove(task);
      safeNotifyListeners();
    }
  }

  Future<bool> deleteDownloadedChapter(
    String mangaId,
    MangaChapter chapter,
  ) async {
    if (!isChapterDownloaded(mangaId, chapter)) return false;
    try {
      await downloadStorage.deleteChapter(
        mangaId,
        chapter.id,
        legacyIndex: chapter.sourceIndex,
      );
      final existing = offlineDownloads[mangaId];
      if (existing != null) {
        final remaining = existing.chapters
            .where((item) => item.id != chapter.id)
            .toList(growable: false);
        if (remaining.isEmpty) {
          offlineDownloads.remove(mangaId);
        } else {
          final newSize = await downloadStorage.getMangaSize(mangaId);
          offlineDownloads[mangaId] = OfflineMangaDownload(
            manga: existing.manga,
            chapters: List.unmodifiable(remaining),
            totalSize: newSize,
          );
        }
      }
      await persistOfflineDownloads();
      safeNotifyListeners();
      return true;
    } catch (error) {
      debugPrint('Downloaded chapter deletion failed: $error');
      return false;
    }
  }

  Future<void> _processQueue() async {
    if (_isQueueProcessing) return;
    _isQueueProcessing = true;

    try {
      while (true) {
        final activeTasks = downloadQueue
            .where((t) => t.status == DownloadTaskStatus.downloading)
            .length;
        if (activeTasks >= maxConcurrentDownloads) break;

        final nextTasks = downloadQueue
            .where((t) => t.status == DownloadTaskStatus.pending)
            .toList();
        if (nextTasks.isEmpty) break;

        final nextTask = nextTasks.first;
        _startDownloadTask(nextTask); // run async
      }
    } finally {
      _isQueueProcessing = false;
    }
  }

  Future<void> _startDownloadTask(DownloadTask task) async {
    task.status = DownloadTaskStatus.preparing;
    safeNotifyListeners();
    final mangaId = task.manga.id.toString();
    final chapter = task.chapter;

    if (chapter.pageUrls.isEmpty) {
      task.status = DownloadTaskStatus.failed;
      task.error = 'Ce chapitre ne contient aucune page.';
      safeNotifyListeners();
      _processQueue();
      return;
    }

    try {
      task.status = DownloadTaskStatus.downloading;
      safeNotifyListeners();
      await downloadStorage.prepareChapter(mangaId, chapter.id);

      int downloadedPages = 0;

      for (var index = 0; index < chapter.pageUrls.length; index++) {
        // Handle pause/cancel gracefully
        if (task.status == DownloadTaskStatus.paused ||
            task.status == DownloadTaskStatus.canceled) {
          _processQueue();
          return;
        }

        final response = await client
            .get(chapter.pageUrls[index], headers: chapter.headers)
            .timeout(downloadTimeout);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw http.ClientException(
            'Page ${index + 1} indisponible (${response.statusCode}).',
            chapter.pageUrls[index],
          );
        }
        await downloadStorage.writePage(
          mangaId,
          chapter.id,
          index,
          response.bodyBytes,
        );
        downloadedPages++;
        task.progress = downloadedPages / chapter.pageUrls.length;
        _notifyProgress(force: downloadedPages == chapter.pageUrls.length);
      }

      // Finalize
      final chapterSize = await downloadStorage.getChapterSize(
        mangaId,
        chapter.id,
      );
      final manifest = DownloadManifest(
        mangaId: mangaId,
        chapterId: chapter.id,
        title: chapter.title,
        expectedPages: chapter.pageUrls.length,
        presentPages: downloadedPages,
        totalSize: chapterSize,
        downloadDate: DateTime.now(),
        status: ManifestStatus.completed,
      );
      await downloadStorage.writeManifest(manifest);

      task.status = DownloadTaskStatus.completed;
      downloadQueue.remove(task);

      // Add to offline library
      final existing = offlineDownloads[mangaId];
      final chapters = <MangaChapter>[
        ...?existing?.chapters.where((item) => item.id != chapter.id),
        chapter,
      ]..sort((left, right) => right.sourceIndex.compareTo(left.sourceIndex));

      final mangaSize = await downloadStorage.getMangaSize(mangaId);
      offlineDownloads[mangaId] = OfflineMangaDownload(
        manga: task.manga,
        chapters: List.unmodifiable(chapters),
        totalSize: mangaSize,
      );

      await persistOfflineDownloads();
      await enforceStorageLimit();
      safeNotifyListeners();
    } catch (error) {
      if (error is TimeoutException) {
        task.error = 'Le téléchargement a expiré.';
      } else {
        task.error = 'Échec du téléchargement.';
      }
      task.status = DownloadTaskStatus.failed;
      debugPrint('Download failed for ${task.id}: $error');
      safeNotifyListeners();
    } finally {
      if (task.status == DownloadTaskStatus.failed ||
          task.status == DownloadTaskStatus.canceled) {
        // cleanup incomplete files to avoid garbage
        await downloadStorage.deleteChapter(mangaId, chapter.id);
      }
      _processQueue();
    }
  }

  Future<void> persistOfflineDownloads() async {
    await preferences?.setString(
      'offline_download_manifest_v1',
      jsonEncode(
        offlineDownloads.values.map((d) => d.toJson()).toList(growable: false),
      ),
    );
  }

  Future<void> validateDownloads() async {
    // Implement startup validation logic
    await downloadStorage.cleanOrphans();
  }

  Future<void> enforceStorageLimit() async {
    final limitGB = preferences?.getInt('max_storage_limit_gb') ?? 0;
    if (limitGB <= 0) return; // unlimited
    final limitBytes = limitGB * 1024 * 1024 * 1024;

    int currentBytes = 0;
    for (final manga in offlineDownloads.values) {
      currentBytes += manga.totalSize;
    }

    if (currentBytes <= limitBytes) return;

    // We need to delete oldest chapters until we are under the limit
    final allChapters = <MapEntry<String, MangaChapter>>[];
    for (final entry in offlineDownloads.entries) {
      for (final chapter in entry.value.chapters) {
        allChapters.add(MapEntry(entry.key, chapter));
      }
    }

    for (final entry in allChapters) {
      await deleteDownloadedChapter(entry.key, entry.value);

      int newBytes = 0;
      for (final m in offlineDownloads.values) {
        newBytes += m.totalSize;
      }
      if (newBytes <= limitBytes) break;
    }
  }

  // --- Legacy UI Shims (to maintain compatibility with existing UI) ---

  List<MangaChapter> downloadedChaptersFor(String mangaId) {
    return offlineDownloads[mangaId]?.chapters ?? const [];
  }

  double? chapterDownloadProgress(String mangaId, MangaChapter chapter) {
    final task = getDownloadTask(mangaId, chapter);
    if (task == null) return null;
    return task.progress;
  }

  String? chapterDownloadError(String mangaId, MangaChapter chapter) {
    final task = getDownloadTask(mangaId, chapter);
    if (task == null) return null;
    return task.error;
  }

  Future<bool> downloadChapter({
    required AnilistManga manga,
    required MangaChapter chapter,
  }) async {
    await enqueueDownload(manga, chapter);
    return true; // We return true to indicate it was queued successfully
  }

  Future<String?> getLocalPagePath(
    String mangaId,
    MangaChapter chapter,
    int pageIndex,
  ) async {
    if (!isChapterDownloaded(mangaId, chapter)) return null;
    return downloadStorage.findPage(
      mangaId,
      chapter.id,
      pageIndex,
      legacyIndex: chapter.sourceIndex,
    );
  }

  Future<void> registerDownloadedMetadata(
    AnilistManga manga,
    Iterable<MangaChapter> chapters,
  ) async {
    // Same logic as before to recover metadata for legacy downloaded chapters
    final mangaId = manga.id.toString();
    final existing = offlineDownloads[mangaId];
    final knownIds = existing?.chapters.map((c) => c.id).toSet() ?? <String>{};
    final recovered = <MangaChapter>[];
    for (final chapter in chapters) {
      if (knownIds.contains(chapter.id)) continue;
      var complete = true;
      for (var index = 0; index < chapter.pageUrls.length; index++) {
        if (await downloadStorage.findPage(
              mangaId,
              chapter.id,
              index,
              legacyIndex: chapter.sourceIndex,
            ) ==
            null) {
          complete = false;
          break;
        }
      }
      if (complete) recovered.add(chapter);
    }
    if (recovered.isEmpty) return;
    final merged = <MangaChapter>[...?existing?.chapters, ...recovered]
      ..sort((left, right) => right.sourceIndex.compareTo(left.sourceIndex));
    final newSize = await downloadStorage.getMangaSize(mangaId);
    offlineDownloads[mangaId] = OfflineMangaDownload(
      manga: manga,
      chapters: List.unmodifiable(merged),
      totalSize: newSize,
    );
    await persistOfflineDownloads();
    safeNotifyListeners();
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/domain/services/download_orchestrator_service.dart';
import 'package:manga_app/models/download_task.dart';

/// UI state provider exposing persisted download queue, protected chapter
/// flags, active badge count, and quota status (`ERR_STORAGE_QUOTA_EXCEEDED`).
class DownloadProvider extends ChangeNotifier {
  DownloadProvider({
    DownloadRepository? repository,
    DownloadOrchestratorService? orchestrator,
  }) : _repository = repository, // ignore: prefer_initializing_formals
       // ignore: prefer_initializing_formals
       _orchestrator = orchestrator {
    initialized = _refresh();
  }

  final DownloadRepository? _repository;
  final DownloadOrchestratorService? _orchestrator;

  late final Future<void> initialized;
  List<PersistedDownloadTaskRecord> _tasks = const [];
  final Set<String> _protectedChapterKeys = <String>{};
  int _totalDownloadedBytes = 0;
  bool _disposed = false;

  List<PersistedDownloadTaskRecord> get tasks => List.unmodifiable(_tasks);
  int get totalDownloadedBytes => _totalDownloadedBytes;
  bool get quotaExceeded => _orchestrator?.quotaExceeded ?? false;
  bool get isWaitingForWifi => _tasks.any(
    (t) =>
        t.status == DownloadTaskStatus.paused &&
        t.errorCode == DownloadOrchestratorService.waitingForWifiCode,
  );
  int get activeTaskCount => _tasks
      .where(
        (t) =>
            t.status == DownloadTaskStatus.pending ||
            t.status == DownloadTaskStatus.preparing ||
            t.status == DownloadTaskStatus.downloading,
      )
      .length;

  bool isChapterProtected(int mangaId, String chapterId) =>
      _protectedChapterKeys.contains('$mangaId::$chapterId');

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final repo = _repository;
    if (repo == null) return;
    _tasks = await repo.getAllTasks();
    _totalDownloadedBytes = await repo.getTotalDownloadedSizeBytes();
    final chapters = await repo.getAllDownloadedChapters();
    _protectedChapterKeys
      ..clear()
      ..addAll(
        chapters
            .where((c) => c.isProtected)
            .map((c) => '${c.mangaId}::${c.chapter.id}'),
      );
    _safeNotifyListeners();
  }

  void syncSettings({required bool wifiOnly, required int maxStorageLimitGb}) {
    _orchestrator?.updateSettings(
      wifiOnly: wifiOnly,
      maxStorageLimitGb: maxStorageLimitGb,
    );
  }

  Future<void> toggleChapterProtected(int mangaId, String chapterId) async {
    final key = '$mangaId::$chapterId';
    final nextValue = !_protectedChapterKeys.contains(key);
    if (nextValue) {
      _protectedChapterKeys.add(key);
    } else {
      _protectedChapterKeys.remove(key);
    }
    _safeNotifyListeners();
    await _orchestrator?.setChapterProtected(mangaId, chapterId, nextValue);
    await _refresh();
  }

  Future<void> pauseTask(String taskId) async {
    await _orchestrator?.pauseTask(taskId);
    await _refresh();
  }

  Future<void> resumeTask(String taskId) async {
    await _orchestrator?.resumeTask(taskId);
    await _refresh();
  }

  Future<void> cancelTask(String taskId) async {
    await _orchestrator?.cancelTask(taskId);
    await _refresh();
  }

  Future<void> touchChapterAccess(int mangaId, String chapterId) async {
    await _orchestrator?.touchChapterAccess(mangaId, chapterId);
  }

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _orchestrator?.dispose();
    super.dispose();
  }
}

import 'dart:async';

import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/biometric_auth_adapter.dart';
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/services/download_storage.dart';

class FakeBackgroundSchedulerAdapter implements BackgroundSchedulerAdapter {
  bool initialized = false;
  Duration? scheduledFrequency;
  bool scheduledWifiOnly = false;
  int cancelCalls = 0;

  @override
  Future<void> initialize(Function callbackDispatcher) async {
    initialized = true;
  }

  @override
  Future<void> schedulePeriodicChapterCheck({
    required Duration frequency,
    bool wifiOnly = false,
  }) async {
    scheduledFrequency = frequency;
    scheduledWifiOnly = wifiOnly;
  }

  @override
  Future<void> cancelPeriodicChapterCheck() async {
    cancelCalls++;
    scheduledFrequency = null;
  }
}

class FakeLocalNotificationAdapter implements LocalNotificationAdapter {
  FakeLocalNotificationAdapter({this.grantPermission = true});

  bool grantPermission;
  int permissionRequestCount = 0;
  NotificationTapCallback? tapCallback;
  final List<List<ChapterUpdateNotification>> shownBatches = [];

  @override
  Future<void> initialize({NotificationTapCallback? onNotificationTap}) async {
    tapCallback = onNotificationTap;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequestCount++;
    return grantPermission;
  }

  @override
  Future<void> showChapterUpdates(
    List<ChapterUpdateNotification> updates,
  ) async {
    shownBatches.add(List<ChapterUpdateNotification>.unmodifiable(updates));
  }
}

class FakeConnectivityAdapter implements ConnectivityAdapter {
  FakeConnectivityAdapter({NetworkStatus initial = NetworkStatus.onlineWifi})
    : _status = initial;

  NetworkStatus _status;
  final StreamController<NetworkStatus> _controller =
      StreamController<NetworkStatus>.broadcast();

  void emit(NetworkStatus status) {
    _status = status;
    if (!_controller.isClosed) {
      _controller.add(status);
    }
  }

  @override
  Future<NetworkStatus> currentStatus() async => _status;

  @override
  Stream<NetworkStatus> get onStatusChanged => _controller.stream;

  @override
  void dispose() {
    _controller.close();
  }
}

/// In-memory [DownloadStorage] for deterministic widget & unit tests without
/// touching the host filesystem or triggering `path_provider` FFI I/O inside
/// `FakeAsync`.
class MemoryDownloadStorage extends DownloadStorage {
  MemoryDownloadStorage({this.supported = true});

  final bool supported;
  final Map<String, List<int>> _pages = {};
  final Map<String, DownloadManifest> _manifests = {};

  @override
  bool get isSupported => supported;

  String _pageKey(String mangaId, String chapterId, int pageIndex) =>
      '$mangaId::$chapterId::$pageIndex';

  String _manifestKey(String mangaId, String chapterId) =>
      '$mangaId::$chapterId';

  @override
  Future<void> prepareChapter(String mangaId, String chapterId) async {}

  @override
  Future<void> writePage(
    String mangaId,
    String chapterId,
    int pageIndex,
    List<int> bytes,
  ) async {
    _pages[_pageKey(mangaId, chapterId, pageIndex)] = List<int>.of(bytes);
  }

  @override
  Future<String?> findPage(
    String mangaId,
    String chapterId,
    int pageIndex, {
    int? legacyIndex,
  }) async {
    final key = _pageKey(mangaId, chapterId, pageIndex);
    return _pages.containsKey(key) ? '/memory/$key.img' : null;
  }

  @override
  Future<void> writeManifest(DownloadManifest manifest) async {
    _manifests[_manifestKey(manifest.mangaId, manifest.chapterId)] = manifest;
  }

  @override
  Future<DownloadManifest?> readManifest(
    String mangaId,
    String chapterId,
  ) async {
    return _manifests[_manifestKey(mangaId, chapterId)];
  }

  @override
  Future<void> deleteChapter(
    String mangaId,
    String chapterId, {
    int? legacyIndex,
  }) async {
    _pages.removeWhere((key, _) => key.startsWith('$mangaId::$chapterId::'));
    _manifests.remove(_manifestKey(mangaId, chapterId));
  }

  @override
  Future<void> deleteAllForManga(String mangaId) async {
    _pages.removeWhere((key, _) => key.startsWith('$mangaId::'));
    _manifests.removeWhere((key, _) => key.startsWith('$mangaId::'));
  }

  @override
  Future<void> deleteAllDownloads() async {
    _pages.clear();
    _manifests.clear();
  }

  @override
  Future<int> getChapterSize(String mangaId, String chapterId) async {
    var total = 0;
    for (final entry in _pages.entries) {
      if (entry.key.startsWith('$mangaId::$chapterId::')) {
        total += entry.value.length;
      }
    }
    return total;
  }

  @override
  Future<int> getMangaSize(String mangaId) async {
    var total = 0;
    for (final entry in _pages.entries) {
      if (entry.key.startsWith('$mangaId::')) {
        total += entry.value.length;
      }
    }
    return total;
  }

  @override
  Future<int> getTotalSize() async {
    var total = 0;
    for (final bytes in _pages.values) {
      total += bytes.length;
    }
    return total;
  }

  @override
  Future<void> cleanOrphans() async {}
}

/// Authentification locale simulée (ADR-0003). [pending] permet de garder
/// une authentification « en cours » pour tester le cycle de vie.
class FakeBiometricAuthAdapter implements BiometricAuthAdapter {
  FakeBiometricAuthAdapter({
    this.available = true,
    this.result = AppLockAuthResult.success,
  });

  bool available;
  AppLockAuthResult result;
  Completer<AppLockAuthResult>? pending;
  int authenticateCalls = 0;
  final List<String> reasons = [];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AppLockAuthResult> authenticate({required String reason}) {
    authenticateCalls++;
    reasons.add(reason);
    return pending?.future ?? Future<AppLockAuthResult>.value(result);
  }
}

class FakePrivacyScreenAdapter implements PrivacyScreenAdapter {
  FakePrivacyScreenAdapter({this.supported = true});

  bool supported;
  final List<bool> calls = [];

  @override
  Future<bool> setRecentsHidden(bool hidden) async {
    calls.add(hidden);
    return supported;
  }
}

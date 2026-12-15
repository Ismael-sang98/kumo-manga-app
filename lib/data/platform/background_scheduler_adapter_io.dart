import 'dart:io';

import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:workmanager/workmanager.dart';

class IoBackgroundSchedulerAdapter implements BackgroundSchedulerAdapter {
  bool _initialized = false;

  bool get _isSupported => Platform.isAndroid || Platform.isIOS;

  @override
  Future<void> initialize(Function callbackDispatcher) async {
    if (!_isSupported || _initialized) return;
    await Workmanager().initialize(callbackDispatcher);
    _initialized = true;
  }

  @override
  Future<void> schedulePeriodicChapterCheck({
    required Duration frequency,
    bool wifiOnly = false,
  }) async {
    if (!_isSupported) return;
    final clampedFrequency = frequency < const Duration(minutes: 15)
        ? const Duration(minutes: 15)
        : frequency;
    await Workmanager().registerPeriodicTask(
      BackgroundSchedulerAdapter.chapterUpdateUniqueName,
      BackgroundSchedulerAdapter.chapterUpdateTaskName,
      frequency: clampedFrequency,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(
        networkType: wifiOnly ? NetworkType.unmetered : NetworkType.connected,
      ),
    );
  }

  @override
  Future<void> cancelPeriodicChapterCheck() async {
    if (!_isSupported) return;
    await Workmanager().cancelByUniqueName(
      BackgroundSchedulerAdapter.chapterUpdateUniqueName,
    );
  }
}

BackgroundSchedulerAdapter createPlatformBackgroundSchedulerAdapter() =>
    IoBackgroundSchedulerAdapter();

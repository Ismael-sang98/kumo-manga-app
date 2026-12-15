import 'package:manga_app/data/platform/background_scheduler_adapter_stub.dart'
    if (dart.library.io) 'package:manga_app/data/platform/background_scheduler_adapter_io.dart'
    as impl;

abstract interface class BackgroundSchedulerAdapter {
  static const String chapterUpdateTaskName = 'kumo_chapter_update_check';
  static const String chapterUpdateUniqueName = 'kumo_chapter_update_periodic';

  Future<void> initialize(Function callbackDispatcher);

  Future<void> schedulePeriodicChapterCheck({
    required Duration frequency,
    bool wifiOnly = false,
  });

  Future<void> cancelPeriodicChapterCheck();
}

BackgroundSchedulerAdapter createPlatformBackgroundSchedulerAdapter() =>
    impl.createPlatformBackgroundSchedulerAdapter();

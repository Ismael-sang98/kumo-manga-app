import 'package:manga_app/data/platform/background_scheduler_adapter.dart';

class StubBackgroundSchedulerAdapter implements BackgroundSchedulerAdapter {
  @override
  Future<void> initialize(Function callbackDispatcher) async {}

  @override
  Future<void> schedulePeriodicChapterCheck({
    required Duration frequency,
    bool wifiOnly = false,
  }) async {}

  @override
  Future<void> cancelPeriodicChapterCheck() async {}
}

BackgroundSchedulerAdapter createPlatformBackgroundSchedulerAdapter() =>
    StubBackgroundSchedulerAdapter();

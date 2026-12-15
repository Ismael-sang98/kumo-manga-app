import 'package:manga_app/data/platform/local_notification_adapter.dart';

class StubLocalNotificationAdapter implements LocalNotificationAdapter {
  @override
  Future<void> initialize({NotificationTapCallback? onNotificationTap}) async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showChapterUpdates(
    List<ChapterUpdateNotification> updates,
  ) async {}
}

LocalNotificationAdapter createPlatformLocalNotificationAdapter() =>
    StubLocalNotificationAdapter();

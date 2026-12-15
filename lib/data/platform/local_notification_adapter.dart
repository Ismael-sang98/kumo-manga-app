import 'package:manga_app/data/platform/local_notification_adapter_stub.dart'
    if (dart.library.io) 'package:manga_app/data/platform/local_notification_adapter_io.dart'
    as impl;

class ChapterUpdateNotification {
  const ChapterUpdateNotification({
    required this.mangaId,
    required this.mangaTitle,
    required this.newChaptersCount,
    required this.latestChapterLabel,
  });

  final int mangaId;
  final String mangaTitle;
  final int newChaptersCount;
  final String latestChapterLabel;
}

typedef NotificationTapCallback = void Function(int mangaId);

abstract interface class LocalNotificationAdapter {
  Future<void> initialize({NotificationTapCallback? onNotificationTap});

  /// Explicitly requests OS notification permission (`POST_NOTIFICATIONS` on
  /// Android 13+) — MUST only be invoked when the user opts in.
  Future<bool> requestPermission();

  Future<void> showChapterUpdates(List<ChapterUpdateNotification> updates);
}

LocalNotificationAdapter createPlatformLocalNotificationAdapter() =>
    impl.createPlatformLocalNotificationAdapter();

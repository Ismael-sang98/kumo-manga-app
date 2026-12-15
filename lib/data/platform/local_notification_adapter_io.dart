import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';

class IoLocalNotificationAdapter implements LocalNotificationAdapter {
  IoLocalNotificationAdapter({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'kumo_chapter_updates';
  static const String _channelName = 'Nouveaux chapitres';
  static const String _channelDescription =
      'Notifications locales lors de la sortie de nouveaux chapitres suivis.';
  static const String _groupKey = 'kumo.chapter.updates.group';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isSupported => Platform.isAndroid || Platform.isIOS;

  @override
  Future<void> initialize({NotificationTapCallback? onNotificationTap}) async {
    if (!_isSupported || _initialized) return;
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        final mangaId = payload == null ? null : int.tryParse(payload.trim());
        if (mangaId != null && onNotificationTap != null) {
          onNotificationTap(mangaId);
        }
      },
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isSupported) return true;
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return (await android?.requestNotificationsPermission()) ?? true;
    }
    if (Platform.isIOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return (await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          )) ??
          true;
    }
    return true;
  }

  @override
  Future<void> showChapterUpdates(
    List<ChapterUpdateNotification> updates,
  ) async {
    if (!_isSupported || updates.isEmpty) return;
    for (final update in updates) {
      final body = update.newChaptersCount == 1
          ? 'Nouveau chapitre disponible : ${update.latestChapterLabel}'
          : '${update.newChaptersCount} nouveaux chapitres (jusqu’à ${update.latestChapterLabel})';
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        groupKey: _groupKey,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.show(
        id: update.mangaId,
        title: update.mangaTitle,
        body: body,
        notificationDetails: details,
        payload: update.mangaId.toString(),
      );
    }
  }
}

LocalNotificationAdapter createPlatformLocalNotificationAdapter() =>
    IoLocalNotificationAdapter();

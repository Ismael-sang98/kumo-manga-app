import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';

/// Résultat de l'activation d'alerte en 1 tap (fin de chapitre).
enum ChapterAlertOutcome { enabled, alreadyEnabled, permissionDenied }

/// Active « Me prévenir du prochain chapitre » en un geste : favori, alerte
/// par manga, et opt-in global (permission système demandée seulement si les
/// notifications sont encore désactivées — jamais au démarrage).
class ChapterAlertActivator {
  const ChapterAlertActivator({
    required this.notifications,
    required this.scheduler,
  });

  final LocalNotificationAdapter notifications;
  final BackgroundSchedulerAdapter scheduler;

  static const int defaultIntervalHours = 12;

  static bool isActive(
    LibraryProvider library,
    SettingsProvider settings,
    AnilistManga manga,
  ) {
    return settings.chapterNotificationsEnabled &&
        library.isFavorite(manga.id.toString()) &&
        !library.isMangaNotificationsMuted(manga.id);
  }

  Future<ChapterAlertOutcome> activate({
    required LibraryProvider library,
    required SettingsProvider settings,
    required AnilistManga manga,
  }) async {
    if (isActive(library, settings, manga)) {
      return ChapterAlertOutcome.alreadyEnabled;
    }
    if (!settings.chapterNotificationsEnabled) {
      final granted = await notifications.requestPermission();
      if (!granted) return ChapterAlertOutcome.permissionDenied;
    }
    if (!library.isFavorite(manga.id.toString())) {
      await library.toggleFavorite(manga);
    }
    if (library.isMangaNotificationsMuted(manga.id)) {
      await library.setMangaNotificationsEnabled(manga, true);
    }
    if (!settings.chapterNotificationsEnabled) {
      final hours = settings.chapterCheckIntervalHours == 0
          ? defaultIntervalHours
          : settings.chapterCheckIntervalHours;
      await settings.setChapterCheckIntervalHours(hours);
      await settings.setChapterNotificationsEnabled(true);
      await scheduler.schedulePeriodicChapterCheck(
        frequency: Duration(hours: hours),
        wifiOnly: settings.downloadWifiOnly,
      );
    }
    return ChapterAlertOutcome.enabled;
  }
}

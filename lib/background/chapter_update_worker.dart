import 'package:flutter/widgets.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/repositories/source_repository.dart';
import 'package:manga_app/data/sources/anime_sama_connector.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/data/sources/mangadex_connector.dart';
import 'package:manga_app/domain/services/chapter_update_checker_service.dart';
import 'package:manga_app/domain/services/smart_source_matching_service.dart';
import 'package:workmanager/workmanager.dart';

/// Top-level WorkManager entry-point that opens `KumoDatabase` cleanly inside
/// the background isolate, runs `ChapterUpdateCheckerService`, and closes DB.
@pragma('vm:entry-point')
void kumoWorkmanagerDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != BackgroundSchedulerAdapter.chapterUpdateTaskName) {
      return true;
    }
    WidgetsFlutterBinding.ensureInitialized();
    final database = KumoDatabase();
    final connectors = <MangaSourceConnector>[];
    try {
      final sourceRepo = SourceRepository(database);
      final settingsRepo = SettingsRepository(database);
      final configs = await sourceRepo.getAllConfigurations();
      final language = await settingsRepo.getPreferredGlobalLanguage();

      for (final config in configs) {
        if (!config.isEnabled) continue;
        if (config.sourceId == KumoDatabase.animeSamaSourceId) {
          connectors.add(
            AnimeSamaConnector(configuration: config.configuration),
          );
        } else if (config.sourceId == KumoDatabase.mangadexSourceId) {
          connectors.add(MangaDexConnector());
        }
      }
      if (connectors.isEmpty) {
        connectors.add(AnimeSamaConnector());
      }

      final notificationAdapter = createPlatformLocalNotificationAdapter();
      await notificationAdapter.initialize();
      const matcher = SmartSourceMatchingService();

      final checker = ChapterUpdateCheckerService(
        database: database,
        notificationAdapter: notificationAdapter,
        chaptersFetcher: (manga) async {
          final associations = await sourceRepo.getAssociationsForManga(
            manga.id,
          );
          final confirmed = associations
              .where((a) => a.isUserConfirmed)
              .firstOrNull;
          final match = await matcher.resolve(
            manga: manga,
            connectors: connectors,
            language: language,
            savedAssociation: confirmed,
          );
          if (!match.isAutoResolved || match.chapters.isEmpty) return null;
          return (
            sourceId: match.activeSourceId ?? connectors.first.sourceId,
            chapters: match.chapters,
          );
        },
      );
      await checker.checkForUpdates();
      return true;
    } catch (_) {
      return false;
    } finally {
      for (final connector in connectors) {
        connector.close();
      }
      await database.close();
    }
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/repositories/source_repository.dart';
import 'package:manga_app/data/storage/legacy_preferences_store.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/domain/services/legacy_migration_service.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/test_database.dart';
import '../fixtures/test_factories.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LegacyMigrationService', () {
    test(
      'migre toutes les données legacy SharedPreferences en une transaction ACID sans jamais stocker le token AniList',
      () async {
        final favorite1 = buildTestManga(id: 1, titleRomaji: 'One Piece');
        final favorite2 = buildTestManga(id: 2, titleRomaji: 'Berserk');
        final recentMangas = List.generate(
          12,
          (i) => buildTestManga(id: 100 + i, titleRomaji: 'Recent $i'),
        );
        final offlineDownload = buildTestOfflineDownload(
          manga: favorite1,
          chapters: [
            buildTestChapter(id: '10', sourceIndex: 9, pageCount: 2),
            buildTestChapter(id: '11', sourceIndex: 10, pageCount: 3),
          ],
          totalSize: 5001,
        );
        final progress = buildTestReadingProgress(
          mangaId: '1',
          chapterId: '10',
          pageIndex: 2,
          pageOffsetFraction: 0.4,
          chapterProgress: 0.8,
          completed: false,
        );

        SharedPreferences.setMockInitialValues({
          'anilist_token': 'secret-bearer-token-must-never-enter-sqlite',
          'favorites_v2': [
            jsonEncode(favorite1.toJson()),
            jsonEncode(favorite2.toJson()),
          ],
          'recently_read': recentMangas
              .map((m) => jsonEncode(m.toJson()))
              .toList(growable: false),
          'reading_history_v3': jsonEncode({
            '1': ['10', '11'],
            '2': ['1'],
          }),
          'last_read_data_v5': jsonEncode({'1': progress.toJson()}),
          'manual_links': jsonEncode({
            '1': 'One Piece Legacy String',
            '2': {
              'title': 'Berserk Detailed',
              'fichePath': '/catalogue/berserk/',
              'readerPath': '/catalogue/berserk/scan/va/',
              'language': 'va',
            },
          }),
          'offline_download_manifest_v1': jsonEncode([
            offlineDownload.toJson(),
          ]),
          'anilist_media_list_v1': jsonEncode({
            'userId': 42,
            'userName': 'Ismael',
            'avatarUrl': 'https://img.example/avatar.png',
            'entries': [
              buildTestMediaListEntry(
                id: 901,
                mediaId: 1,
                status: AnilistMediaListStatus.current,
                progress: 11,
                media: favorite1,
              ).toCacheJson(),
            ],
          }),
          'is_dark_mode': false,
          'reading_direction': ReadingDirection.webtoon.index,
          'image_fit': ImageFitMode.width.index,
          'webtoon_spacing': 8.0,
          'immersive_mode': false,
          'auto_cleanup_mode': 2,
          'keep_last_chapters': 3,
          'download_wifi_only': true,
          'max_storage_limit_gb': 5,
          'chapter_sort_order': 'ascending',
          'manga_source_base_url_v1': 'https://anime-sama.org',
        });

        final prefs = await SharedPreferences.getInstance();
        final db = createInMemoryDatabase(
          clock: () => DateTime.utc(2026, 12, 14, 12),
        );
        final service = LegacyMigrationService(
          database: db,
          preferencesStore: SharedPreferencesLegacyStore(prefs),
        );

        final report = await service.migrateIfNeeded();

        expect(report.alreadyMigrated, isFalse);
        expect(report.hasPartialCorruption, isFalse);
        expect(report.favoritesMigrated, 2);
        expect(report.recentlyReadMigrated, 10);
        expect(report.readChaptersMigrated, 3);
        expect(report.readingProgressMigrated, 1);
        expect(report.manualAssociationsMigrated, 2);
        expect(report.downloadedChaptersMigrated, 2);
        expect(report.anilistEntriesMigrated, 1);
        expect(report.sourceConfigurationMigrated, isTrue);

        final libraryRepo = LibraryRepository(db);
        final settingsRepo = SettingsRepository(db);
        final sourceRepo = SourceRepository(db);
        final downloadRepo = DownloadRepository(db);

        expect(await settingsRepo.isLegacyMigrationV1Done(), isTrue);
        expect((await libraryRepo.getFavorites()).map((f) => f.manga.id), [
          2,
          1,
        ]);
        final recents = await libraryRepo.getRecentlyRead();
        expect(recents.length, 10);
        expect(recents.first.manga.id, 100);
        expect(recents.last.manga.id, 109);
        expect(await libraryRepo.getReadChapterIds(1), {'10', '11'});
        expect(await libraryRepo.getReadChapterIds(2), {'1'});

        final migratedProgress = await libraryRepo.getReadingProgress(1);
        expect(migratedProgress?.chapterId, '10');
        expect(migratedProgress?.pageIndex, 2);
        expect(migratedProgress?.pageOffsetFraction, 0.4);

        final assoc1 = await sourceRepo.getAssociation(1, 'anime_sama');
        expect(assoc1?.title, 'One Piece Legacy String');
        expect(assoc1?.language, 'vf');
        expect(assoc1?.isUserConfirmed, isTrue);

        final assoc2 = await sourceRepo.getAssociation(2, 'anime_sama');
        expect(assoc2?.title, 'Berserk Detailed');
        expect(assoc2?.cataloguePath, '/catalogue/berserk/');
        expect(assoc2?.readerPath, '/catalogue/berserk/scan/va/');
        expect(assoc2?.language, 'va');

        expect(await downloadRepo.getTotalDownloadedSizeBytes(), 5001);
        expect((await downloadRepo.getDownloadedChaptersForManga(1)).length, 2);

        final anilistEntries = await libraryRepo.getAnilistMediaListCache(42);
        expect(anilistEntries.single.mediaId, 1);
        expect(anilistEntries.single.progress, 11);

        expect(await settingsRepo.isDarkMode(), isFalse);
        expect(
          await settingsRepo.getReadingDirection(),
          ReadingDirection.webtoon,
        );
        expect(await settingsRepo.getImageFit(), ImageFitMode.width);
        expect(await settingsRepo.getWebtoonSpacing(), 8.0);
        expect(await settingsRepo.isImmersiveMode(), isFalse);
        expect(
          await settingsRepo.getAutoCleanupMode(),
          AutoCleanupMode.delayed,
        );
        expect(await settingsRepo.getKeepLastChapters(), 3);
        expect(await settingsRepo.isDownloadWifiOnly(), isTrue);
        expect(await settingsRepo.getMaxStorageLimitGB(), 5);
        expect(
          await settingsRepo.getChapterSortOrder(),
          ChapterSortOrder.ascending,
        );
        expect(
          (await sourceRepo.getConfiguration(
            'anime_sama',
          ))?.configuration.baseUri.toString(),
          'https://anime-sama.org/',
        );

        // Security invariant: AniList OAuth token is NEVER copied to SQLite.
        final allSettings = await settingsRepo.getAll();
        expect(
          allSettings.values.any(
            (v) => v.contains('secret-bearer-token-must-never-enter-sqlite'),
          ),
          isFalse,
        );
        expect(allSettings.containsKey('anilist_token'), isFalse);

        // Legacy data keys purged post-commit; anilist_token left untouched for AnilistProvider
        expect(prefs.containsKey('favorites_v2'), isFalse);
        expect(prefs.containsKey('manual_links'), isFalse);
        expect(prefs.containsKey('anilist_media_list_v1'), isFalse);
      },
    );

    test(
      'tolère des entrées partiellement corrompues sans perdre les données valides',
      () async {
        final validManga = buildTestManga(id: 55, titleRomaji: 'Vagabond');
        final store = MemoryLegacyPreferencesStore({
          'favorites_v2': [
            'not-json-at-all',
            jsonEncode({'id': 0, 'titleRomaji': 'Invalid Zero Id'}),
            jsonEncode(validManga.toJson()),
          ],
          'reading_history_v2': jsonEncode({
            '55': [0, 1],
            'bad_id': [2],
          }),
          'last_read_data_v4': jsonEncode({
            '55': {
              'chapterId': '12',
              'pageIndex': -5,
              'pageOffsetFraction': 3.5,
              'chapterProgress': -1.0,
            },
            'bad': 'corrupt',
          }),
          'manual_links': jsonEncode({
            '55': 'Vagabond FR',
            '0': 'Bad zero id',
            '99': '',
          }),
          'manga_source_base_url_v1': 'http://127.0.0.1/ssrf',
        });

        final db = createInMemoryDatabase();
        final service = LegacyMigrationService(
          database: db,
          preferencesStore: store,
        );

        final report = await service.migrateIfNeeded();

        expect(report.alreadyMigrated, isFalse);
        expect(report.hasPartialCorruption, isTrue);
        expect(report.skippedCorruptEntries, greaterThanOrEqualTo(6));
        expect(report.favoritesMigrated, 1);
        expect(report.readChaptersMigrated, 2);
        expect(report.readingProgressMigrated, 1);
        expect(report.manualAssociationsMigrated, 1);
        expect(report.sourceConfigurationMigrated, isFalse);

        final libraryRepo = LibraryRepository(db);
        final sourceRepo = SourceRepository(db);

        expect((await libraryRepo.getFavorites()).single.manga.id, 55);
        expect(await libraryRepo.getReadChapterIds(55), {
          'legacy_index:0',
          'legacy_index:1',
        });
        final clampedProgress = await libraryRepo.getReadingProgress(55);
        expect(clampedProgress?.pageIndex, 1);
        expect(clampedProgress?.pageOffsetFraction, 1.0);
        expect(clampedProgress?.chapterProgress, 0.0);

        // SSRF URL rejected -> default HTTPS URL preserved
        expect(
          (await sourceRepo.getConfiguration(
            KumoDatabase.animeSamaSourceId,
          ))?.configuration.baseUri.toString(),
          KumoDatabase.defaultAnimeSamaBaseUrl,
        );
      },
    );

    test('est strictement idempotente lors d’un second démarrage', () async {
      final manga1 = buildTestManga(id: 1, titleRomaji: 'First Run');
      final manga2 = buildTestManga(id: 2, titleRomaji: 'Should Not Overwrite');
      final store = MemoryLegacyPreferencesStore({
        'favorites_v2': [jsonEncode(manga1.toJson())],
        'is_dark_mode': false,
      });

      final db = createInMemoryDatabase();
      final firstReport = await LegacyMigrationService(
        database: db,
        preferencesStore: store,
      ).migrateIfNeeded();
      expect(firstReport.alreadyMigrated, isFalse);
      expect(firstReport.favoritesMigrated, 1);

      // Simulate a second startup even if a store still had conflicting legacy keys
      final conflictingStore = MemoryLegacyPreferencesStore({
        'favorites_v2': [jsonEncode(manga2.toJson())],
        'is_dark_mode': true,
      });
      final secondReport = await LegacyMigrationService(
        database: db,
        preferencesStore: conflictingStore,
      ).migrateIfNeeded();

      expect(secondReport.alreadyMigrated, isTrue);
      expect(secondReport.favoritesMigrated, 0);
      expect(
        (await LibraryRepository(db).getFavorites()).map((f) => f.manga.id),
        [1],
      );
      expect(await SettingsRepository(db).isDarkMode(), isFalse);
      // Conflicting store was not touched because migration already completed
      expect(conflictingStore.containsKey('favorites_v2'), isTrue);
    });

    test('prend en charge les clés legacy v1/v3 et is_webtoon_mode', () async {
      final store = MemoryLegacyPreferencesStore({
        'reading_history': jsonEncode({'77': 4}),
        'last_read_chapter': jsonEncode({'77': 4}),
        'is_webtoon_mode': true,
      });
      final db = createInMemoryDatabase();

      final report = await LegacyMigrationService(
        database: db,
        preferencesStore: store,
      ).migrateIfNeeded();

      expect(report.readChaptersMigrated, 1);
      expect(report.readingProgressMigrated, 1);
      expect(await LibraryRepository(db).getReadChapterIds(77), {
        'legacy_index:4',
      });
      final progress = await LibraryRepository(db).getReadingProgress(77);
      expect(progress?.chapterId, 'legacy_index:4');
      expect(progress?.pageIndex, 1);
      expect(
        await SettingsRepository(db).getReadingDirection(),
        ReadingDirection.webtoon,
      );
    });
  });
}

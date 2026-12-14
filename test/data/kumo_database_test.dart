import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/repositories/source_repository.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/download_task.dart';

import '../fixtures/test_database.dart';
import '../fixtures/test_factories.dart';

void main() {
  group('KumoDatabase schema, constraints & seed', () {
    test(
      'crée les 13 tables, les 9 index, active foreign_keys et seed les défauts',
      () async {
        final db = createInMemoryDatabase(
          clock: () => DateTime.utc(2026, 12, 14, 10),
        );

        expect(db.schemaVersion, 1);

        final pragmaRow = await db
            .customSelect('PRAGMA foreign_keys')
            .getSingle();
        expect(pragmaRow.read<int>('foreign_keys'), 1);

        final tableRows = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name NOT LIKE 'sqlite_%'",
            )
            .get();
        final tableNames = tableRows
            .map((row) => row.read<String>('name'))
            .toSet();
        expect(tableNames, {
          'mangas',
          'favorites',
          'recently_read',
          'reading_progress',
          'read_chapters',
          'source_configurations',
          'source_associations',
          'download_tasks',
          'downloaded_chapters',
          'anilist_media_list_cache',
          'pending_sync_mutations',
          'chapter_update_state',
          'app_settings',
        });

        final indexRows = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'index' "
              "AND name LIKE 'idx_%'",
            )
            .get();
        final indexNames = indexRows
            .map((row) => row.read<String>('name'))
            .toSet();
        expect(indexNames, {
          'idx_favorites_added_at',
          'idx_recently_read_opened_at',
          'idx_reading_progress_updated_at',
          'idx_read_chapters_read_at',
          'idx_download_tasks_status_queued',
          'idx_downloaded_chapters_eviction',
          'idx_downloaded_chapters_manga_size',
          'idx_anilist_cache_user_status',
          'idx_pending_sync_ready',
        });

        final sources = await SourceRepository(db).getAllConfigurations();
        expect(sources.map((s) => s.sourceId).toList(), [
          'anime_sama',
          'mangadex',
        ]);
        expect(
          sources[0].configuration.baseUri.toString(),
          'https://anime-sama.to/',
        );
        expect(
          sources[1].configuration.baseUri.toString(),
          'https://api.mangadex.org/',
        );

        final settings = await SettingsRepository(db).getAll();
        expect(settings['theme_mode'], 'dark');
        expect(settings['reading_direction'], 'rtl');
        expect(settings['image_fit'], 'contain');
        expect(settings['update_check_interval_hours'], '12');
      },
    );

    test(
      'seedDefaults est idempotent et n’écrase pas les réglages modifiés',
      () async {
        final db = createInMemoryDatabase();
        final sourceRepo = SourceRepository(db);
        final settingsRepo = SettingsRepository(db);

        await sourceRepo.updateBaseUrl('anime_sama', 'https://anime-sama.org/');
        await settingsRepo.setDarkMode(false);

        await db.seedDefaults();

        final animeSama = await sourceRepo.getConfiguration('anime_sama');
        expect(
          animeSama?.configuration.baseUri.toString(),
          'https://anime-sama.org/',
        );
        expect(await settingsRepo.isDarkMode(), isFalse);
      },
    );

    test('applique strictement les contraintes CHECK et UNIQUE', () async {
      final db = createInMemoryDatabase();
      final now = db.nowUtcMillis();

      // mangas: anilist_manga_id > 0
      await expectLater(
        () => db
            .into(db.mangas)
            .insert(
              MangasCompanion.insert(
                anilistMangaId: const Value(0),
                titleRomaji: 'Invalid ID',
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // mangas: average_score <= 100
      await expectLater(
        () => db
            .into(db.mangas)
            .insert(
              MangasCompanion.insert(
                anilistMangaId: const Value(10),
                titleRomaji: 'Bad Score',
                averageScore: const Value(101),
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // Insert a valid manga to test child CHECK constraints
      await LibraryRepository(db).upsertManga(buildTestManga(id: 1));

      // reading_progress: page_index >= 1
      await expectLater(
        () => db
            .into(db.readingProgressEntries)
            .insert(
              ReadingProgressEntriesCompanion.insert(
                anilistMangaId: const Value(1),
                chapterId: '1',
                pageIndex: const Value(0),
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // source_configurations: preferred_language IN ('vf', 'va')
      await expectLater(
        () => db
            .into(db.sourceConfigurations)
            .insert(
              SourceConfigurationsCompanion.insert(
                sourceId: 'custom_bad',
                baseUrl: 'https://example.com/',
                preferredLanguage: const Value('jp'),
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // download_tasks: invalid status & UNIQUE(anilist_manga_id, chapter_id)
      await expectLater(
        () => db
            .into(db.downloadTasks)
            .insert(
              DownloadTasksCompanion.insert(
                taskId: 't1',
                anilistMangaId: 1,
                sourceId: 'anime_sama',
                chapterId: '1',
                chapterTitle: 'Ch 1',
                chapterPayloadJson: '{}',
                status: 'unknown_status',
                queuedAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      await db
          .into(db.downloadTasks)
          .insert(
            DownloadTasksCompanion.insert(
              taskId: 't_ok_1',
              anilistMangaId: 1,
              sourceId: 'anime_sama',
              chapterId: '1',
              chapterTitle: 'Ch 1',
              chapterPayloadJson: '{}',
              status: 'pending',
              queuedAt: now,
              updatedAt: now,
            ),
          );
      await expectLater(
        () => db
            .into(db.downloadTasks)
            .insert(
              DownloadTasksCompanion.insert(
                taskId: 't_dup_2',
                anilistMangaId: 1,
                sourceId: 'anime_sama',
                chapterId: '1',
                chapterTitle: 'Ch 1',
                chapterPayloadJson: '{}',
                status: 'pending',
                queuedAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // downloaded_chapters: expected_pages > 0
      await expectLater(
        () => db
            .into(db.downloadedChapters)
            .insert(
              DownloadedChaptersCompanion.insert(
                anilistMangaId: 1,
                chapterId: '1',
                sourceId: 'anime_sama',
                chapterTitle: 'Ch 1',
                pageUrlsJson: '[]',
                expectedPages: 0,
                presentPages: 0,
                manifestStatus: 'completed',
                downloadedAt: now,
                lastAccessedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // anilist_media_list_cache: status IN (...)
      await expectLater(
        () => db
            .into(db.anilistMediaListCache)
            .insert(
              AnilistMediaListCacheCompanion.insert(
                anilistMangaId: const Value(1),
                anilistUserId: 7,
                entryId: 99,
                status: 'INVALID',
                syncedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );

      // pending_sync_mutations: mutation_type IN (...)
      await expectLater(
        () => db
            .into(db.pendingSyncMutations)
            .insert(
              PendingSyncMutationsCompanion.insert(
                anilistMangaId: 1,
                mutationType: 'deleteAll',
                payloadJson: '{}',
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'applique les clés étrangères ON DELETE CASCADE et ON DELETE RESTRICT',
      () async {
        final db = createInMemoryDatabase();
        final libraryRepo = LibraryRepository(db);
        final sourceRepo = SourceRepository(db);
        final downloadRepo = DownloadRepository(db);

        // FK check: inserting favorite without parent manga fails
        await expectLater(
          () => db
              .into(db.favorites)
              .insert(
                FavoritesCompanion.insert(
                  anilistMangaId: const Value(999),
                  addedAt: db.nowUtcMillis(),
                ),
              ),
          throwsA(isA<Exception>()),
        );

        final manga = buildTestManga(id: 42);
        final chapter = buildTestChapter(id: '5', sourceIndex: 4);
        await libraryRepo.addFavorite(manga);
        await libraryRepo.recordRecentlyRead(manga);
        await libraryRepo.markChapterRead(
          mangaId: manga.id,
          chapter: chapter,
          manga: manga,
        );
        await sourceRepo.upsertAssociation(
          mangaId: manga.id,
          association: buildTestManualAssociation(),
          manga: manga,
        );
        await downloadRepo.upsertDownloadedChapter(
          manga: manga,
          chapter: chapter,
          expectedPages: 3,
          presentPages: 3,
          totalSizeBytes: 5000,
          manifestStatus: ManifestStatus.completed,
        );

        // ON DELETE RESTRICT: cannot delete anime_sama while downloaded_chapters references it
        await expectLater(
          () => (db.delete(
            db.sourceConfigurations,
          )..where((t) => t.sourceId.equals('anime_sama'))).go(),
          throwsA(isA<Exception>()),
        );

        // ON DELETE CASCADE: deleting parent manga cascades to all dependent tables
        await (db.delete(
          db.mangas,
        )..where((t) => t.anilistMangaId.equals(42))).go();

        expect(await libraryRepo.getFavorites(), isEmpty);
        expect(await libraryRepo.getRecentlyRead(), isEmpty);
        expect(await libraryRepo.getReadingProgress(42), isNull);
        expect(await libraryRepo.getReadChapterIds(42), isEmpty);
        expect(await sourceRepo.getAssociationsForManga(42), isEmpty);
        expect(await downloadRepo.getDownloadedChaptersForManga(42), isEmpty);
      },
    );
  });

  group('Drift base repositories', () {
    test(
      'LibraryRepository gère favoris, plafond 10 récents, lecture et cache AniList',
      () async {
        var tick = DateTime.utc(2026, 12, 14, 10);
        final db = createInMemoryDatabase(
          clock: () {
            tick = tick.add(const Duration(seconds: 1));
            return tick;
          },
        );
        final repo = LibraryRepository(db);

        final manga1 = buildTestManga(id: 1, titleRomaji: 'Manga 1');
        expect(await repo.toggleFavorite(manga1), isTrue);
        expect(await repo.isFavorite(1), isTrue);
        await repo.setFavoriteNotificationsEnabled(1, false);
        expect(
          (await repo.getFavorites()).single.notificationsEnabled,
          isFalse,
        );
        expect(await repo.toggleFavorite(manga1), isFalse);
        expect(await repo.isFavorite(1), isFalse);

        // Recently read capped at 10
        for (var id = 1; id <= 12; id++) {
          await repo.recordRecentlyRead(
            buildTestManga(id: id, titleRomaji: 'Manga $id'),
          );
        }
        final recents = await repo.getRecentlyRead();
        expect(recents.length, 10);
        expect(recents.first.manga.id, 12);
        expect(recents.last.manga.id, 3);

        // markChapterRead & resetChapterProgress
        final ch1 = buildTestChapter(id: '10', sourceIndex: 9, pageCount: 15);
        await repo.markChapterRead(mangaId: 12, chapter: ch1);
        expect(await repo.isChapterRead(12, '10'), isTrue);
        final progress = await repo.getReadingProgress(12);
        expect(progress?.completed, isTrue);
        expect(progress?.pageIndex, 15);
        expect(progress?.chapterProgress, 1.0);

        await repo.resetChapterProgress(mangaId: 12, chapter: ch1);
        expect(await repo.isChapterRead(12, '10'), isFalse);
        final reset = await repo.getReadingProgress(12);
        expect(reset?.completed, isFalse);
        expect(reset?.pageIndex, 1);

        // AniList cache isolation & session clear preserves local data
        await repo.addFavorite(manga1);
        await repo.replaceAnilistMediaListCache(
          userId: 77,
          entries: [buildTestMediaListEntry(id: 500, mediaId: 1)],
        );
        expect((await repo.getAnilistMediaListCache(77)).length, 1);
        expect(await repo.getAnilistMediaListCache(88), isEmpty);

        await repo.clearAnilistSessionData();
        expect(await repo.getAnilistMediaListCache(77), isEmpty);
        expect(await repo.isFavorite(1), isTrue);
      },
    );

    test('SettingsRepository persiste et lit toutes les clés typées', () async {
      final db = createInMemoryDatabase();
      final repo = SettingsRepository(db);

      await repo.setDarkMode(false);
      await repo.setReadingDirection(ReadingDirection.webtoon);
      await repo.setImageFit(ImageFitMode.width);
      await repo.setWebtoonSpacing(12.5);
      await repo.setImmersiveMode(false);
      await repo.setAutoCleanupMode(AutoCleanupMode.delayed);
      await repo.setKeepLastChapters(5);
      await repo.setDownloadWifiOnly(true);
      await repo.setMaxStorageLimitGB(2);
      await repo.setChapterSortOrder(ChapterSortOrder.ascending);
      await repo.setUpdateCheckIntervalHours(6);
      await repo.setPreferredGlobalLanguage(MangaLanguage.va);

      expect(await repo.isDarkMode(), isFalse);
      expect(await repo.getReadingDirection(), ReadingDirection.webtoon);
      expect(await repo.getImageFit(), ImageFitMode.width);
      expect(await repo.getWebtoonSpacing(), 12.5);
      expect(await repo.isImmersiveMode(), isFalse);
      expect(await repo.getAutoCleanupMode(), AutoCleanupMode.delayed);
      expect(await repo.getKeepLastChapters(), 5);
      expect(await repo.isDownloadWifiOnly(), isTrue);
      expect(await repo.getMaxStorageLimitGB(), 2);
      expect(await repo.getChapterSortOrder(), ChapterSortOrder.ascending);
      expect(await repo.getUpdateCheckIntervalHours(), 6);
      expect(await repo.getPreferredGlobalLanguage(), MangaLanguage.va);
    });

    test(
      'SourceRepository valide anti-SSRF, ordonne les sources et gère les associations',
      () async {
        final db = createInMemoryDatabase();
        final repo = SourceRepository(db);

        await expectLater(
          () => repo.updateBaseUrl('anime_sama', 'http://127.0.0.1/'),
          throwsA(isA<MangaSourceValidationException>()),
        );

        await repo.updateBaseUrl('anime_sama', 'https://anime-sama.org');
        await repo.updatePriorityOrder(['mangadex', 'anime_sama']);
        final ordered = await repo.getAllConfigurations();
        expect(ordered.map((c) => c.sourceId).toList(), [
          'mangadex',
          'anime_sama',
        ]);
        expect(
          ordered[1].configuration.baseUri.toString(),
          'https://anime-sama.org/',
        );

        await repo.upsertAssociation(
          mangaId: 7,
          association: buildTestManualAssociation(
            title: 'Solo Leveling',
            language: 'va',
          ),
          manga: buildTestManga(id: 7, titleRomaji: 'Solo Leveling'),
        );
        final saved = await repo.getAssociation(7, 'anime_sama');
        expect(saved?.title, 'Solo Leveling');
        expect(saved?.language, 'va');
        expect(saved?.isUserConfirmed, isTrue);

        await repo.deleteAssociation(7, 'anime_sama');
        expect(await repo.getAssociation(7, 'anime_sama'), isNull);
      },
    );

    test(
      'DownloadRepository persiste la file, finalise atomiquement et agrège les tailles',
      () async {
        final db = createInMemoryDatabase();
        final repo = DownloadRepository(db);
        final manga = buildTestManga(id: 42);
        final ch1 = buildTestChapter(id: '1', sourceIndex: 0, pageCount: 2);
        final ch2 = buildTestChapter(id: '2', sourceIndex: 1, pageCount: 4);

        final taskId = await repo.upsertTask(
          manga: manga,
          chapter: ch1,
          status: DownloadTaskStatus.downloading,
          progress: 0.5,
          downloadedPages: 1,
        );
        expect(taskId, '42_1');
        expect((await repo.getAllTasks()).length, 1);

        await repo.upsertDownloadedChapter(
          manga: manga,
          chapter: ch1,
          expectedPages: 2,
          presentPages: 2,
          totalSizeBytes: 1200,
          manifestStatus: ManifestStatus.completed,
        );
        // Completing chapter removes its task atomically
        expect(await repo.getTask(42, '1'), isNull);

        await repo.upsertDownloadedChapter(
          manga: manga,
          chapter: ch2,
          expectedPages: 4,
          presentPages: 4,
          totalSizeBytes: 3800,
          manifestStatus: ManifestStatus.completed,
          isProtected: true,
        );

        expect(await repo.getTotalDownloadedSizeBytes(), 5000);
        expect(await repo.getMangaDownloadedSizeBytes(42), 5000);

        final offline = await repo.getAllOfflineDownloads();
        expect(offline.single.chapters.length, 2);
        expect(offline.single.totalSize, 5000);

        await repo.setChapterProtected(42, '1', true);
        final chapters = await repo.getDownloadedChaptersForManga(42);
        expect(chapters.every((c) => c.isProtected), isTrue);

        await repo.deleteAllDownloadsForManga(42);
        expect(await repo.getTotalDownloadedSizeBytes(), 0);
      },
    );
  });
}

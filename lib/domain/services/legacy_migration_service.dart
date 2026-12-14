import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/storage/legacy_preferences_store.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/domain/models/reading_progress.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/offline_download.dart';

class LegacyMigrationReport {
  const LegacyMigrationReport({
    required this.alreadyMigrated,
    this.favoritesMigrated = 0,
    this.recentlyReadMigrated = 0,
    this.readChaptersMigrated = 0,
    this.readingProgressMigrated = 0,
    this.manualAssociationsMigrated = 0,
    this.downloadedChaptersMigrated = 0,
    this.anilistEntriesMigrated = 0,
    this.settingsMigrated = 0,
    this.sourceConfigurationMigrated = false,
    this.skippedCorruptEntries = 0,
  });

  final bool alreadyMigrated;
  final int favoritesMigrated;
  final int recentlyReadMigrated;
  final int readChaptersMigrated;
  final int readingProgressMigrated;
  final int manualAssociationsMigrated;
  final int downloadedChaptersMigrated;
  final int anilistEntriesMigrated;
  final int settingsMigrated;
  final bool sourceConfigurationMigrated;
  final int skippedCorruptEntries;

  bool get hasPartialCorruption => skippedCorruptEntries > 0;
}

class LegacyMigrationService {
  const LegacyMigrationService({
    required this.database,
    required this.preferencesStore,
  });

  static const List<String> _migratedLegacyKeys = [
    'favorites_v2',
    'recently_read',
    'reading_history_v3',
    'reading_history_v2',
    'reading_history',
    'last_read_data_v5',
    'last_read_data_v4',
    'last_read_chapter_v3',
    'last_read_chapter',
    'manual_links',
    'offline_download_manifest_v1',
    'anilist_media_list_v1',
    'is_dark_mode',
    'reading_direction',
    'image_fit',
    'webtoon_spacing',
    'immersive_mode',
    'auto_cleanup_mode',
    'keep_last_chapters',
    'download_wifi_only',
    'max_storage_limit_gb',
    'chapter_sort_order',
    'is_webtoon_mode',
    'manga_source_base_url_v1',
  ];

  final KumoDatabase database;
  final LegacyPreferencesStore preferencesStore;

  /// Migrates all legacy `SharedPreferences` entries into `KumoDatabase` inside
  /// a single ACID transaction. Safe to call on every startup (idempotent).
  Future<LegacyMigrationReport> migrateIfNeeded({
    bool purgeLegacyKeys = true,
  }) async {
    final flagRow =
        await (database.select(database.appSettings)..where(
              (table) => table.settingKey.equals(
                SettingsRepository.keyLegacyMigrationV1Done,
              ),
            ))
            .getSingleOrNull();
    if (flagRow?.settingValue == 'true') {
      return const LegacyMigrationReport(alreadyMigrated: true);
    }

    var favoritesMigrated = 0;
    var recentlyReadMigrated = 0;
    var readChaptersMigrated = 0;
    var readingProgressMigrated = 0;
    var manualAssociationsMigrated = 0;
    var downloadedChaptersMigrated = 0;
    var anilistEntriesMigrated = 0;
    var settingsMigrated = 0;
    var sourceConfigurationMigrated = false;
    var skippedCorruptEntries = 0;

    final now = database.nowUtcMillis();

    await database.transaction(() async {
      // Ensure default source rows exist before inserting FK-bound rows.
      await database.seedDefaults();

      // 1. Favorites (`favorites_v2`)
      final rawFavorites =
          preferencesStore.getStringList('favorites_v2') ?? const [];
      for (var index = 0; index < rawFavorites.length; index++) {
        try {
          final Object? decoded = jsonDecode(rawFavorites[index]);
          if (decoded is! Map<Object?, Object?>) {
            skippedCorruptEntries++;
            continue;
          }
          final manga = AnilistManga.fromLocalJson(
            Map<String, dynamic>.from(decoded),
          );
          if (manga.id <= 0) {
            skippedCorruptEntries++;
            continue;
          }
          final addedAt = now - (rawFavorites.length - index);
          await database
              .into(database.mangas)
              .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
          await database
              .into(database.favorites)
              .insertOnConflictUpdate(
                FavoritesCompanion.insert(
                  anilistMangaId: Value(manga.id),
                  addedAt: addedAt,
                  notificationsEnabled: const Value(true),
                ),
              );
          favoritesMigrated++;
        } catch (_) {
          skippedCorruptEntries++;
        }
      }

      // 2. Recently read (`recently_read`, capped to 10 most recent)
      final rawRecent =
          preferencesStore.getStringList('recently_read') ?? const [];
      final seenRecentIds = <int>{};
      for (final rawItem in rawRecent) {
        if (recentlyReadMigrated >= LibraryRepository.maxRecentlyReadEntries) {
          break;
        }
        try {
          final Object? decoded = jsonDecode(rawItem);
          if (decoded is! Map<Object?, Object?>) {
            skippedCorruptEntries++;
            continue;
          }
          final manga = AnilistManga.fromLocalJson(
            Map<String, dynamic>.from(decoded),
          );
          if (manga.id <= 0) {
            skippedCorruptEntries++;
            continue;
          }
          if (!seenRecentIds.add(manga.id)) continue;
          final openedAt = now - recentlyReadMigrated;
          await database
              .into(database.mangas)
              .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
          await database
              .into(database.recentlyRead)
              .insertOnConflictUpdate(
                RecentlyReadCompanion.insert(
                  anilistMangaId: Value(manga.id),
                  lastOpenedAt: openedAt,
                ),
              );
          recentlyReadMigrated++;
        } catch (_) {
          skippedCorruptEntries++;
        }
      }

      // 3. Reading history (`reading_history_v3` -> fallback `v2` / legacy)
      final historyResult = await _migrateReadingHistory(now);
      readChaptersMigrated = historyResult.migrated;
      skippedCorruptEntries += historyResult.skipped;

      // 4. Reading progress (`last_read_data_v5` -> fallback `v4`/`v3`/legacy)
      final progressResult = await _migrateReadingProgress(now);
      readingProgressMigrated = progressResult.migrated;
      skippedCorruptEntries += progressResult.skipped;

      // 5. Manual links (`manual_links`)
      final manualLinksResult = await _migrateManualLinks(now);
      manualAssociationsMigrated = manualLinksResult.migrated;
      skippedCorruptEntries += manualLinksResult.skipped;

      // 6. Offline download manifest (`offline_download_manifest_v1`)
      final downloadsResult = await _migrateOfflineDownloads(now);
      downloadedChaptersMigrated = downloadsResult.migrated;
      skippedCorruptEntries += downloadsResult.skipped;

      // 7. AniList media list cache (`anilist_media_list_v1`)
      final anilistResult = await _migrateAnilistCache(now);
      anilistEntriesMigrated = anilistResult.migrated;
      skippedCorruptEntries += anilistResult.skipped;

      // 8. Settings & custom source URL
      final settingsResult = await _migrateSettingsAndSource(now);
      settingsMigrated = settingsResult.settingsMigrated;
      sourceConfigurationMigrated = settingsResult.sourceMigrated;
      skippedCorruptEntries += settingsResult.skipped;

      // 9. Mark migration complete atomically inside the transaction
      await _upsertSetting(
        SettingsRepository.keyLegacyMigrationV1Done,
        'true',
        now,
      );
    });

    // Post-commit cleanup only after SQLite transaction succeeded.
    if (purgeLegacyKeys) {
      for (final key in _migratedLegacyKeys) {
        if (preferencesStore.containsKey(key)) {
          await preferencesStore.remove(key);
        }
      }
    }

    return LegacyMigrationReport(
      alreadyMigrated: false,
      favoritesMigrated: favoritesMigrated,
      recentlyReadMigrated: recentlyReadMigrated,
      readChaptersMigrated: readChaptersMigrated,
      readingProgressMigrated: readingProgressMigrated,
      manualAssociationsMigrated: manualAssociationsMigrated,
      downloadedChaptersMigrated: downloadedChaptersMigrated,
      anilistEntriesMigrated: anilistEntriesMigrated,
      settingsMigrated: settingsMigrated,
      sourceConfigurationMigrated: sourceConfigurationMigrated,
      skippedCorruptEntries: skippedCorruptEntries,
    );
  }

  Future<({int migrated, int skipped})> _migrateReadingHistory(int now) async {
    var migrated = 0;
    var skipped = 0;

    final rawV3 = preferencesStore.getString('reading_history_v3');
    if (rawV3 != null) {
      try {
        final Object? decoded = jsonDecode(rawV3);
        if (decoded is! Map<Object?, Object?>) {
          return (migrated: 0, skipped: 1);
        }
        for (final entry in decoded.entries) {
          final mangaId = int.tryParse(entry.key.toString());
          if (mangaId == null || mangaId <= 0 || entry.value is! List) {
            skipped++;
            continue;
          }
          final chapterIds = (entry.value as List<Object?>)
              .where((item) => item != null)
              .map((item) => item.toString().trim())
              .where((item) => item.isNotEmpty)
              .toSet();
          if (chapterIds.isEmpty) continue;
          await ensureMangaPlaceholder(database, mangaId, updatedAt: now);
          for (final chapterId in chapterIds) {
            await database
                .into(database.readChapters)
                .insertOnConflictUpdate(
                  ReadChaptersCompanion.insert(
                    anilistMangaId: mangaId,
                    chapterId: chapterId,
                    legacySourceIndex: Value(_parseLegacyIndex(chapterId)),
                    readAt: now,
                  ),
                );
            migrated++;
          }
        }
        return (migrated: migrated, skipped: skipped);
      } catch (_) {
        return (migrated: 0, skipped: 1);
      }
    }

    final rawLegacy =
        preferencesStore.getString('reading_history_v2') ??
        preferencesStore.getString('reading_history');
    if (rawLegacy == null) return (migrated: 0, skipped: 0);

    try {
      final Object? decoded = jsonDecode(rawLegacy);
      if (decoded is! Map<Object?, Object?>) {
        return (migrated: 0, skipped: 1);
      }
      for (final entry in decoded.entries) {
        final mangaId = int.tryParse(entry.key.toString());
        if (mangaId == null || mangaId <= 0) {
          skipped++;
          continue;
        }
        final rawValues = entry.value is List<Object?>
            ? entry.value as List<Object?>
            : <Object?>[entry.value];
        final chapterIds = rawValues
            .where((item) => item != null)
            .map((item) => 'legacy_index:$item')
            .toSet();
        if (chapterIds.isEmpty) continue;
        await ensureMangaPlaceholder(database, mangaId, updatedAt: now);
        for (final chapterId in chapterIds) {
          await database
              .into(database.readChapters)
              .insertOnConflictUpdate(
                ReadChaptersCompanion.insert(
                  anilistMangaId: mangaId,
                  chapterId: chapterId,
                  legacySourceIndex: Value(_parseLegacyIndex(chapterId)),
                  readAt: now,
                ),
              );
          migrated++;
        }
      }
    } catch (_) {
      skipped++;
    }
    return (migrated: migrated, skipped: skipped);
  }

  Future<({int migrated, int skipped})> _migrateReadingProgress(int now) async {
    var migrated = 0;
    var skipped = 0;

    final rawV5 = preferencesStore.getString('last_read_data_v5');
    if (rawV5 != null) {
      try {
        final Object? decoded = jsonDecode(rawV5);
        if (decoded is! Map<Object?, Object?>) {
          return (migrated: 0, skipped: 1);
        }
        for (final entry in decoded.entries) {
          final mangaId = int.tryParse(entry.key.toString());
          if (mangaId == null ||
              mangaId <= 0 ||
              entry.value is! Map<Object?, Object?>) {
            skipped++;
            continue;
          }
          try {
            final progress = ChapterReadingProgress.fromJson(
              Map<String, dynamic>.from(entry.value as Map<Object?, Object?>),
            );
            if (progress.chapterId.trim().isEmpty) {
              skipped++;
              continue;
            }
            await _insertProgressRow(mangaId, progress, now);
            migrated++;
          } catch (_) {
            skipped++;
          }
        }
        return (migrated: migrated, skipped: skipped);
      } catch (_) {
        return (migrated: 0, skipped: 1);
      }
    }

    final rawV4 = preferencesStore.getString('last_read_data_v4');
    if (rawV4 != null) {
      try {
        final Object? decoded = jsonDecode(rawV4);
        if (decoded is! Map<Object?, Object?>) {
          return (migrated: 0, skipped: 1);
        }
        for (final entry in decoded.entries) {
          final mangaId = int.tryParse(entry.key.toString());
          if (mangaId == null ||
              mangaId <= 0 ||
              entry.value is! Map<Object?, Object?>) {
            skipped++;
            continue;
          }
          try {
            final map = Map<String, dynamic>.from(
              entry.value as Map<Object?, Object?>,
            );
            map['mangaId'] = mangaId.toString();
            final progress = ChapterReadingProgress.fromJson(map);
            if (progress.chapterId.trim().isEmpty) {
              skipped++;
              continue;
            }
            await _insertProgressRow(mangaId, progress, now);
            migrated++;
          } catch (_) {
            skipped++;
          }
        }
        return (migrated: migrated, skipped: skipped);
      } catch (_) {
        return (migrated: 0, skipped: 1);
      }
    }

    final rawV3 = preferencesStore.getString('last_read_chapter_v3');
    if (rawV3 != null) {
      return _migrateSimpleChapterMap(rawV3, now, prefixLegacyIndex: false);
    }

    final rawLegacy = preferencesStore.getString('last_read_chapter');
    if (rawLegacy != null) {
      return _migrateSimpleChapterMap(rawLegacy, now, prefixLegacyIndex: true);
    }

    return (migrated: 0, skipped: 0);
  }

  Future<({int migrated, int skipped})> _migrateSimpleChapterMap(
    String rawJson,
    int now, {
    required bool prefixLegacyIndex,
  }) async {
    var migrated = 0;
    var skipped = 0;
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is! Map<Object?, Object?>) {
        return (migrated: 0, skipped: 1);
      }
      for (final entry in decoded.entries) {
        final mangaId = int.tryParse(entry.key.toString());
        final rawChapter = entry.value?.toString().trim() ?? '';
        if (mangaId == null || mangaId <= 0 || rawChapter.isEmpty) {
          skipped++;
          continue;
        }
        final chapterId = prefixLegacyIndex
            ? 'legacy_index:$rawChapter'
            : rawChapter;
        await _insertProgressRow(
          mangaId,
          ChapterReadingProgress(
            mangaId: mangaId.toString(),
            chapterId: chapterId,
            pageIndex: 1,
            updatedAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
          ),
          now,
        );
        migrated++;
      }
    } catch (_) {
      skipped++;
    }
    return (migrated: migrated, skipped: skipped);
  }

  Future<void> _insertProgressRow(
    int mangaId,
    ChapterReadingProgress progress,
    int now,
  ) async {
    await ensureMangaPlaceholder(database, mangaId, updatedAt: now);
    final safePage = progress.pageIndex < 1 ? 1 : progress.pageIndex;
    final safeOffset = progress.pageOffsetFraction.clamp(0.0, 1.0);
    final safeChapterProgress = progress.chapterProgress.clamp(0.0, 1.0);
    await database
        .into(database.readingProgressEntries)
        .insertOnConflictUpdate(
          ReadingProgressEntriesCompanion.insert(
            anilistMangaId: Value(mangaId),
            chapterId: progress.chapterId,
            pageIndex: Value(safePage),
            pageOffsetFraction: Value(safeOffset),
            chapterProgress: Value(safeChapterProgress),
            completed: Value(progress.completed),
            updatedAt: progress.updatedAt.toUtc().millisecondsSinceEpoch,
          ),
        );
  }

  Future<({int migrated, int skipped})> _migrateManualLinks(int now) async {
    final raw = preferencesStore.getString('manual_links');
    if (raw == null) return (migrated: 0, skipped: 0);

    var migrated = 0;
    var skipped = 0;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) {
        return (migrated: 0, skipped: 1);
      }
      for (final entry in decoded.entries) {
        final mangaId = int.tryParse(entry.key.toString());
        if (mangaId == null || mangaId <= 0) {
          skipped++;
          continue;
        }
        try {
          ManualAssociation? association;
          final rawValue = entry.value;
          if (rawValue is String && rawValue.trim().isNotEmpty) {
            association = ManualAssociation(title: rawValue.trim());
          } else if (rawValue is Map<Object?, Object?>) {
            association = ManualAssociation.fromJson(
              Map<String, dynamic>.from(rawValue),
            );
          }
          if (association == null || association.title.trim().isEmpty) {
            skipped++;
            continue;
          }
          await ensureMangaPlaceholder(database, mangaId, updatedAt: now);
          final normalizedLanguage =
              association.language?.trim().toLowerCase() == 'va' ? 'va' : 'vf';
          await database
              .into(database.sourceAssociations)
              .insertOnConflictUpdate(
                SourceAssociationsCompanion.insert(
                  anilistMangaId: mangaId,
                  sourceId: KumoDatabase.animeSamaSourceId,
                  sourceTitle: association.title.trim(),
                  cataloguePath: Value(association.cataloguePath),
                  readerPath: Value(association.readerPath),
                  language: Value(normalizedLanguage),
                  isUserConfirmed: const Value(true),
                  matchScore: const Value(1.0),
                  updatedAt: now,
                ),
              );
          migrated++;
        } catch (_) {
          skipped++;
        }
      }
    } catch (_) {
      skipped++;
    }
    return (migrated: migrated, skipped: skipped);
  }

  Future<({int migrated, int skipped})> _migrateOfflineDownloads(
    int now,
  ) async {
    final raw = preferencesStore.getString('offline_download_manifest_v1');
    if (raw == null) return (migrated: 0, skipped: 0);

    var migrated = 0;
    var skipped = 0;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        return (migrated: 0, skipped: 1);
      }
      for (final rawItem in decoded) {
        if (rawItem is! Map<Object?, Object?>) {
          skipped++;
          continue;
        }
        try {
          final download = OfflineMangaDownload.fromJson(
            Map<String, dynamic>.from(rawItem),
          );
          if (download.manga.id <= 0 || download.chapters.isEmpty) {
            skipped++;
            continue;
          }
          await database
              .into(database.mangas)
              .insertOnConflictUpdate(
                mangaToCompanion(download.manga, updatedAt: now),
              );
          final chapterCount = download.chapters.length;
          final safeTotalSize = download.totalSize < 0 ? 0 : download.totalSize;
          final basePerChapter = safeTotalSize ~/ chapterCount;
          final remainder = safeTotalSize % chapterCount;
          final lastAccessedMs =
              download.lastRead?.toUtc().millisecondsSinceEpoch ?? now;

          for (var index = 0; index < chapterCount; index++) {
            final chapter = download.chapters[index];
            if (chapter.id.trim().isEmpty || chapter.pageUrls.isEmpty) {
              skipped++;
              continue;
            }
            final sizeForChapter =
                basePerChapter + (index == 0 ? remainder : 0);
            await database
                .into(database.downloadedChapters)
                .insertOnConflictUpdate(
                  DownloadedChaptersCompanion.insert(
                    anilistMangaId: download.manga.id,
                    chapterId: chapter.id,
                    sourceId: KumoDatabase.animeSamaSourceId,
                    chapterTitle: chapter.title,
                    sourceIndex: Value(chapter.sourceIndex),
                    pageUrlsJson: jsonEncode(
                      chapter.pageUrls
                          .map((uri) => uri.toString())
                          .toList(growable: false),
                    ),
                    headersJson: Value(jsonEncode(chapter.headers)),
                    expectedPages: chapter.pageUrls.length,
                    presentPages: chapter.pageUrls.length,
                    totalSizeBytes: Value(sizeForChapter),
                    manifestStatus: ManifestStatus.completed.name,
                    isProtected: const Value(false),
                    downloadedAt: now,
                    lastAccessedAt: lastAccessedMs,
                  ),
                );
            migrated++;
          }
        } catch (_) {
          skipped++;
        }
      }
    } catch (_) {
      skipped++;
    }
    return (migrated: migrated, skipped: skipped);
  }

  Future<({int migrated, int skipped})> _migrateAnilistCache(int now) async {
    final raw = preferencesStore.getString('anilist_media_list_v1');
    if (raw == null) return (migrated: 0, skipped: 0);

    var migrated = 0;
    var skipped = 0;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) {
        return (migrated: 0, skipped: 1);
      }
      final userId = _readInt(decoded['userId']);
      if (userId == null || userId <= 0) {
        return (migrated: 0, skipped: 1);
      }
      final userName = decoded['userName']?.toString();
      if (userName != null && userName.isNotEmpty) {
        await _upsertSetting(
          SettingsRepository.keyAnilistUserProfileJson,
          jsonEncode({
            'id': userId,
            'name': userName,
            if (decoded['avatarUrl'] != null)
              'avatarUrl': decoded['avatarUrl'].toString(),
          }),
          now,
        );
      }

      final rawEntries = decoded['entries'];
      if (rawEntries is! List<Object?>) {
        return (migrated: 0, skipped: 1);
      }

      for (final rawEntry in rawEntries) {
        if (rawEntry is! Map<Object?, Object?>) {
          skipped++;
          continue;
        }
        try {
          final entry = AnilistMediaListEntry.fromCacheJson(
            Map<String, dynamic>.from(rawEntry),
          );
          if (entry.mediaId <= 0 || entry.id <= 0) {
            skipped++;
            continue;
          }
          if (entry.media != null && entry.media!.id > 0) {
            await database
                .into(database.mangas)
                .insertOnConflictUpdate(
                  mangaToCompanion(entry.media!, updatedAt: now),
                );
          } else {
            await ensureMangaPlaceholder(
              database,
              entry.mediaId,
              updatedAt: now,
            );
          }
          await database
              .into(database.anilistMediaListCache)
              .insertOnConflictUpdate(
                AnilistMediaListCacheCompanion.insert(
                  anilistMangaId: Value(entry.mediaId),
                  anilistUserId: userId,
                  entryId: entry.id,
                  status: entry.status.apiValue,
                  progress: Value(entry.progress < 0 ? 0 : entry.progress),
                  repeatCount: Value(entry.repeat < 0 ? 0 : entry.repeat),
                  remoteUpdatedAt: Value(entry.updatedAt),
                  syncedAt: now,
                ),
              );
          migrated++;
        } catch (_) {
          skipped++;
        }
      }
    } catch (_) {
      skipped++;
    }
    return (migrated: migrated, skipped: skipped);
  }

  Future<({int settingsMigrated, bool sourceMigrated, int skipped})>
  _migrateSettingsAndSource(int now) async {
    var settingsMigrated = 0;
    var sourceMigrated = false;
    var skipped = 0;

    final isDarkMode = preferencesStore.getBool('is_dark_mode');
    if (isDarkMode != null) {
      await _upsertSetting(
        SettingsRepository.keyThemeMode,
        isDarkMode ? 'dark' : 'light',
        now,
      );
      settingsMigrated++;
    }

    final readingDirectionIdx = preferencesStore.getInt('reading_direction');
    final isWebtoonMode = preferencesStore.getBool('is_webtoon_mode');
    if (readingDirectionIdx != null) {
      await _upsertSetting(
        SettingsRepository.keyReadingDirection,
        ReadingDirection.fromLegacyIndex(readingDirectionIdx).storageValue,
        now,
      );
      settingsMigrated++;
    } else if (isWebtoonMode == true) {
      await _upsertSetting(
        SettingsRepository.keyReadingDirection,
        ReadingDirection.webtoon.storageValue,
        now,
      );
      settingsMigrated++;
    }

    final imageFitIdx = preferencesStore.getInt('image_fit');
    if (imageFitIdx != null) {
      await _upsertSetting(
        SettingsRepository.keyImageFit,
        ImageFitMode.fromLegacyIndex(imageFitIdx).storageValue,
        now,
      );
      settingsMigrated++;
    }

    final webtoonSpacing = preferencesStore.getDouble('webtoon_spacing');
    if (webtoonSpacing != null) {
      await _upsertSetting(
        SettingsRepository.keyWebtoonSpacing,
        (webtoonSpacing < 0 ? 0.0 : webtoonSpacing).toString(),
        now,
      );
      settingsMigrated++;
    }

    final immersiveMode = preferencesStore.getBool('immersive_mode');
    if (immersiveMode != null) {
      await _upsertSetting(
        SettingsRepository.keyImmersiveMode,
        immersiveMode ? 'true' : 'false',
        now,
      );
      settingsMigrated++;
    }

    final autoCleanupMode = preferencesStore.getInt('auto_cleanup_mode');
    if (autoCleanupMode != null) {
      await _upsertSetting(
        SettingsRepository.keyAutoCleanupMode,
        AutoCleanupMode.fromCode(autoCleanupMode).code.toString(),
        now,
      );
      settingsMigrated++;
    }

    final keepLastChapters = preferencesStore.getInt('keep_last_chapters');
    if (keepLastChapters != null) {
      await _upsertSetting(
        SettingsRepository.keyKeepLastChapters,
        (keepLastChapters < 0 ? 0 : keepLastChapters).toString(),
        now,
      );
      settingsMigrated++;
    }

    final downloadWifiOnly = preferencesStore.getBool('download_wifi_only');
    if (downloadWifiOnly != null) {
      await _upsertSetting(
        SettingsRepository.keyDownloadWifiOnly,
        downloadWifiOnly ? 'true' : 'false',
        now,
      );
      settingsMigrated++;
    }

    final maxStorageLimitGb = preferencesStore.getInt('max_storage_limit_gb');
    if (maxStorageLimitGb != null) {
      await _upsertSetting(
        SettingsRepository.keyMaxStorageLimitGb,
        (maxStorageLimitGb < 0 ? 0 : maxStorageLimitGb).toString(),
        now,
      );
      settingsMigrated++;
    }

    final chapterSortOrder = preferencesStore.getString('chapter_sort_order');
    if (chapterSortOrder != null) {
      await _upsertSetting(
        SettingsRepository.keyChapterSortOrder,
        ChapterSortOrder.fromStorage(chapterSortOrder).storageValue,
        now,
      );
      settingsMigrated++;
    }

    final savedSourceUrl = preferencesStore.getString(
      'manga_source_base_url_v1',
    );
    if (savedSourceUrl != null) {
      try {
        final validated = MangaSourceConfiguration.fromInput(savedSourceUrl);
        await (database.update(database.sourceConfigurations)..where(
              (table) => table.sourceId.equals(KumoDatabase.animeSamaSourceId),
            ))
            .write(
              SourceConfigurationsCompanion(
                baseUrl: Value(validated.baseUri.toString()),
                updatedAt: Value(now),
              ),
            );
        sourceMigrated = true;
      } on MangaSourceValidationException {
        skipped++;
      }
    }

    return (
      settingsMigrated: settingsMigrated,
      sourceMigrated: sourceMigrated,
      skipped: skipped,
    );
  }

  Future<void> _upsertSetting(String key, String value, int updatedAt) {
    return database
        .into(database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            settingKey: key,
            settingValue: value,
            updatedAt: updatedAt,
          ),
        );
  }

  int? _parseLegacyIndex(String chapterId) {
    const prefix = 'legacy_index:';
    if (!chapterId.startsWith(prefix)) return null;
    return int.tryParse(chapterId.substring(prefix.length));
  }

  int? _readInt(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };
}

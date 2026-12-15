import 'package:drift/drift.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/domain/models/reading_progress.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';

class LocalFavoriteRecord {
  const LocalFavoriteRecord({
    required this.manga,
    required this.addedAt,
    required this.notificationsEnabled,
  });

  final AnilistManga manga;
  final DateTime addedAt;
  final bool notificationsEnabled;
}

class RecentlyReadEntryRecord {
  const RecentlyReadEntryRecord({
    required this.manga,
    required this.lastOpenedAt,
  });

  final AnilistManga manga;
  final DateTime lastOpenedAt;
}

class LibrarySortMetrics {
  const LibrarySortMetrics({
    this.lastReadAt,
    this.lastUpdatedAt,
    this.addedAt,
    this.downloadedBytes = 0,
  });

  final DateTime? lastReadAt;
  final DateTime? lastUpdatedAt;
  final DateTime? addedAt;
  final int downloadedBytes;
}

class LibraryRepository {
  const LibraryRepository(this._database);

  static const int maxRecentlyReadEntries = 10;

  final KumoDatabase _database;

  Future<void> upsertManga(
    AnilistManga manga, {
    List<String> synonyms = const <String>[],
    String? countryOfOrigin,
  }) async {
    await _database
        .into(_database.mangas)
        .insertOnConflictUpdate(
          mangaToCompanion(
            manga,
            updatedAt: _database.nowUtcMillis(),
            synonyms: synonyms,
            countryOfOrigin: countryOfOrigin,
          ),
        );
  }

  Future<AnilistManga?> getMangaById(int mangaId) async {
    final row =
        await (_database.select(_database.mangas)
              ..where((table) => table.anilistMangaId.equals(mangaId)))
            .getSingleOrNull();
    return row == null ? null : mangaFromRow(row);
  }

  Future<List<LocalFavoriteRecord>> getFavorites() async {
    final query = _database.select(_database.favorites).join([
      innerJoin(
        _database.mangas,
        _database.mangas.anilistMangaId.equalsExp(
          _database.favorites.anilistMangaId,
        ),
      ),
    ])..orderBy([OrderingTerm.desc(_database.favorites.addedAt)]);
    final rows = await query.get();
    return rows
        .map((row) {
          final favorite = row.readTable(_database.favorites);
          final manga = row.readTable(_database.mangas);
          return LocalFavoriteRecord(
            manga: mangaFromRow(manga),
            addedAt: DateTime.fromMillisecondsSinceEpoch(
              favorite.addedAt,
              isUtc: true,
            ),
            notificationsEnabled: favorite.notificationsEnabled,
          );
        })
        .toList(growable: false);
  }

  Future<bool> isFavorite(int mangaId) async {
    final row =
        await (_database.select(_database.favorites)
              ..where((table) => table.anilistMangaId.equals(mangaId)))
            .getSingleOrNull();
    return row != null;
  }

  Future<void> addFavorite(
    AnilistManga manga, {
    DateTime? addedAt,
    bool notificationsEnabled = true,
  }) async {
    final now =
        (addedAt ??
                DateTime.fromMillisecondsSinceEpoch(
                  _database.nowUtcMillis(),
                  isUtc: true,
                ))
            .toUtc()
            .millisecondsSinceEpoch;
    await _database.transaction(() async {
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
      await _database
          .into(_database.favorites)
          .insertOnConflictUpdate(
            FavoritesCompanion.insert(
              anilistMangaId: Value(manga.id),
              addedAt: now,
              notificationsEnabled: Value(notificationsEnabled),
            ),
          );
    });
  }

  Future<void> removeFavorite(int mangaId) async {
    await (_database.delete(
      _database.favorites,
    )..where((table) => table.anilistMangaId.equals(mangaId))).go();
  }

  Future<bool> toggleFavorite(AnilistManga manga) async {
    return _database.transaction(() async {
      final existing =
          await (_database.select(_database.favorites)
                ..where((table) => table.anilistMangaId.equals(manga.id)))
              .getSingleOrNull();
      if (existing != null) {
        await (_database.delete(
          _database.favorites,
        )..where((table) => table.anilistMangaId.equals(manga.id))).go();
        return false;
      }
      final now = _database.nowUtcMillis();
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
      await _database
          .into(_database.favorites)
          .insertOnConflictUpdate(
            FavoritesCompanion.insert(
              anilistMangaId: Value(manga.id),
              addedAt: now,
              notificationsEnabled: const Value(true),
            ),
          );
      return true;
    });
  }

  Future<void> setFavoriteNotificationsEnabled(
    int mangaId,
    bool enabled,
  ) async {
    await (_database.update(_database.favorites)
          ..where((table) => table.anilistMangaId.equals(mangaId)))
        .write(FavoritesCompanion(notificationsEnabled: Value(enabled)));
  }

  Future<List<RecentlyReadEntryRecord>> getRecentlyRead({
    int limit = maxRecentlyReadEntries,
  }) async {
    final query =
        _database.select(_database.recentlyRead).join([
            innerJoin(
              _database.mangas,
              _database.mangas.anilistMangaId.equalsExp(
                _database.recentlyRead.anilistMangaId,
              ),
            ),
          ])
          ..orderBy([OrderingTerm.desc(_database.recentlyRead.lastOpenedAt)])
          ..limit(limit);
    final rows = await query.get();
    return rows
        .map((row) {
          final recent = row.readTable(_database.recentlyRead);
          final manga = row.readTable(_database.mangas);
          return RecentlyReadEntryRecord(
            manga: mangaFromRow(manga),
            lastOpenedAt: DateTime.fromMillisecondsSinceEpoch(
              recent.lastOpenedAt,
              isUtc: true,
            ),
          );
        })
        .toList(growable: false);
  }

  Future<void> recordRecentlyRead(
    AnilistManga manga, {
    DateTime? openedAt,
  }) async {
    final timestamp =
        openedAt?.toUtc().millisecondsSinceEpoch ?? _database.nowUtcMillis();
    await _database.transaction(() async {
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(
            mangaToCompanion(manga, updatedAt: timestamp),
          );
      await _database
          .into(_database.recentlyRead)
          .insertOnConflictUpdate(
            RecentlyReadCompanion.insert(
              anilistMangaId: Value(manga.id),
              lastOpenedAt: timestamp,
            ),
          );

      final allRecents = await (_database.select(
        _database.recentlyRead,
      )..orderBy([(table) => OrderingTerm.desc(table.lastOpenedAt)])).get();
      if (allRecents.length > maxRecentlyReadEntries) {
        final overflowIds = allRecents
            .skip(maxRecentlyReadEntries)
            .map((row) => row.anilistMangaId)
            .toList(growable: false);
        await (_database.delete(
          _database.recentlyRead,
        )..where((table) => table.anilistMangaId.isIn(overflowIds))).go();
      }
    });
  }

  Future<ChapterReadingProgress?> getReadingProgress(int mangaId) async {
    final row =
        await (_database.select(_database.readingProgressEntries)
              ..where((table) => table.anilistMangaId.equals(mangaId)))
            .getSingleOrNull();
    return row == null ? null : _mapReadingProgress(row);
  }

  Future<Map<int, ChapterReadingProgress>> getAllReadingProgress() async {
    final rows = await _database.select(_database.readingProgressEntries).get();
    return Map<int, ChapterReadingProgress>.unmodifiable({
      for (final row in rows) row.anilistMangaId: _mapReadingProgress(row),
    });
  }

  Future<void> saveReadingProgress(
    ChapterReadingProgress progress, {
    AnilistManga? manga,
  }) async {
    final mangaId = int.tryParse(progress.mangaId);
    if (mangaId == null || mangaId <= 0) {
      throw ArgumentError.value(
        progress.mangaId,
        'progress.mangaId',
        'Must parse to a strictly positive integer anilistMangaId.',
      );
    }
    final updatedAt = progress.updatedAt.toUtc().millisecondsSinceEpoch;
    final safePage = progress.pageIndex < 1 ? 1 : progress.pageIndex;
    final safeOffset = progress.pageOffsetFraction.clamp(0.0, 1.0);
    final safeChapterProgress = progress.chapterProgress.clamp(0.0, 1.0);
    await _database.transaction(() async {
      if (manga != null) {
        await _database
            .into(_database.mangas)
            .insertOnConflictUpdate(
              mangaToCompanion(manga, updatedAt: updatedAt),
            );
      } else {
        await ensureMangaPlaceholder(_database, mangaId, updatedAt: updatedAt);
      }
      await _database
          .into(_database.readingProgressEntries)
          .insertOnConflictUpdate(
            ReadingProgressEntriesCompanion.insert(
              anilistMangaId: Value(mangaId),
              chapterId: progress.chapterId,
              pageIndex: Value(safePage),
              pageOffsetFraction: Value(safeOffset),
              chapterProgress: Value(safeChapterProgress),
              completed: Value(progress.completed),
              updatedAt: updatedAt,
            ),
          );
    });
  }

  Future<Set<String>> getReadChapterIds(int mangaId) async {
    final rows = await (_database.select(
      _database.readChapters,
    )..where((table) => table.anilistMangaId.equals(mangaId))).get();
    return Set<String>.unmodifiable(rows.map((row) => row.chapterId));
  }

  Future<Map<int, Set<String>>> getAllReadChapters() async {
    final rows = await _database.select(_database.readChapters).get();
    final grouped = <int, Set<String>>{};
    for (final row in rows) {
      grouped
          .putIfAbsent(row.anilistMangaId, () => <String>{})
          .add(row.chapterId);
    }
    return Map<int, Set<String>>.unmodifiable(
      grouped.map(
        (key, value) => MapEntry(key, Set<String>.unmodifiable(value)),
      ),
    );
  }

  Future<bool> isChapterRead(
    int mangaId,
    String chapterId, {
    int? legacySourceIndex,
  }) async {
    final ids = <String>[
      chapterId,
      if (legacySourceIndex != null) 'legacy_index:$legacySourceIndex',
    ];
    final rows =
        await (_database.select(_database.readChapters)..where(
              (table) =>
                  table.anilistMangaId.equals(mangaId) &
                  table.chapterId.isIn(ids),
            ))
            .get();
    return rows.isNotEmpty;
  }

  Future<void> markChapterRead({
    required int mangaId,
    required MangaChapter chapter,
    AnilistManga? manga,
    DateTime? readAt,
  }) async {
    final timestamp =
        readAt?.toUtc().millisecondsSinceEpoch ?? _database.nowUtcMillis();
    final totalPages = chapter.pageUrls.isNotEmpty
        ? chapter.pageUrls.length
        : 1;
    await _database.transaction(() async {
      if (manga != null) {
        await _database
            .into(_database.mangas)
            .insertOnConflictUpdate(
              mangaToCompanion(manga, updatedAt: timestamp),
            );
      } else {
        await ensureMangaPlaceholder(_database, mangaId, updatedAt: timestamp);
      }
      await _database
          .into(_database.readChapters)
          .insertOnConflictUpdate(
            ReadChaptersCompanion.insert(
              anilistMangaId: mangaId,
              chapterId: chapter.id,
              legacySourceIndex: Value(chapter.sourceIndex),
              readAt: timestamp,
            ),
          );
      await _database
          .into(_database.readingProgressEntries)
          .insertOnConflictUpdate(
            ReadingProgressEntriesCompanion.insert(
              anilistMangaId: Value(mangaId),
              chapterId: chapter.id,
              pageIndex: Value(totalPages),
              pageOffsetFraction: const Value(0.0),
              chapterProgress: const Value(1.0),
              completed: const Value(true),
              updatedAt: timestamp,
            ),
          );
    });
  }

  Future<void> resetChapterProgress({
    required int mangaId,
    required MangaChapter chapter,
  }) async {
    final now = _database.nowUtcMillis();
    await _database.transaction(() async {
      await (_database.delete(_database.readChapters)..where(
            (table) =>
                table.anilistMangaId.equals(mangaId) &
                table.chapterId.isIn([
                  chapter.id,
                  'legacy_index:${chapter.sourceIndex}',
                ]),
          ))
          .go();

      final current =
          await (_database.select(_database.readingProgressEntries)
                ..where((table) => table.anilistMangaId.equals(mangaId)))
              .getSingleOrNull();
      if (current != null && current.chapterId == chapter.id) {
        await _database
            .into(_database.readingProgressEntries)
            .insertOnConflictUpdate(
              ReadingProgressEntriesCompanion.insert(
                anilistMangaId: Value(mangaId),
                chapterId: chapter.id,
                pageIndex: const Value(1),
                pageOffsetFraction: const Value(0.0),
                chapterProgress: const Value(0.0),
                completed: const Value(false),
                updatedAt: now,
              ),
            );
      }
    });
  }

  Future<List<AnilistMediaListEntry>> getAnilistMediaListCache(
    int userId,
  ) async {
    final query =
        _database.select(_database.anilistMediaListCache).join([
            innerJoin(
              _database.mangas,
              _database.mangas.anilistMangaId.equalsExp(
                _database.anilistMediaListCache.anilistMangaId,
              ),
            ),
          ])
          ..where(_database.anilistMediaListCache.anilistUserId.equals(userId))
          ..orderBy([
            OrderingTerm.desc(_database.anilistMediaListCache.remoteUpdatedAt),
          ]);
    final rows = await query.get();
    final result = <AnilistMediaListEntry>[];
    for (final row in rows) {
      final entry = row.readTable(_database.anilistMediaListCache);
      final manga = row.readTable(_database.mangas);
      final status = AnilistMediaListStatus.fromApiValue(entry.status);
      if (status == null) continue;
      result.add(
        AnilistMediaListEntry(
          id: entry.entryId,
          mediaId: entry.anilistMangaId,
          status: status,
          progress: entry.progress,
          repeat: entry.repeatCount,
          updatedAt: entry.remoteUpdatedAt,
          media: mangaFromRow(manga),
        ),
      );
    }
    return List<AnilistMediaListEntry>.unmodifiable(result);
  }

  Future<void> replaceAnilistMediaListCache({
    required int userId,
    required List<AnilistMediaListEntry> entries,
  }) async {
    if (userId <= 0) {
      throw ArgumentError.value(userId, 'userId', 'Must be strictly positive.');
    }
    final now = _database.nowUtcMillis();
    await _database.transaction(() async {
      await _database.delete(_database.anilistMediaListCache).go();
      for (final entry in entries) {
        if (entry.mediaId <= 0 || entry.id <= 0) continue;
        if (entry.media != null) {
          await _database
              .into(_database.mangas)
              .insertOnConflictUpdate(
                mangaToCompanion(entry.media!, updatedAt: now),
              );
        } else {
          await ensureMangaPlaceholder(
            _database,
            entry.mediaId,
            updatedAt: now,
          );
        }
        await _database
            .into(_database.anilistMediaListCache)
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
      }
    });
  }

  Future<void> clearAnilistSessionData() async {
    await _database.transaction(() async {
      await _database.delete(_database.anilistMediaListCache).go();
      await _database.delete(_database.pendingSyncMutations).go();
      await (_database.delete(_database.appSettings)..where(
            (table) => table.settingKey.equals(
              SettingsRepository.keyAnilistUserProfileJson,
            ),
          ))
          .go();
    });
  }

  /// Dernier numéro de chapitre connu par manga (`chapter_update_state`),
  /// utilisé pour le badge `+N nouv.` de *Continuer la lecture*.
  Future<Map<int, double>> getLatestKnownChapterNumbers() async {
    final rows = await _database.select(_database.chapterUpdateStates).get();
    return <int, double>{
      for (final row in rows)
        if (row.lastKnownNumericNumber != null)
          row.anilistMangaId: row.lastKnownNumericNumber!,
    };
  }

  /// Queries Drift tables (`reading_progress`, `recently_read`, `favorites`,
  /// `mangas`, `downloaded_chapters`) to feed all 8 real `LibrarySortBy` criteria.
  Future<Map<int, LibrarySortMetrics>> getSortMetrics() async {
    final progressRows = await _database
        .select(_database.readingProgressEntries)
        .get();
    final recentRows = await _database.select(_database.recentlyRead).get();
    final favoriteRows = await _database.select(_database.favorites).get();
    final mangaRows = await _database.select(_database.mangas).get();
    final downloadRows = await _database
        .select(_database.downloadedChapters)
        .get();

    final lastReadMap = <int, DateTime>{};
    for (final row in progressRows) {
      lastReadMap[row.anilistMangaId] = DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      );
    }
    for (final row in recentRows) {
      final openedAt = DateTime.fromMillisecondsSinceEpoch(
        row.lastOpenedAt,
        isUtc: true,
      );
      final existing = lastReadMap[row.anilistMangaId];
      if (existing == null || openedAt.isAfter(existing)) {
        lastReadMap[row.anilistMangaId] = openedAt;
      }
    }

    final addedMap = <int, DateTime>{
      for (final row in favoriteRows)
        row.anilistMangaId: DateTime.fromMillisecondsSinceEpoch(
          row.addedAt,
          isUtc: true,
        ),
    };

    final updatedMap = <int, DateTime>{
      for (final row in mangaRows)
        row.anilistMangaId: DateTime.fromMillisecondsSinceEpoch(
          row.updatedAt,
          isUtc: true,
        ),
    };

    final downloadedBytesMap = <int, int>{};
    for (final row in downloadRows) {
      downloadedBytesMap.update(
        row.anilistMangaId,
        (total) => total + row.totalSizeBytes,
        ifAbsent: () => row.totalSizeBytes,
      );
    }

    final allIds = <int>{
      ...lastReadMap.keys,
      ...addedMap.keys,
      ...updatedMap.keys,
      ...downloadedBytesMap.keys,
    };

    return Map<int, LibrarySortMetrics>.unmodifiable({
      for (final id in allIds)
        id: LibrarySortMetrics(
          lastReadAt: lastReadMap[id],
          lastUpdatedAt: updatedMap[id] ?? lastReadMap[id] ?? addedMap[id],
          addedAt: addedMap[id],
          downloadedBytes: downloadedBytesMap[id] ?? 0,
        ),
    });
  }

  Future<void> deleteDownloadedChaptersForManga(int mangaId) async {
    await (_database.delete(
      _database.downloadedChapters,
    )..where((table) => table.anilistMangaId.equals(mangaId))).go();
  }

  ChapterReadingProgress _mapReadingProgress(ReadingProgressRow row) {
    return ChapterReadingProgress(
      mangaId: row.anilistMangaId.toString(),
      chapterId: row.chapterId,
      pageIndex: row.pageIndex,
      pageOffsetFraction: row.pageOffsetFraction,
      chapterProgress: row.chapterProgress,
      completed: row.completed,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }
}

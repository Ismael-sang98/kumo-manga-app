import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class ChapterCheckRunResult {
  const ChapterCheckRunResult({
    required this.checkedCount,
    required this.failedCount,
    required this.updates,
  });

  final int checkedCount;
  final int failedCount;
  final List<ChapterUpdateNotification> updates;
}

typedef WatchedMangaChaptersFetcher =
    Future<({String sourceId, List<MangaChapter> chapters})?> Function(
      AnilistManga manga,
    );

typedef DelayCallback = Future<void> Function(Duration duration);

/// Background & manual chapter update checker backed by Drift
/// `chapter_update_state` with bounded pacing (`1 req / 2 s`) and per-manga
/// error isolation.
class ChapterUpdateCheckerService {
  ChapterUpdateCheckerService({
    required KumoDatabase database,
    required LocalNotificationAdapter notificationAdapter,
    required WatchedMangaChaptersFetcher chaptersFetcher,
    this.requestInterval = const Duration(seconds: 2),
    DelayCallback? delayCallback,
  }) : _database = database, // ignore: prefer_initializing_formals
       _notifications = notificationAdapter,
       // ignore: prefer_initializing_formals
       _chaptersFetcher = chaptersFetcher,
       _delay = delayCallback ?? Future<void>.delayed;

  final KumoDatabase _database;
  final LocalNotificationAdapter _notifications;
  final WatchedMangaChaptersFetcher _chaptersFetcher;
  final Duration requestInterval;
  final DelayCallback _delay;

  /// Collects watched mangas:
  /// `(favorites where notificationsEnabled == true)`
  /// UNION `(anilist_media_list_cache where status IN ('CURRENT','REPEATING')
  ///         and not explicitly muted in favorites)`.
  Future<List<AnilistManga>> getWatchedMangas() async {
    final favoriteRows = await _database.select(_database.favorites).get();
    final mutedIds = <int>{};
    final watchedIds = <int>{};

    for (final fav in favoriteRows) {
      if (fav.notificationsEnabled) {
        watchedIds.add(fav.anilistMangaId);
      } else {
        mutedIds.add(fav.anilistMangaId);
      }
    }

    final anilistRows =
        await (_database.select(_database.anilistMediaListCache)..where(
              (t) => t.status.isIn(const <String>['CURRENT', 'REPEATING']),
            ))
            .get();
    for (final row in anilistRows) {
      if (!mutedIds.contains(row.anilistMangaId)) {
        watchedIds.add(row.anilistMangaId);
      }
    }

    if (watchedIds.isEmpty) return const <AnilistManga>[];

    final mangaRows =
        await (_database.select(_database.mangas)
              ..where((t) => t.anilistMangaId.isIn(watchedIds))
              ..orderBy([(t) => OrderingTerm.asc(t.anilistMangaId)]))
            .get();
    return mangaRows.map(mangaFromRow).toList(growable: false);
  }

  Future<ChapterCheckRunResult> checkForUpdates() async {
    final watched = await getWatchedMangas();
    if (watched.isEmpty) {
      return const ChapterCheckRunResult(
        checkedCount: 0,
        failedCount: 0,
        updates: <ChapterUpdateNotification>[],
      );
    }

    final updates = <ChapterUpdateNotification>[];
    var checked = 0;
    var failed = 0;

    for (var i = 0; i < watched.length; i++) {
      if (i > 0 && requestInterval > Duration.zero) {
        await _delay(requestInterval);
      }

      final manga = watched[i];
      try {
        final fetched = await _chaptersFetcher(manga);
        checked++;
        if (fetched == null || fetched.chapters.isEmpty) continue;

        final notification = await _evaluateAndPersistSnapshot(
          manga: manga,
          sourceId: fetched.sourceId,
          chapters: fetched.chapters,
        );
        if (notification != null) {
          updates.add(notification);
        }
      } catch (_) {
        // Isolate per-manga source errors so remaining watched mangas still run.
        failed++;
      }
    }

    if (updates.isNotEmpty) {
      await _notifications.showChapterUpdates(updates);
    }

    return ChapterCheckRunResult(
      checkedCount: checked,
      failedCount: failed,
      updates: List<ChapterUpdateNotification>.unmodifiable(updates),
    );
  }

  Future<ChapterUpdateNotification?> _evaluateAndPersistSnapshot({
    required AnilistManga manga,
    required String sourceId,
    required List<MangaChapter> chapters,
  }) async {
    final now = _database.nowUtcMillis();
    final existing = await (_database.select(
      _database.chapterUpdateStates,
    )..where((t) => t.anilistMangaId.equals(manga.id))).getSingleOrNull();

    final currentIds = chapters.map((c) => c.id).toSet();
    final latestChapter = _pickLatestChapter(chapters);
    final latestNumber = latestChapter.numericNumber;

    // First run for this manga -> record baseline without firing false alert.
    if (existing == null) {
      await _database
          .into(_database.chapterUpdateStates)
          .insertOnConflictUpdate(
            ChapterUpdateStatesCompanion.insert(
              anilistMangaId: Value(manga.id),
              sourceId: sourceId,
              lastKnownChapterId: latestChapter.id,
              lastKnownNumericNumber: Value(latestNumber),
              knownChapterIdsJson: Value(
                jsonEncode(currentIds.toList(growable: false)),
              ),
              lastCheckedAt: now,
              lastNotifiedAt: const Value(null),
            ),
          );
      return null;
    }

    final previousIds = _decodeStringSet(existing.knownChapterIdsJson);
    final prevMaxNum = existing.lastKnownNumericNumber;

    // Genuinely new chapters = unseen IDs whose numeric number exceeds previous
    // max (prevents false alerts on source reordering or old chapter backfills).
    final newChapters = chapters
        .where((chapter) {
          if (previousIds.contains(chapter.id)) return false;
          final numVal = chapter.numericNumber;
          if (prevMaxNum != null && numVal != null) {
            return numVal > prevMaxNum;
          }
          return true;
        })
        .toList(growable: false);

    final mergedIds = <String>{...previousIds, ...currentIds};
    final effectiveMaxNum =
        (latestNumber != null &&
            (prevMaxNum == null || latestNumber > prevMaxNum))
        ? latestNumber
        : prevMaxNum;
    final effectiveLatestId = newChapters.isNotEmpty
        ? _pickLatestChapter(newChapters).id
        : existing.lastKnownChapterId;

    await _database
        .into(_database.chapterUpdateStates)
        .insertOnConflictUpdate(
          ChapterUpdateStatesCompanion.insert(
            anilistMangaId: Value(manga.id),
            sourceId: sourceId,
            lastKnownChapterId: effectiveLatestId,
            lastKnownNumericNumber: Value(effectiveMaxNum),
            knownChapterIdsJson: Value(
              jsonEncode(mergedIds.toList(growable: false)),
            ),
            lastCheckedAt: now,
            lastNotifiedAt: Value(
              newChapters.isNotEmpty ? now : existing.lastNotifiedAt,
            ),
          ),
        );

    if (newChapters.isEmpty) return null;

    final newest = _pickLatestChapter(newChapters);
    return ChapterUpdateNotification(
      mangaId: manga.id,
      mangaTitle: manga.titleRomaji,
      newChaptersCount: newChapters.length,
      latestChapterLabel: newest.title,
    );
  }

  MangaChapter _pickLatestChapter(List<MangaChapter> chapters) {
    var best = chapters.first;
    var bestNum = best.numericNumber;
    for (final chapter in chapters.skip(1)) {
      final candidateNum = chapter.numericNumber;
      if (candidateNum != null && (bestNum == null || candidateNum > bestNum)) {
        best = chapter;
        bestNum = candidateNum;
      }
    }
    return best;
  }

  Set<String> _decodeStringSet(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<Object?>) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {
      // Ignore corrupt snapshot list.
    }
    return <String>{};
  }
}

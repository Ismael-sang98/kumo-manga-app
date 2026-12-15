import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/models/offline_download.dart';

class DownloadedChapterRecord {
  const DownloadedChapterRecord({
    required this.mangaId,
    required this.sourceId,
    required this.chapter,
    required this.expectedPages,
    required this.presentPages,
    required this.totalSizeBytes,
    required this.manifestStatus,
    required this.isProtected,
    required this.downloadedAt,
    required this.lastAccessedAt,
    required this.schemaVersion,
  });

  final int mangaId;
  final String sourceId;
  final MangaChapter chapter;
  final int expectedPages;
  final int presentPages;
  final int totalSizeBytes;
  final ManifestStatus manifestStatus;
  final bool isProtected;
  final DateTime downloadedAt;
  final DateTime lastAccessedAt;
  final int schemaVersion;
}

class PersistedDownloadTaskRecord {
  const PersistedDownloadTaskRecord({
    required this.taskId,
    required this.manga,
    required this.sourceId,
    required this.chapter,
    required this.status,
    required this.progress,
    required this.downloadedPages,
    required this.totalPages,
    required this.isProtected,
    required this.queuedAt,
    required this.updatedAt,
    this.errorCode,
    this.errorMessage,
  });

  final String taskId;
  final AnilistManga manga;
  final String sourceId;
  final MangaChapter chapter;
  final DownloadTaskStatus status;
  final double progress;
  final int downloadedPages;
  final int totalPages;
  final String? errorCode;
  final String? errorMessage;
  final bool isProtected;
  final DateTime queuedAt;
  final DateTime updatedAt;
}

class DownloadRepository {
  const DownloadRepository(this._database);

  final KumoDatabase _database;

  static String buildTaskId(int mangaId, String chapterId) =>
      '${mangaId}_$chapterId';

  Future<List<PersistedDownloadTaskRecord>> getAllTasks() async {
    final query = _database.select(_database.downloadTasks).join([
      innerJoin(
        _database.mangas,
        _database.mangas.anilistMangaId.equalsExp(
          _database.downloadTasks.anilistMangaId,
        ),
      ),
    ])..orderBy([OrderingTerm.asc(_database.downloadTasks.queuedAt)]);
    final rows = await query.get();
    return rows.map(_mapTaskRow).toList(growable: false);
  }

  Future<List<PersistedDownloadTaskRecord>> getTasksByStatuses(
    Set<DownloadTaskStatus> statuses,
  ) async {
    if (statuses.isEmpty) return const <PersistedDownloadTaskRecord>[];
    final names = statuses.map((s) => s.name).toList(growable: false);
    final query =
        _database.select(_database.downloadTasks).join([
            innerJoin(
              _database.mangas,
              _database.mangas.anilistMangaId.equalsExp(
                _database.downloadTasks.anilistMangaId,
              ),
            ),
          ])
          ..where(_database.downloadTasks.status.isIn(names))
          ..orderBy([OrderingTerm.asc(_database.downloadTasks.queuedAt)]);
    final rows = await query.get();
    return rows.map(_mapTaskRow).toList(growable: false);
  }

  Future<PersistedDownloadTaskRecord?> getTask(
    int mangaId,
    String chapterId,
  ) async {
    final query =
        _database.select(_database.downloadTasks).join([
          innerJoin(
            _database.mangas,
            _database.mangas.anilistMangaId.equalsExp(
              _database.downloadTasks.anilistMangaId,
            ),
          ),
        ])..where(
          _database.downloadTasks.anilistMangaId.equals(mangaId) &
              _database.downloadTasks.chapterId.equals(chapterId),
        );
    final row = await query.getSingleOrNull();
    return row == null ? null : _mapTaskRow(row);
  }

  Future<String> upsertTask({
    required AnilistManga manga,
    required MangaChapter chapter,
    String sourceId = KumoDatabase.animeSamaSourceId,
    DownloadTaskStatus status = DownloadTaskStatus.pending,
    double progress = 0.0,
    int downloadedPages = 0,
    int? totalPages,
    String? errorCode,
    String? errorMessage,
    bool isProtected = false,
    DateTime? queuedAt,
  }) async {
    final now = _database.nowUtcMillis();
    final queuedAtMs = queuedAt?.toUtc().millisecondsSinceEpoch ?? now;
    final taskId = buildTaskId(manga.id, chapter.id);
    final resolvedTotalPages = totalPages ?? chapter.pageUrls.length;
    await _database.transaction(() async {
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
      await _database
          .into(_database.downloadTasks)
          .insertOnConflictUpdate(
            DownloadTasksCompanion.insert(
              taskId: taskId,
              anilistMangaId: manga.id,
              sourceId: sourceId,
              chapterId: chapter.id,
              chapterTitle: chapter.title,
              sourceIndex: Value(chapter.sourceIndex),
              chapterPayloadJson: jsonEncode(chapter.toLocalJson()),
              status: status.name,
              progress: Value(progress.clamp(0.0, 1.0)),
              downloadedPages: Value(downloadedPages < 0 ? 0 : downloadedPages),
              totalPages: Value(
                resolvedTotalPages < 0 ? 0 : resolvedTotalPages,
              ),
              errorCode: Value(errorCode),
              errorMessage: Value(errorMessage),
              isProtected: Value(isProtected),
              queuedAt: queuedAtMs,
              updatedAt: now,
            ),
          );
    });
    return taskId;
  }

  Future<void> updateTaskProgress({
    required String taskId,
    required DownloadTaskStatus status,
    required double progress,
    required int downloadedPages,
    String? errorCode,
    String? errorMessage,
  }) async {
    await (_database.update(
      _database.downloadTasks,
    )..where((table) => table.taskId.equals(taskId))).write(
      DownloadTasksCompanion(
        status: Value(status.name),
        progress: Value(progress.clamp(0.0, 1.0)),
        downloadedPages: Value(downloadedPages < 0 ? 0 : downloadedPages),
        errorCode: Value(errorCode),
        errorMessage: Value(errorMessage),
        updatedAt: Value(_database.nowUtcMillis()),
      ),
    );
  }

  Future<void> deleteTask(String taskId) async {
    await (_database.delete(
      _database.downloadTasks,
    )..where((table) => table.taskId.equals(taskId))).go();
  }

  Future<void> deleteTaskByChapter(int mangaId, String chapterId) async {
    await (_database.delete(_database.downloadTasks)..where(
          (table) =>
              table.anilistMangaId.equals(mangaId) &
              table.chapterId.equals(chapterId),
        ))
        .go();
  }

  Future<List<DownloadedChapterRecord>> getDownloadedChaptersForManga(
    int mangaId,
  ) async {
    final rows =
        await (_database.select(_database.downloadedChapters)
              ..where((table) => table.anilistMangaId.equals(mangaId))
              ..orderBy([(table) => OrderingTerm.desc(table.sourceIndex)]))
            .get();
    return rows.map(_mapDownloadedChapter).toList(growable: false);
  }

  Future<List<DownloadedChapterRecord>> getAllDownloadedChapters() async {
    final rows = await _database.select(_database.downloadedChapters).get();
    return rows.map(_mapDownloadedChapter).toList(growable: false);
  }

  Future<List<OfflineMangaDownload>> getAllOfflineDownloads() async {
    final query =
        _database.select(_database.downloadedChapters).join([
          innerJoin(
            _database.mangas,
            _database.mangas.anilistMangaId.equalsExp(
              _database.downloadedChapters.anilistMangaId,
            ),
          ),
        ])..where(
          _database.downloadedChapters.manifestStatus.equals(
            ManifestStatus.completed.name,
          ),
        );
    final rows = await query.get();
    final mangasById = <int, AnilistManga>{};
    final chaptersByManga = <int, List<MangaChapter>>{};
    final totalBytesByManga = <int, int>{};
    final latestAccessByManga = <int, int>{};

    for (final row in rows) {
      final chapterRow = row.readTable(_database.downloadedChapters);
      final mangaRow = row.readTable(_database.mangas);
      final mangaId = chapterRow.anilistMangaId;
      mangasById.putIfAbsent(mangaId, () => mangaFromRow(mangaRow));
      chaptersByManga
          .putIfAbsent(mangaId, () => <MangaChapter>[])
          .add(_mapDownloadedChapter(chapterRow).chapter);
      totalBytesByManga[mangaId] =
          (totalBytesByManga[mangaId] ?? 0) + chapterRow.totalSizeBytes;
      final previousLatest = latestAccessByManga[mangaId] ?? 0;
      if (chapterRow.lastAccessedAt > previousLatest) {
        latestAccessByManga[mangaId] = chapterRow.lastAccessedAt;
      }
    }

    return mangasById.entries
        .map((entry) {
          final chapters = List<MangaChapter>.of(
            chaptersByManga[entry.key] ?? const <MangaChapter>[],
          )..sort((a, b) => b.sourceIndex.compareTo(a.sourceIndex));
          final latestAccess = latestAccessByManga[entry.key];
          return OfflineMangaDownload(
            manga: entry.value,
            chapters: List<MangaChapter>.unmodifiable(chapters),
            totalSize: totalBytesByManga[entry.key] ?? 0,
            lastRead: latestAccess == null || latestAccess <= 0
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    latestAccess,
                    isUtc: true,
                  ),
          );
        })
        .toList(growable: false);
  }

  Future<int> getTotalDownloadedSizeBytes() async {
    final sumExpression = _database.downloadedChapters.totalSizeBytes.sum();
    final query = _database.selectOnly(_database.downloadedChapters)
      ..addColumns([sumExpression])
      ..where(
        _database.downloadedChapters.manifestStatus.equals(
          ManifestStatus.completed.name,
        ),
      );
    final row = await query.getSingle();
    return row.read(sumExpression) ?? 0;
  }

  Future<int> getMangaDownloadedSizeBytes(int mangaId) async {
    final sumExpression = _database.downloadedChapters.totalSizeBytes.sum();
    final query = _database.selectOnly(_database.downloadedChapters)
      ..addColumns([sumExpression])
      ..where(
        _database.downloadedChapters.anilistMangaId.equals(mangaId) &
            _database.downloadedChapters.manifestStatus.equals(
              ManifestStatus.completed.name,
            ),
      );
    final row = await query.getSingle();
    return row.read(sumExpression) ?? 0;
  }

  Future<void> upsertDownloadedChapter({
    required AnilistManga manga,
    required MangaChapter chapter,
    required int expectedPages,
    required int presentPages,
    required int totalSizeBytes,
    required ManifestStatus manifestStatus,
    String sourceId = KumoDatabase.animeSamaSourceId,
    bool isProtected = false,
    DateTime? downloadedAt,
    DateTime? lastAccessedAt,
  }) async {
    if (expectedPages <= 0) {
      throw ArgumentError.value(
        expectedPages,
        'expectedPages',
        'Must be strictly positive.',
      );
    }
    final now = _database.nowUtcMillis();
    final downloadedAtMs = downloadedAt?.toUtc().millisecondsSinceEpoch ?? now;
    final lastAccessedAtMs =
        lastAccessedAt?.toUtc().millisecondsSinceEpoch ?? downloadedAtMs;
    await _database.transaction(() async {
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
      await _database
          .into(_database.downloadedChapters)
          .insertOnConflictUpdate(
            DownloadedChaptersCompanion.insert(
              anilistMangaId: manga.id,
              chapterId: chapter.id,
              sourceId: sourceId,
              chapterTitle: chapter.title,
              sourceIndex: Value(chapter.sourceIndex),
              pageUrlsJson: jsonEncode(
                chapter.pageUrls
                    .map((uri) => uri.toString())
                    .toList(growable: false),
              ),
              headersJson: Value(jsonEncode(chapter.headers)),
              expectedPages: expectedPages,
              presentPages: presentPages < 0 ? 0 : presentPages,
              totalSizeBytes: Value(totalSizeBytes < 0 ? 0 : totalSizeBytes),
              manifestStatus: manifestStatus.name,
              isProtected: Value(isProtected),
              downloadedAt: downloadedAtMs,
              lastAccessedAt: lastAccessedAtMs,
            ),
          );
      if (manifestStatus == ManifestStatus.completed) {
        await (_database.delete(_database.downloadTasks)..where(
              (table) =>
                  table.anilistMangaId.equals(manga.id) &
                  table.chapterId.equals(chapter.id),
            ))
            .go();
      }
    });
  }

  Future<void> touchChapterLastAccessed(
    int mangaId,
    String chapterId, {
    DateTime? accessedAt,
  }) async {
    final timestamp =
        accessedAt?.toUtc().millisecondsSinceEpoch ?? _database.nowUtcMillis();
    await (_database.update(_database.downloadedChapters)..where(
          (table) =>
              table.anilistMangaId.equals(mangaId) &
              table.chapterId.equals(chapterId),
        ))
        .write(DownloadedChaptersCompanion(lastAccessedAt: Value(timestamp)));
  }

  Future<void> setChapterProtected(
    int mangaId,
    String chapterId,
    bool isProtected,
  ) async {
    await (_database.update(_database.downloadedChapters)..where(
          (table) =>
              table.anilistMangaId.equals(mangaId) &
              table.chapterId.equals(chapterId),
        ))
        .write(DownloadedChaptersCompanion(isProtected: Value(isProtected)));
  }

  Future<void> deleteDownloadedChapter(int mangaId, String chapterId) async {
    await _database.transaction(() async {
      await (_database.delete(_database.downloadedChapters)..where(
            (table) =>
                table.anilistMangaId.equals(mangaId) &
                table.chapterId.equals(chapterId),
          ))
          .go();
      await (_database.delete(_database.downloadTasks)..where(
            (table) =>
                table.anilistMangaId.equals(mangaId) &
                table.chapterId.equals(chapterId),
          ))
          .go();
    });
  }

  Future<void> deleteAllDownloadsForManga(int mangaId) async {
    await _database.transaction(() async {
      await (_database.delete(
        _database.downloadedChapters,
      )..where((table) => table.anilistMangaId.equals(mangaId))).go();
      await (_database.delete(
        _database.downloadTasks,
      )..where((table) => table.anilistMangaId.equals(mangaId))).go();
    });
  }

  PersistedDownloadTaskRecord _mapTaskRow(TypedResult row) {
    final task = row.readTable(_database.downloadTasks);
    final manga = row.readTable(_database.mangas);
    final chapter = _decodeChapterPayload(
      task.chapterPayloadJson,
      fallbackId: task.chapterId,
      fallbackTitle: task.chapterTitle,
      fallbackSourceIndex: task.sourceIndex,
    );
    return PersistedDownloadTaskRecord(
      taskId: task.taskId,
      manga: mangaFromRow(manga),
      sourceId: task.sourceId,
      chapter: chapter,
      status: DownloadTaskStatus.values.firstWhere(
        (value) => value.name == task.status,
        orElse: () => DownloadTaskStatus.pending,
      ),
      progress: task.progress,
      downloadedPages: task.downloadedPages,
      totalPages: task.totalPages,
      errorCode: task.errorCode,
      errorMessage: task.errorMessage,
      isProtected: task.isProtected,
      queuedAt: DateTime.fromMillisecondsSinceEpoch(task.queuedAt, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        task.updatedAt,
        isUtc: true,
      ),
    );
  }

  DownloadedChapterRecord _mapDownloadedChapter(DownloadedChapterRow row) {
    final pageUrls = decodeStringListJson(
      row.pageUrlsJson,
    ).map(Uri.tryParse).whereType<Uri>().toList(growable: false);
    final headers = decodeStringMapJson(row.headersJson);
    return DownloadedChapterRecord(
      mangaId: row.anilistMangaId,
      sourceId: row.sourceId,
      chapter: MangaChapter(
        id: row.chapterId,
        title: row.chapterTitle,
        sourceIndex: row.sourceIndex,
        pageUrls: List<Uri>.unmodifiable(pageUrls),
        headers: headers,
      ),
      expectedPages: row.expectedPages,
      presentPages: row.presentPages,
      totalSizeBytes: row.totalSizeBytes,
      manifestStatus: ManifestStatus.values.firstWhere(
        (value) => value.name == row.manifestStatus,
        orElse: () => ManifestStatus.incomplete,
      ),
      isProtected: row.isProtected,
      downloadedAt: DateTime.fromMillisecondsSinceEpoch(
        row.downloadedAt,
        isUtc: true,
      ),
      lastAccessedAt: DateTime.fromMillisecondsSinceEpoch(
        row.lastAccessedAt,
        isUtc: true,
      ),
      schemaVersion: row.schemaVersion,
    );
  }

  MangaChapter _decodeChapterPayload(
    String rawJson, {
    required String fallbackId,
    required String fallbackTitle,
    required int fallbackSourceIndex,
  }) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is Map<Object?, Object?>) {
        return MangaChapter.fromLocalJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Fall back to column metadata if JSON payload is corrupted.
    }
    return MangaChapter(
      id: fallbackId,
      title: fallbackTitle,
      sourceIndex: fallbackSourceIndex,
      pageUrls: const <Uri>[],
      headers: const <String, String>{},
    );
  }
}

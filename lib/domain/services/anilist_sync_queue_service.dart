import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';

enum SyncMutationType {
  updateProgress('updateProgress'),
  setStatus('setStatus'),
  unfollow('unfollow');

  const SyncMutationType(this.dbValue);
  final String dbValue;

  static SyncMutationType fromDb(String value) => switch (value) {
    'updateProgress' => SyncMutationType.updateProgress,
    'setStatus' => SyncMutationType.setStatus,
    'unfollow' => SyncMutationType.unfollow,
    _ => throw FormatException('Unknown mutation type: $value'),
  };
}

class PendingSyncMutationRecord {
  const PendingSyncMutationRecord({
    required this.mediaId,
    required this.type,
    required this.payload,
    required this.queueStatus,
    required this.retryCount,
    required this.nextRetryAt,
    this.lastError,
  });

  final int mediaId;
  final SyncMutationType type;
  final Map<String, Object?> payload;
  final String queueStatus;
  final int retryCount;
  final DateTime nextRetryAt;
  final String? lastError;

  int? get progress => switch (payload['progress']) {
    int value => value,
    num value => value.toInt(),
    _ => null,
  };

  int? get entryId => switch (payload['entryId']) {
    int value => value,
    num value => value.toInt(),
    _ => null,
  };

  AnilistMediaListStatus? get status {
    final raw = payload['status']?.toString();
    return raw == null ? null : AnilistMediaListStatus.fromApiValue(raw);
  }
}

class SyncQueueSummary {
  const SyncQueueSummary({
    required this.pendingCount,
    required this.failedPermanentCount,
  });

  static const empty = SyncQueueSummary(
    pendingCount: 0,
    failedPermanentCount: 0,
  );

  final int pendingCount;
  final int failedPermanentCount;

  int get totalCount => pendingCount + failedPermanentCount;
}

class SyncDrainResult {
  const SyncDrainResult({
    required this.succeeded,
    required this.deferred,
    required this.failedPermanent,
    required this.sessionRevoked,
  });

  final int succeeded;
  final int deferred;
  final int failedPermanent;
  final bool sessionRevoked;
}

class SyncMutationOutcome {
  const SyncMutationOutcome._({
    required this.isSuccess,
    required this.isUnauthorized,
    this.errorMessage,
    this.retryAfterSeconds,
  });

  const SyncMutationOutcome.success()
    : this._(isSuccess: true, isUnauthorized: false);

  const SyncMutationOutcome.unauthorized({String? errorMessage})
    : this._(
        isSuccess: false,
        isUnauthorized: true,
        errorMessage: errorMessage ?? 'Session AniList expirée (401).',
      );

  const SyncMutationOutcome.retryableFailure({
    required String errorMessage,
    int? retryAfterSeconds,
  }) : this._(
         isSuccess: false,
         isUnauthorized: false,
         errorMessage: errorMessage,
         retryAfterSeconds: retryAfterSeconds,
       );

  final bool isSuccess;
  final bool isUnauthorized;
  final String? errorMessage;
  final int? retryAfterSeconds;
}

typedef SyncMutationExecutor =
    Future<SyncMutationOutcome> Function(PendingSyncMutationRecord mutation);

/// ACID offline sync queue backed by Drift `pending_sync_mutations`.
class AnilistSyncQueueService {
  AnilistSyncQueueService(
    this._database, {
    LibraryRepository? libraryRepository,
  }) : _libraryRepository = libraryRepository ?? LibraryRepository(_database);

  static const int maxRetries = 10;
  static const int baseBackoffSeconds = 5;
  static const int maxBackoffSeconds = 600;
  static const String deferredErrorCode = 'ERR_ANILIST_SYNC_DEFERRED';

  final KumoDatabase _database;
  final LibraryRepository _libraryRepository;

  /// Pure exponential backoff (`5s..600s`) respecting optional `Retry-After`.
  static int computeBackoffSeconds(int retryCount, {int? retryAfterSeconds}) {
    final exponent = (retryCount <= 1 ? 0 : retryCount - 1).clamp(0, 10);
    final expSeconds = math.min(
      maxBackoffSeconds,
      baseBackoffSeconds * (1 << exponent),
    );
    if (retryAfterSeconds != null && retryAfterSeconds > expSeconds) {
      return math.min(maxBackoffSeconds, retryAfterSeconds);
    }
    return expSeconds;
  }

  /// Enqueues an `updateProgress` mutation in an ACID transaction, coalescing
  /// with any existing queued progress using `max(existing, progress)`.
  Future<void> enqueueUpdateProgress({
    required int mediaId,
    required int progress,
    AnilistManga? manga,
  }) async {
    if (mediaId <= 0 || progress <= 0) return;
    final now = _database.nowUtcMillis();

    await _database.transaction(() async {
      await _ensureMangaRow(mediaId, manga: manga, updatedAt: now);

      final existing =
          await (_database.select(_database.pendingSyncMutations)..where(
                (t) =>
                    t.anilistMangaId.equals(mediaId) &
                    t.mutationType.equals(
                      SyncMutationType.updateProgress.dbValue,
                    ),
              ))
              .getSingleOrNull();

      var effectiveProgress = progress;
      var createdAt = now;
      if (existing != null) {
        createdAt = existing.createdAt;
        final decoded = _decodePayload(existing.payloadJson);
        final prevProgress = switch (decoded['progress']) {
          int v => v,
          num v => v.toInt(),
          _ => 0,
        };
        if (prevProgress > effectiveProgress) {
          effectiveProgress = prevProgress;
        }
      }

      await _database
          .into(_database.pendingSyncMutations)
          .insertOnConflictUpdate(
            PendingSyncMutationsCompanion.insert(
              anilistMangaId: mediaId,
              mutationType: SyncMutationType.updateProgress.dbValue,
              payloadJson: jsonEncode(<String, Object?>{
                'progress': effectiveProgress,
              }),
              queueStatus: const Value('pending'),
              retryCount: const Value(0),
              nextRetryAt: const Value(0),
              lastError: const Value(null),
              createdAt: createdAt,
              updatedAt: now,
            ),
          );
    });
  }

  /// Enqueues a `setStatus` mutation in an ACID transaction and cancels any
  /// conflicting queued `unfollow` for the same manga.
  Future<void> enqueueSetStatus({
    required int mediaId,
    required AnilistMediaListStatus status,
    AnilistManga? manga,
  }) async {
    if (mediaId <= 0) return;
    final now = _database.nowUtcMillis();

    await _database.transaction(() async {
      await _ensureMangaRow(mediaId, manga: manga, updatedAt: now);

      await (_database.delete(_database.pendingSyncMutations)..where(
            (t) =>
                t.anilistMangaId.equals(mediaId) &
                t.mutationType.equals(SyncMutationType.unfollow.dbValue),
          ))
          .go();

      await _database
          .into(_database.pendingSyncMutations)
          .insertOnConflictUpdate(
            PendingSyncMutationsCompanion.insert(
              anilistMangaId: mediaId,
              mutationType: SyncMutationType.setStatus.dbValue,
              payloadJson: jsonEncode(<String, Object?>{
                'status': status.apiValue,
              }),
              queueStatus: const Value('pending'),
              retryCount: const Value(0),
              nextRetryAt: const Value(0),
              lastError: const Value(null),
              createdAt: now,
              updatedAt: now,
            ),
          );
    });
  }

  /// Enqueues an `unfollow` mutation in an ACID transaction and cancels any
  /// conflicting queued `setStatus` or `updateProgress` for the same manga.
  Future<void> enqueueUnfollow({
    required int mediaId,
    required int entryId,
  }) async {
    if (mediaId <= 0 || entryId <= 0) return;
    final now = _database.nowUtcMillis();

    await _database.transaction(() async {
      await ensureMangaPlaceholder(_database, mediaId, updatedAt: now);

      await (_database.delete(_database.pendingSyncMutations)..where(
            (t) =>
                t.anilistMangaId.equals(mediaId) &
                t.mutationType.isIn([
                  SyncMutationType.setStatus.dbValue,
                  SyncMutationType.updateProgress.dbValue,
                ]),
          ))
          .go();

      await _database
          .into(_database.pendingSyncMutations)
          .insertOnConflictUpdate(
            PendingSyncMutationsCompanion.insert(
              anilistMangaId: mediaId,
              mutationType: SyncMutationType.unfollow.dbValue,
              payloadJson: jsonEncode(<String, Object?>{'entryId': entryId}),
              queueStatus: const Value('pending'),
              retryCount: const Value(0),
              nextRetryAt: const Value(0),
              lastError: const Value(null),
              createdAt: now,
              updatedAt: now,
            ),
          );
    });
  }

  Future<SyncQueueSummary> getSummary() async {
    final rows = await _database.select(_database.pendingSyncMutations).get();
    var pending = 0;
    var failedPermanent = 0;
    for (final row in rows) {
      if (row.queueStatus == 'failedPermanent') {
        failedPermanent++;
      } else {
        pending++;
      }
    }
    return SyncQueueSummary(
      pendingCount: pending,
      failedPermanentCount: failedPermanent,
    );
  }

  Future<List<PendingSyncMutationRecord>> getAllMutations() async {
    final rows =
        await (_database.select(_database.pendingSyncMutations)..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.anilistMangaId),
            ]))
            .get();
    return rows.map(_mapRow).toList(growable: false);
  }

  Future<void> resetFailedPermanentToPending() async {
    final now = _database.nowUtcMillis();
    await (_database.update(
      _database.pendingSyncMutations,
    )..where((t) => t.queueStatus.equals('failedPermanent'))).write(
      PendingSyncMutationsCompanion(
        queueStatus: const Value('pending'),
        retryCount: const Value(0),
        nextRetryAt: const Value(0),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> clearAll() async {
    await _database.delete(_database.pendingSyncMutations).go();
  }

  /// Drains eligible pending mutations sequentially via [executor].
  /// On `401`, atomically purges all AniList session data & queue.
  Future<SyncDrainResult> drainQueue(
    SyncMutationExecutor executor, {
    bool ignoreBackoff = false,
  }) async {
    final nowMs = _database.nowUtcMillis();
    final rows =
        await (_database.select(_database.pendingSyncMutations)
              ..where((t) => t.queueStatus.isNotValue('failedPermanent'))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();

    var succeeded = 0;
    var deferred = 0;
    var failedPermanent = 0;

    for (final row in rows) {
      if (!ignoreBackoff && row.nextRetryAt > nowMs) {
        deferred++;
        continue;
      }

      final record = _mapRow(row);
      await (_database.update(_database.pendingSyncMutations)..where(
            (t) =>
                t.anilistMangaId.equals(row.anilistMangaId) &
                t.mutationType.equals(row.mutationType),
          ))
          .write(
            PendingSyncMutationsCompanion(
              queueStatus: const Value('inFlight'),
              updatedAt: Value(_database.nowUtcMillis()),
            ),
          );

      final outcome = await executor(record);
      if (outcome.isUnauthorized) {
        await _libraryRepository.clearAnilistSessionData();
        return SyncDrainResult(
          succeeded: succeeded,
          deferred: deferred,
          failedPermanent: failedPermanent,
          sessionRevoked: true,
        );
      }

      if (outcome.isSuccess) {
        await (_database.delete(_database.pendingSyncMutations)..where(
              (t) =>
                  t.anilistMangaId.equals(row.anilistMangaId) &
                  t.mutationType.equals(row.mutationType),
            ))
            .go();
        succeeded++;
        continue;
      }

      final nextRetryCount = row.retryCount + 1;
      final isPermanent = nextRetryCount >= maxRetries;
      final attemptTimeMs = _database.nowUtcMillis();
      final backoffSeconds = computeBackoffSeconds(
        nextRetryCount,
        retryAfterSeconds: outcome.retryAfterSeconds,
      );
      final nextRetryAtMs = isPermanent
          ? attemptTimeMs
          : attemptTimeMs + (backoffSeconds * 1000);

      await (_database.update(_database.pendingSyncMutations)..where(
            (t) =>
                t.anilistMangaId.equals(row.anilistMangaId) &
                t.mutationType.equals(row.mutationType),
          ))
          .write(
            PendingSyncMutationsCompanion(
              queueStatus: Value(isPermanent ? 'failedPermanent' : 'pending'),
              retryCount: Value(nextRetryCount),
              nextRetryAt: Value(nextRetryAtMs),
              lastError: Value(outcome.errorMessage),
              updatedAt: Value(attemptTimeMs),
            ),
          );

      if (isPermanent) {
        failedPermanent++;
      } else {
        deferred++;
      }
    }

    return SyncDrainResult(
      succeeded: succeeded,
      deferred: deferred,
      failedPermanent: failedPermanent,
      sessionRevoked: false,
    );
  }

  Future<void> _ensureMangaRow(
    int mediaId, {
    AnilistManga? manga,
    required int updatedAt,
  }) async {
    if (manga != null) {
      await _database
          .into(_database.mangas)
          .insertOnConflictUpdate(
            mangaToCompanion(manga, updatedAt: updatedAt),
          );
    } else {
      await ensureMangaPlaceholder(_database, mediaId, updatedAt: updatedAt);
    }
  }

  PendingSyncMutationRecord _mapRow(PendingSyncMutationRow row) {
    return PendingSyncMutationRecord(
      mediaId: row.anilistMangaId,
      type: SyncMutationType.fromDb(row.mutationType),
      payload: _decodePayload(row.payloadJson),
      queueStatus: row.queueStatus,
      retryCount: row.retryCount,
      nextRetryAt: DateTime.fromMillisecondsSinceEpoch(
        row.nextRetryAt,
        isUtc: true,
      ),
      lastError: row.lastError,
    );
  }

  Map<String, Object?> _decodePayload(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<Object?, Object?>) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {
      // Ignore malformed payload.
    }
    return const <String, Object?>{};
  }
}

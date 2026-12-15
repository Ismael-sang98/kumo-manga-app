class EvictionCandidate {
  const EvictionCandidate({
    required this.mangaId,
    required this.chapterId,
    required this.sizeBytes,
    required this.isProtected,
    required this.isRead,
    required this.lastAccessedAt,
    this.readAt,
    this.chapterSortOrder = 0,
  });

  final int mangaId;
  final String chapterId;
  final int sizeBytes;
  final bool isProtected;
  final bool isRead;
  final DateTime lastAccessedAt;
  final DateTime? readAt;
  final double chapterSortOrder;
}

class EvictionPlan {
  const EvictionPlan({
    required this.toEvict,
    required this.bytesBefore,
    required this.bytesAfter,
    required this.quotaStillExceeded,
    this.errorCode,
  });

  final List<EvictionCandidate> toEvict;
  final int bytesBefore;
  final int bytesAfter;
  final bool quotaStillExceeded;
  final String? errorCode;
}

/// Pure domain service implementing PRD Formula 5:
/// protected LRU storage eviction + auto-cleanup (`afterRead` / `delayed 24h`)
/// honoring `isProtected` and `keepLastChapters`.
class StorageEvictionService {
  const StorageEvictionService();

  static const String quotaExceededErrorCode = 'ERR_STORAGE_QUOTA_EXCEEDED';
  static const Duration delayedCleanupWindow = Duration(hours: 24);
  static const int bytesPerGb = 1024 * 1024 * 1024;

  /// Plans LRU eviction of **read & unprotected** chapters (`!isProtected && isRead`)
  /// sorted by `lastAccessedAt ASC` until `remainingBytes <= limitBytes`.
  /// Never evicts protected or unread chapters; flags `ERR_STORAGE_QUOTA_EXCEEDED`
  /// if quota cannot be met without violating protection invariants.
  EvictionPlan planQuotaEviction({
    required List<EvictionCandidate> candidates,
    required int limitBytes,
  }) {
    final totalBytes = candidates.fold<int>(0, (sum, c) => sum + c.sizeBytes);
    if (limitBytes <= 0 || totalBytes <= limitBytes) {
      return EvictionPlan(
        toEvict: const <EvictionCandidate>[],
        bytesBefore: totalBytes,
        bytesAfter: totalBytes,
        quotaStillExceeded: false,
      );
    }

    final eligible =
        candidates.where((c) => !c.isProtected && c.isRead).toList()
          ..sort((a, b) {
            final cmp = a.lastAccessedAt.compareTo(b.lastAccessedAt);
            if (cmp != 0) return cmp;
            final mangaCmp = a.mangaId.compareTo(b.mangaId);
            if (mangaCmp != 0) return mangaCmp;
            return a.chapterId.compareTo(b.chapterId);
          });

    final toEvict = <EvictionCandidate>[];
    var remaining = totalBytes;
    for (final candidate in eligible) {
      if (remaining <= limitBytes) break;
      toEvict.add(candidate);
      remaining -= candidate.sizeBytes;
    }

    final stillExceeded = remaining > limitBytes;
    return EvictionPlan(
      toEvict: List<EvictionCandidate>.unmodifiable(toEvict),
      bytesBefore: totalBytes,
      bytesAfter: remaining < 0 ? 0 : remaining,
      quotaStillExceeded: stillExceeded,
      errorCode: stillExceeded ? quotaExceededErrorCode : null,
    );
  }

  /// Plans automatic cleanup for read chapters according to [autoCleanupMode]:
  /// - `0`: disabled
  /// - `1`: `afterRead` (immediately after chapter read)
  /// - `2`: `delayed` (`>= 24 h` after [EvictionCandidate.readAt])
  /// Always respects `isProtected == true` and keeps the newest
  /// [keepLastChapters] per manga untouched.
  List<EvictionCandidate> planAutoCleanup({
    required List<EvictionCandidate> candidates,
    required int autoCleanupMode,
    required int keepLastChapters,
    required DateTime now,
  }) {
    if (autoCleanupMode != 1 && autoCleanupMode != 2) {
      return const <EvictionCandidate>[];
    }

    final keptKeys = <String>{};
    if (keepLastChapters > 0) {
      final byManga = <int, List<EvictionCandidate>>{};
      for (final c in candidates) {
        byManga.putIfAbsent(c.mangaId, () => <EvictionCandidate>[]).add(c);
      }
      for (final entry in byManga.entries) {
        final list = entry.value
          ..sort((a, b) => b.chapterSortOrder.compareTo(a.chapterSortOrder));
        for (final keep in list.take(keepLastChapters)) {
          keptKeys.add('${keep.mangaId}::${keep.chapterId}');
        }
      }
    }

    final toClean = <EvictionCandidate>[];
    for (final c in candidates) {
      if (c.isProtected || !c.isRead) continue;
      if (keptKeys.contains('${c.mangaId}::${c.chapterId}')) continue;
      if (autoCleanupMode == 2) {
        final readAt = c.readAt;
        if (readAt == null || now.difference(readAt) < delayedCleanupWindow) {
          continue;
        }
      }
      toClean.add(c);
    }
    return List<EvictionCandidate>.unmodifiable(toClean);
  }
}

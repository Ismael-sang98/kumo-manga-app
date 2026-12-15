import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/services/storage_eviction_service.dart';

void main() {
  const service = StorageEvictionService();
  const mb = 1024 * 1024;
  const gb = 1024 * mb;

  group('StorageEvictionService — Formule 5 (LRU protégée)', () {
    test(
      'exemple numérique 1 Go : évince les chapitres lus les plus anciens et protège isProtected & non lus',
      () {
        final candidates = <EvictionCandidate>[
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-protected',
            sizeBytes: 400 * mb,
            isProtected: true,
            isRead: true,
            lastAccessedAt: DateTime.utc(2026, 1, 1),
          ),
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-unread',
            sizeBytes: 350 * mb,
            isProtected: false,
            isRead: false,
            lastAccessedAt: DateTime.utc(2026, 1, 2),
          ),
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-read-old',
            sizeBytes: 300 * mb,
            isProtected: false,
            isRead: true,
            lastAccessedAt: DateTime.utc(2026, 2, 1),
          ),
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-read-recent',
            sizeBytes: 250 * mb,
            isProtected: false,
            isRead: true,
            lastAccessedAt: DateTime.utc(2026, 4, 1),
          ),
        ];

        final plan = service.planQuotaEviction(
          candidates: candidates,
          limitBytes: gb,
        );

        expect(plan.bytesBefore, 1300 * mb);
        expect(plan.toEvict.map((c) => c.chapterId), ['ch-read-old']);
        expect(plan.bytesAfter, 1000 * mb);
        expect(plan.quotaStillExceeded, isFalse);
        expect(plan.errorCode, isNull);
      },
    );

    test(
      'émet ERR_STORAGE_QUOTA_EXCEEDED si le quota reste dépassé malgré éviction de tous les éligibles',
      () {
        final candidates = <EvictionCandidate>[
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-protected-1',
            sizeBytes: 700 * mb,
            isProtected: true,
            isRead: true,
            lastAccessedAt: DateTime.utc(2026, 1, 1),
          ),
          EvictionCandidate(
            mangaId: 1,
            chapterId: 'ch-unread-1',
            sizeBytes: 600 * mb,
            isProtected: false,
            isRead: false,
            lastAccessedAt: DateTime.utc(2026, 1, 2),
          ),
        ];

        final plan = service.planQuotaEviction(
          candidates: candidates,
          limitBytes: gb,
        );

        expect(plan.toEvict, isEmpty);
        expect(plan.quotaStillExceeded, isTrue);
        expect(plan.errorCode, StorageEvictionService.quotaExceededErrorCode);
      },
    );

    test('nettoyage différé 24h et keepLastChapters respectent isProtected', () {
      final now = DateTime.utc(2026, 5, 10, 12, 0);
      final candidates = <EvictionCandidate>[
        EvictionCandidate(
          mangaId: 1,
          chapterId: '1',
          sizeBytes: 10 * mb,
          isProtected: false,
          isRead: true,
          lastAccessedAt: now.subtract(const Duration(hours: 30)),
          readAt: now.subtract(const Duration(hours: 30)),
          chapterSortOrder: 1,
        ),
        EvictionCandidate(
          mangaId: 1,
          chapterId: '2',
          sizeBytes: 10 * mb,
          isProtected: false,
          isRead: true,
          lastAccessedAt: now.subtract(const Duration(hours: 10)),
          readAt: now.subtract(const Duration(hours: 10)),
          chapterSortOrder: 2,
        ),
        EvictionCandidate(
          mangaId: 1,
          chapterId: '3',
          sizeBytes: 10 * mb,
          isProtected: false,
          isRead: true,
          lastAccessedAt: now.subtract(const Duration(hours: 48)),
          readAt: now.subtract(const Duration(hours: 48)),
          chapterSortOrder: 3,
        ),
        EvictionCandidate(
          mangaId: 1,
          chapterId: '0',
          sizeBytes: 10 * mb,
          isProtected: true,
          isRead: true,
          lastAccessedAt: now.subtract(const Duration(hours: 72)),
          readAt: now.subtract(const Duration(hours: 72)),
          chapterSortOrder: 0,
        ),
      ];

      // Delayed 24h + keepLastChapters = 1 (protects ch 3; ch 2 < 24h; ch 0 protected -> only ch 1 evicted).
      final toClean = service.planAutoCleanup(
        candidates: candidates,
        autoCleanupMode: 2,
        keepLastChapters: 1,
        now: now,
      );

      expect(toClean.map((c) => c.chapterId), ['1']);
    });
  });
}

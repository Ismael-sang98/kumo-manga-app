import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/domain/services/library_sorter.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/library_entry.dart';

import '../fixtures/test_database.dart';

AnilistManga _manga(int id, String title, {int? score}) {
  return AnilistManga(
    id: id,
    titleRomaji: title,
    coverUrl: '',
    bannerUrl: '',
    description: '',
    genres: const <String>[],
    format: 'MANGA',
    status: 'RELEASING',
    averageScore: score,
  );
}

void main() {
  group('LibrarySorter — 8 tris réels', () {
    final entries = <LibraryEntry>[
      LibraryEntry(
        manga: _manga(1, 'Berserk', score: 94),
        isLocalFavorite: true,
        isAnilistFollowed: true,
        hasDownloads: true,
        anilistProgress: 120,
        localProgressLabel: '125',
        lastReadAt: DateTime.utc(2026, 5, 10, 12),
        lastUpdatedAt: DateTime.utc(2026, 5, 11, 12),
        addedAt: DateTime.utc(2026, 1, 1),
        downloadedBytes: 5000,
      ),
      LibraryEntry(
        manga: _manga(2, 'Akira', score: 87),
        isLocalFavorite: true,
        isAnilistFollowed: false,
        hasDownloads: true,
        localProgressLabel: '12',
        lastReadAt: DateTime.utc(2026, 5, 20, 12),
        lastUpdatedAt: DateTime.utc(2026, 5, 20, 12),
        addedAt: DateTime.utc(2026, 4, 15),
        downloadedBytes: 250000,
      ),
      LibraryEntry(
        manga: _manga(3, 'Chainsaw Man', score: 89),
        isLocalFavorite: true,
        isAnilistFollowed: true,
        hasDownloads: false,
        anilistProgress: 180,
        lastReadAt: null,
        lastUpdatedAt: DateTime.utc(2026, 5, 15, 12),
        addedAt: DateTime.utc(2026, 3, 1),
        downloadedBytes: 0,
      ),
    ];

    test(
      'lastRead trie par date de dernière lecture décroissante (nulls en dernier)',
      () {
        final result = LibrarySorter.sort(entries, LibrarySortBy.lastRead);
        expect(result.map((e) => e.manga.id), [2, 1, 3]);
      },
    );

    test('lastUpdated trie par dernière mise à jour décroissante', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.lastUpdated);
      expect(result.map((e) => e.manga.id), [2, 3, 1]);
    });

    test('alphabeticalAsc trie de A à Z', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.alphabeticalAsc);
      expect(result.map((e) => e.manga.titleRomaji), [
        'Akira',
        'Berserk',
        'Chainsaw Man',
      ]);
    });

    test('alphabeticalDesc trie de Z à A', () {
      final result = LibrarySorter.sort(
        entries,
        LibrarySortBy.alphabeticalDesc,
      );
      expect(result.map((e) => e.manga.titleRomaji), [
        'Chainsaw Man',
        'Berserk',
        'Akira',
      ]);
    });

    test('progress trie par progression max(local, remote) décroissante', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.progress);
      expect(result.map((e) => e.manga.id), [3, 1, 2]);
    });

    test('score trie par note moyenne décroissante', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.score);
      expect(result.map((e) => e.manga.id), [1, 3, 2]);
    });

    test('dateAdded trie par date d\'ajout décroissante', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.dateAdded);
      expect(result.map((e) => e.manga.id), [2, 3, 1]);
    });

    test('downloadSize trie par taille téléchargée décroissante', () {
      final result = LibrarySorter.sort(entries, LibrarySortBy.downloadSize);
      expect(result.map((e) => e.manga.id), [2, 1, 3]);
    });
  });

  group('LibraryRepository.getSortMetrics (Drift)', () {
    test(
      'agrège addedAt, lastReadAt et downloadedBytes depuis SQLite',
      () async {
        final db = createInMemoryDatabase();
        final repo = LibraryRepository(db);

        final m1 = _manga(10, 'Monster', score: 91);
        final addedAt = DateTime.utc(2026, 2, 10);
        final openedAt = DateTime.utc(2026, 5, 1, 8, 30);

        await repo.addFavorite(m1, addedAt: addedAt);
        await repo.recordRecentlyRead(m1, openedAt: openedAt);

        final metrics = await repo.getSortMetrics();
        final m1Metrics = metrics[10];
        expect(m1Metrics, isNotNull);
        expect(m1Metrics!.addedAt, addedAt);
        expect(m1Metrics.lastReadAt, openedAt);
        expect(m1Metrics.downloadedBytes, 0);
      },
    );
  });
}

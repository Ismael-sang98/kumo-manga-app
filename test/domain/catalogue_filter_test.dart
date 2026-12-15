import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/domain/services/reading_resume_service.dart';
import 'package:manga_app/domain/services/surprise_me_picker.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/library_entry.dart';
import 'package:manga_app/models/library_filter_options.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/catalogue_provider.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/test_factories.dart';

PagedMangaResult _page(Iterable<int> ids, {bool hasNext = true}) => (
  items: [for (final id in ids) buildTestManga(id: id)],
  hasNextPage: hasNext,
);

LibraryEntry _entry(AnilistManga manga, {int unread = 0}) => LibraryEntry(
  manga: manga,
  isLocalFavorite: true,
  isAnilistFollowed: false,
  hasDownloads: false,
  unreadChapterCount: unread,
);

void main() {
  group('CatalogueFilterOptions → variables GraphQL', () {
    test('défaut : tri tendances, aucun filtre', () {
      final v = const CatalogueFilterOptions().toGraphQlVariables(
        page: 1,
        perPage: 20,
      );
      expect(v['sort'], <String>['TRENDING_DESC']);
      expect(v.keys, unorderedEquals(<String>['page', 'perPage', 'sort']));
    });

    test('recherche texte : pertinence d’abord puis tri choisi', () {
      final v = const CatalogueFilterOptions(
        searchQuery: '  Solo Leveling ',
        sort: CatalogueSort.score,
      ).toGraphQlVariables(page: 2, perPage: 20);
      expect(v['search'], 'Solo Leveling');
      expect(v['sort'], <String>['SEARCH_MATCH', 'SCORE_DESC']);
      expect(v['page'], 2);
    });

    test('multi-critères complets', () {
      final v = const CatalogueFilterOptions(
        status: CatalogueStatus.releasing,
        origin: CatalogueOrigin.mangaJp,
        genres: {'Romance', 'Action'},
        minScore: 70,
        startYear: 2020,
      ).toGraphQlVariables(page: 1, perPage: 20);
      expect(v['status'], 'RELEASING');
      expect(v['country'], 'JP');
      expect(v['format'], 'MANGA');
      expect(v['genres'], <String>['Action', 'Romance']);
      expect(v['scoreGreater'], 69, reason: 'averageScore_greater strict');
      expect(v['startDateGreater'], 20200000);
      expect(v['startDateLesser'], 20210000);
    });

    test('origines : Manhwa = KR sans format, One-shot = format seul', () {
      final manhwa = const CatalogueFilterOptions(
        origin: CatalogueOrigin.manhwaKr,
      ).toGraphQlVariables(page: 1, perPage: 20);
      expect(manhwa['country'], 'KR');
      expect(manhwa.containsKey('format'), isFalse);
      final oneShot = const CatalogueFilterOptions(
        origin: CatalogueOrigin.oneShot,
      ).toGraphQlVariables(page: 1, perPage: 20);
      expect(oneShot['format'], 'ONE_SHOT');
      expect(oneShot.containsKey('country'), isFalse);
    });

    test('compteur, remise à zéro et égalité indépendante de l’ordre', () {
      const filters = CatalogueFilterOptions(
        searchQuery: 'one',
        status: CatalogueStatus.hiatus,
        genres: {'Drama', 'Comedy'},
        minScore: 60,
      );
      expect(filters.activeFilterCount, 4);
      expect(
        filters.cleared(),
        const CatalogueFilterOptions(searchQuery: 'one'),
      );
      expect(filters, filters.copyWith(genres: {'Comedy', 'Drama'}));
      expect(filters.copyWith(clearStatus: true).status, isNull);
    });

    test('dictionnaire genres FR', () {
      expect(genreLabelFr('Slice of Life'), 'Tranche de vie');
      expect(genreLabelFr('Sci-Fi'), 'Science-fiction');
      expect(genreLabelFr('Inconnu'), 'Inconnu');
    });
  });

  group('AnilistProvider.searchManga multi-critères', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    Future<(AnilistProvider, List<Map<String, Object?>>)> provider() async {
      final bodies = <Map<String, Object?>>[];
      final anilist = AnilistProvider(
        tokenStorage: MemoryTokenStorage(),
        client: MockClient((request) async {
          bodies.add(jsonDecode(request.body) as Map<String, Object?>);
          return http.Response(
            jsonEncode({
              'data': {
                'Page': {
                  'pageInfo': {'hasNextPage': false},
                  'media': <Object>[],
                },
              },
            }),
            200,
          );
        }),
      );
      await anilist.initialized;
      return (anilist, bodies);
    }

    test('transmet genre_in, format, score et années', () async {
      final (anilist, bodies) = await provider();
      await anilist.searchManga(
        filters: const CatalogueFilterOptions(
          origin: CatalogueOrigin.mangaJp,
          genres: {'Action'},
          minScore: 80,
        ),
      );
      final query = bodies.single['query']! as String;
      expect(query, contains('genre_in: \$genres'));
      expect(query, contains('averageScore_greater: \$scoreGreater'));
      expect(query, contains('isAdult: false'));
      final variables = bodies.single['variables']! as Map<String, Object?>;
      expect(variables['genres'], <Object?>['Action']);
      expect(variables['format'], 'MANGA');
      expect(variables['scoreGreater'], 79);
      anilist.dispose();
    });

    test('compatibilité search/genre historiques (tri popularité)', () async {
      final (anilist, bodies) = await provider();
      await anilist.searchManga(search: 'Berserk', genre: 'Drama');
      final variables = bodies.single['variables']! as Map<String, Object?>;
      expect(variables['search'], 'Berserk');
      expect(variables['genres'], <Object?>['Drama']);
      expect(variables['sort'], <Object?>['SEARCH_MATCH', 'POPULARITY_DESC']);
      anilist.dispose();
    });
  });

  group('Surprends-moi', () {
    final pool = [for (var i = 1; i <= 5; i++) buildTestManga(id: i)];

    test('évite les mangas déjà connus', () {
      for (var seed = 0; seed < 20; seed++) {
        final picked = pickSurprise(
          pool,
          Random(seed),
          excludedIds: {1, 2, 3, 4},
        );
        expect(picked?.id, 5);
      }
    });

    test('repli sur tout le lot si tout est exclu, null si vide', () {
      expect(
        pickSurprise(pool, Random(1), excludedIds: {1, 2, 3, 4, 5}),
        isNotNull,
      );
      expect(pickSurprise(const <AnilistManga>[], Random(1)), isNull);
    });

    test('page tirée dans 1..surpriseMaxPage', () {
      final random = Random(7);
      for (var i = 0; i < 50; i++) {
        expect(pickSurprisePage(random), inInclusiveRange(1, surpriseMaxPage));
      }
    });
  });

  group('CatalogueProvider', () {
    test('pagination infinie avec dédoublonnage', () async {
      final provider = CatalogueProvider(
        fetcher: (filters, page) async =>
            page == 1 ? _page([1, 2, 3]) : _page([3, 4], hasNext: false),
      );
      await provider.refresh();
      await provider.loadMore();
      expect(provider.items.map((m) => m.id), [1, 2, 3, 4]);
      expect(provider.hasMore, isFalse);
      await provider.loadMore();
      expect(provider.items, hasLength(4));
    });

    testWidgets('recherche debounced 600 ms : une seule requête', (
      tester,
    ) async {
      final queries = <String>[];
      final provider = CatalogueProvider(
        fetcher: (filters, page) async {
          queries.add(filters.searchQuery);
          return _page([1]);
        },
      );
      provider
        ..setQuery('s')
        ..setQuery('so')
        ..setQuery('solo');
      await tester.pump(const Duration(milliseconds: 599));
      expect(queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(queries, ['solo']);
      provider.dispose();
    });

    test('réponse périmée ignorée (filtres changés entre-temps)', () async {
      final slow = <int, Future<PagedMangaResult>>{};
      final provider = CatalogueProvider(
        fetcher: (filters, page) =>
            slow[filters.genres.length] ?? Future.value(_page([99])),
      );
      slow[1] = Future<PagedMangaResult>.delayed(
        const Duration(milliseconds: 50),
        () => _page([1]),
      );
      final first = provider.applyFilters(
        const CatalogueFilterOptions(genres: {'Action'}),
      );
      await provider.applyFilters(const CatalogueFilterOptions(minScore: 50));
      await first;
      expect(provider.items.single.id, 99);
    });

    test('mêmes filtres déjà chargés : aucune requête', () async {
      var calls = 0;
      final provider = CatalogueProvider(
        fetcher: (filters, page) async {
          calls++;
          return _page([1]);
        },
      );
      await provider.refresh();
      await provider.applyFilters(const CatalogueFilterOptions());
      expect(calls, 1);
    });

    test('erreur réseau : message utilisateur, grille vide', () async {
      final provider = CatalogueProvider(
        fetcher: (filters, page) =>
            Future<PagedMangaResult>.error(Exception('boom')),
      );
      await provider.refresh();
      expect(provider.items, isEmpty);
      expect(provider.errorMessage, isNotNull);
    });

    test('surprise : populaires des filtres, sans la bibliothèque', () async {
      CatalogueFilterOptions? used;
      final provider = CatalogueProvider(
        random: Random(3),
        excludedIds: () => {1, 2},
        fetcher: (filters, page) async {
          used = filters;
          return _page([1, 2, 3], hasNext: false);
        },
      );
      await provider.applyFilters(
        const CatalogueFilterOptions(
          searchQuery: 'x',
          origin: CatalogueOrigin.manhwaKr,
        ),
      );
      final picked = await provider.surprise();
      expect(picked?.id, 3);
      expect(used?.sort, CatalogueSort.popularity);
      expect(used?.searchQuery, '');
      expect(used?.origin, CatalogueOrigin.manhwaKr);
    });
  });

  group('LibraryFilterOptions.matches', () {
    final solo = AnilistManga(
      id: 1,
      titleRomaji: 'Na Honjaman Level Up',
      titleEnglish: 'Solo Leveling',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: const ['Action', 'Fantasy'],
      status: 'FINISHED',
      countryOfOrigin: 'KR',
    );
    final onePiece = AnilistManga(
      id: 2,
      titleRomaji: 'One Piece',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: const ['Action', 'Adventure'],
      status: 'RELEASING',
      countryOfOrigin: 'JP',
    );

    test('statut, format, genres (tous requis) et recherche', () {
      expect(
        const LibraryFilterOptions(
          releaseStatus: LibraryReleaseStatus.releasing,
        ).matches(_entry(solo)),
        isFalse,
      );
      expect(
        const LibraryFilterOptions(
          formats: {LibraryFormat.manhwa},
        ).matches(_entry(solo)),
        isTrue,
      );
      expect(
        const LibraryFilterOptions(
          formats: {LibraryFormat.manhwa},
        ).matches(_entry(onePiece)),
        isFalse,
      );
      expect(
        const LibraryFilterOptions(
          genres: {'Action', 'Adventure'},
        ).matches(_entry(solo)),
        isFalse,
      );
      expect(
        const LibraryFilterOptions(
          genres: {'Action', 'Adventure'},
        ).matches(_entry(onePiece)),
        isTrue,
      );
      expect(
        const LibraryFilterOptions(searchQuery: 'solo').matches(_entry(solo)),
        isTrue,
      );
    });

    test('chapitres à rattraper', () {
      const filter = LibraryFilterOptions(onlyUnread: true);
      expect(filter.matches(_entry(onePiece, unread: 3)), isTrue);
      expect(filter.matches(_entry(onePiece)), isFalse);
      expect(filter.activeFilterCount, 1);
    });

    test('catchUpChapterCount : max(local, AniList) vs dernier connu', () {
      expect(
        catchUpChapterCount(
          lastReadChapterId: '40',
          anilistProgress: 42,
          latestKnownNumber: 45,
        ),
        3,
      );
      expect(
        catchUpChapterCount(lastReadChapterId: '100', totalChapters: 100),
        0,
      );
      expect(
        catchUpChapterCount(lastReadChapterId: null, totalChapters: 100),
        0,
        reason: 'série non commencée',
      );
    });
  });
}

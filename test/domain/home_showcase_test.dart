import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/home_showcase_provider.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/test_factories.dart';

Map<String, Object> _vars(ShowcaseFeed feed, HomeScope scope) =>
    buildShowcaseVariables(
      feed: feed,
      scope: scope,
      page: 1,
      perPage: 20,
      now: DateTime.utc(2026, 12, 15),
    );

PagedMangaResult _page(List<AnilistManga> items) =>
    (items: items, hasNextPage: true);

void main() {
  group('buildShowcaseVariables — flux & portée', () {
    test('En cours populaires : RELEASING + POPULARITY_DESC', () {
      final v = _vars(ShowcaseFeed.releasingPopular, HomeScope.all);
      expect(v['status'], 'RELEASING');
      expect(v['sort'], <String>['POPULARITY_DESC']);
      expect(v.containsKey('country'), isFalse);
    });

    test('Nouvelles séries en cours : démarrées depuis N-1, TRENDING', () {
      final v = _vars(ShowcaseFeed.releasingNew, HomeScope.all);
      expect(v['status'], 'RELEASING');
      expect(v['sort'], <String>['TRENDING_DESC']);
      expect(v['startDateGreater'], 20250000);
    });

    test('Mieux notés : SCORE_DESC + plancher de popularité', () {
      final v = _vars(ShowcaseFeed.topRated, HomeScope.mangaJp);
      expect(v['sort'], <String>['SCORE_DESC']);
      expect(v['popularityGreater'], topRatedPopularityFloor);
      expect(v['country'], 'JP');
      expect(v.containsKey('status'), isFalse);
    });

    test('Portée Manhwa filtre KR, portée En cours force RELEASING', () {
      expect(_vars(ShowcaseFeed.trending, HomeScope.manhwaKr)['country'], 'KR');
      final releasing = _vars(ShowcaseFeed.trending, HomeScope.releasing);
      expect(releasing['status'], 'RELEASING');
      expect(releasing.containsKey('country'), isFalse);
      final all = _vars(ShowcaseFeed.trending, HomeScope.all);
      expect(all.containsKey('status'), isFalse);
      expect(all.containsKey('country'), isFalse);
    });
  });

  group('AnilistProvider.getShowcaseFeed', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('envoie les variables de portée et met la page en cache', () async {
      final bodies = <Map<String, Object?>>[];
      final provider = AnilistProvider(
        tokenStorage: MemoryTokenStorage(),
        client: MockClient((request) async {
          bodies.add(jsonDecode(request.body) as Map<String, Object?>);
          return http.Response(
            jsonEncode({
              'data': {
                'Page': {
                  'pageInfo': {'hasNextPage': false},
                  'media': [
                    {
                      'id': 7,
                      'title': {'romaji': 'Na Honjaman Level Up'},
                      'countryOfOrigin': 'KR',
                      'status': 'RELEASING',
                    },
                  ],
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await provider.initialized;

      final first = await provider.getShowcaseFeed(
        ShowcaseFeed.releasingPopular,
        scope: HomeScope.manhwaKr,
      );
      await provider.getShowcaseFeed(
        ShowcaseFeed.releasingPopular,
        scope: HomeScope.manhwaKr,
      );

      expect(first.items.single.countryOfOrigin, 'KR');
      expect(bodies, hasLength(1), reason: 'deuxième appel servi par cache');
      final query = bodies.single['query']! as String;
      expect(query, contains('countryOfOrigin: \$country'));
      expect(query, contains('isAdult: false'));
      final variables = bodies.single['variables']! as Map<String, Object?>;
      expect(variables['status'], 'RELEASING');
      expect(variables['country'], 'KR');
      expect(variables['sort'], <Object?>['POPULARITY_DESC']);
      provider.dispose();
    });
  });

  group('HomeShowcaseProvider', () {
    final trending = [
      for (var i = 1; i <= 12; i++)
        buildTestManga(id: i, bannerUrl: i.isEven ? 'https://b/$i.jpg' : ''),
    ];

    test('charge les 4 flux, Hero privilégie les bannières, Top 10', () async {
      final calls = <(ShowcaseFeed, HomeScope, int)>[];
      final provider = HomeShowcaseProvider(
        fetcher: (feed, scope, page) async {
          calls.add((feed, scope, page));
          return _page(trending);
        },
      );
      await provider.load();

      expect(calls.map((c) => c.$1).toSet(), ShowcaseFeed.values.toSet());
      expect(provider.topTen.map((m) => m.id), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      expect(provider.spotlight.map((m) => m.id), [2, 4, 6, 8, 10]);
      expect(provider.errorMessage, isNull);
    });

    test('changement de portée recharge avec la nouvelle portée', () async {
      final scopes = <HomeScope>{};
      final provider = HomeShowcaseProvider(
        fetcher: (feed, scope, page) async {
          scopes.add(scope);
          return _page(trending);
        },
      );
      await provider.load();
      await provider.selectScope(HomeScope.manhwaKr);

      expect(scopes, {HomeScope.all, HomeScope.manhwaKr});
      expect(provider.scope, HomeScope.manhwaKr);
      expect(provider.displayedScope, HomeScope.manhwaKr);
    });

    test('échec total sans contenu : message d’erreur', () async {
      final provider = HomeShowcaseProvider(
        fetcher: (feed, scope, page) =>
            Future<PagedMangaResult>.error(Exception('boom')),
      );
      await provider.load();
      expect(provider.hasContent, isFalse);
      expect(provider.errorMessage, isNotNull);
    });

    test('échec total sur changement de portée : portée restaurée', () async {
      var online = true;
      final provider = HomeShowcaseProvider(
        fetcher: (feed, scope, page) => online
            ? Future.value(_page(trending))
            : Future<PagedMangaResult>.error(Exception('offline')),
      );
      await provider.load();
      online = false;
      await provider.selectScope(HomeScope.mangaJp);

      expect(provider.scope, HomeScope.all);
      expect(provider.topTen, isNotEmpty);
    });

    test('échec partiel : les autres flux restent affichés', () async {
      final provider = HomeShowcaseProvider(
        fetcher: (feed, scope, page) => feed == ShowcaseFeed.topRated
            ? Future<PagedMangaResult>.error(Exception('429'))
            : Future.value(_page(trending)),
      );
      await provider.load();
      expect(provider.feed(ShowcaseFeed.topRated), isEmpty);
      expect(provider.feed(ShowcaseFeed.releasingPopular), isNotEmpty);
      expect(provider.errorMessage, isNull);
    });
  });
}

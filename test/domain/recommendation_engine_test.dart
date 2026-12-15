import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/taste_profile.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/providers/home_suggestions_provider.dart';

import '../fixtures/test_factories.dart';

AnilistManga _m(
  int id, {
  List<String> genres = const <String>['Action'],
  String? origin = 'JP',
  int score = 70,
}) => buildTestManga(
  id: id,
  genres: genres,
  countryOfOrigin: origin,
  averageScore: score,
);

class _FakeSource implements SuggestionSource {
  _FakeSource({this.candidates = const [], this.similar = const []});

  final List<AnilistManga> candidates;
  final List<AnilistManga> similar;
  bool failCandidates = false;
  List<String>? requestedGenres;
  int? requestedSimilarId;

  @override
  Future<List<AnilistManga>> candidatesFor(List<String> topGenres) async {
    requestedGenres = topGenres;
    if (failCandidates) throw StateError('offline');
    return candidates;
  }

  @override
  Future<List<AnilistManga>> similarTo(int mangaId) async {
    requestedSimilarId = mangaId;
    return similar;
  }
}

void main() {
  const engine = RecommendationEngineService();

  group('RecommendationEngineService.buildProfile', () {
    test('pondère favoris, AniList et lectures récentes puis normalise', () {
      final profile = engine.buildProfile(
        favorites: [
          _m(1, genres: const ['Romance']),
        ],
        anilistEntries: [
          (_m(2, genres: const ['Action']), AnilistMediaListStatus.current),
          (_m(3, genres: const ['Horror']), AnilistMediaListStatus.dropped),
        ],
        recentlyRead: [
          _m(4, genres: const ['Action'], origin: 'KR'),
        ],
      );

      // Action = 2.5 (current) + 2.0 (récent rang 0) > Romance = 3.0.
      expect(profile.topGenres(2), ['Action', 'Romance']);
      // Normalisation en somme 1 : 4.5 / 7.5 et 3.0 / 7.5.
      expect(profile.genreWeights['Action'], closeTo(0.6, 1e-9));
      expect(profile.genreWeights['Romance'], closeTo(0.4, 1e-9));
      expect(profile.genreWeights.containsKey('Horror'), isFalse);
      // Abandonné : aucun poids mais tout de même exclu.
      expect(profile.excludedMangaIds, {1, 2, 3, 4});
      expect(profile.seed?.id, 4);
      expect(profile.isColdStart, isFalse);
    });

    test('graine : lecture en cours AniList puis premier favori', () {
      final fromAnilist = engine.buildProfile(
        favorites: [_m(1)],
        anilistEntries: [(_m(2), AnilistMediaListStatus.current)],
      );
      expect(fromAnilist.seed?.id, 2);
      expect(engine.buildProfile(favorites: [_m(1)]).seed?.id, 1);
    });

    test('aucun signal : démarrage à froid sans graine', () {
      final profile = engine.buildProfile();
      expect(profile.isColdStart, isTrue);
      expect(profile.seed, isNull);
      expect(profile.topGenres(3), isEmpty);
    });
  });

  group('Exclusion et classement', () {
    final profile = engine.buildProfile(
      favorites: [
        _m(1, genres: const ['Romance']),
      ],
      anilistEntries: [(_m(2), AnilistMediaListStatus.planning)],
      alsoExclude: const {3},
    );

    test('exclut 100 % des mangas connus et les doublons', () {
      final candidates = [_m(1), _m(2), _m(3), _m(10), _m(10), _m(11)];
      final ranked = engine.rankForYou(profile, candidates);
      final fresh = engine.excludeKnown(profile, candidates);

      for (final list in [ranked, fresh]) {
        expect(list.map((m) => m.id).toSet().intersection({1, 2, 3}), isEmpty);
      }
      expect(fresh.map((m) => m.id), [10, 11]);
    });

    test('classe par affinité de genres puis par note', () {
      final ranked = engine.rankForYou(profile, [
        _m(20, genres: const ['Sports'], score: 99),
        _m(21, genres: const ['Romance'], score: 50),
        _m(22, genres: const ['Romance'], score: 90),
      ]);
      expect(ranked.map((m) => m.id), [22, 21, 20]);
    });

    test('démarrage à froid : ordre de popularité conservé et limite', () {
      final ranked = engine.rankForYou(TasteProfile.empty, [
        _m(30, score: 10),
        _m(31, score: 99),
        _m(32, score: 50),
      ], limit: 2);
      expect(ranked.map((m) => m.id), [30, 31]);
    });
  });

  group('HomeSuggestionsProvider', () {
    test('alimente les deux rails sans doublon ni manga connu', () async {
      final profile = engine.buildProfile(
        recentlyRead: [
          _m(1, genres: const ['Drama']),
        ],
      );
      final source = _FakeSource(
        candidates: [
          _m(1),
          _m(5, genres: const ['Drama']),
        ],
        similar: [_m(1), _m(5), _m(6)],
      );
      final provider = HomeSuggestionsProvider(source: source);

      await provider.load(profile);

      expect(source.requestedGenres, ['Drama']);
      expect(source.requestedSimilarId, 1);
      expect(provider.forYou.map((m) => m.id), [5]);
      expect(provider.becauseYouRead.map((m) => m.id), [6]);
      expect(provider.seed?.id, 1);
      provider.dispose();
    });

    test('un rail en échec est masqué sans casser l’autre', () async {
      final source = _FakeSource(similar: [_m(7)])..failCandidates = true;
      final provider = HomeSuggestionsProvider(source: source);

      await provider.load(engine.buildProfile(recentlyRead: [_m(1)]));

      expect(provider.forYou, isEmpty);
      expect(provider.becauseYouRead.map((m) => m.id), [7]);
      provider.dispose();
    });
  });
}

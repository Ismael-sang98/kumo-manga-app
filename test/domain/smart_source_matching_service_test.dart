import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/sources/anime_sama_connector.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/domain/services/smart_source_matching_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class _FakeConnector implements MangaSourceConnector {
  _FakeConnector({
    required this.sourceId,
    required this.displayName,
    this.searchHandler,
    this.chaptersHandler,
  });

  @override
  final String sourceId;

  @override
  final String displayName;

  @override
  Set<MangaLanguage> get supportedLanguages => const <MangaLanguage>{
    MangaLanguage.vf,
    MangaLanguage.va,
  };

  @override
  bool get supportsCustomBaseUrl => false;

  @override
  MangaSourceConfiguration get configuration =>
      MangaSourceConfiguration.defaults();

  final Future<List<SourceMangaCandidate>> Function(
    String query,
    MangaLanguage language,
  )?
  searchHandler;

  final Future<List<MangaChapter>> Function(SourceMangaCandidate candidate)?
  chaptersHandler;

  final List<String> recordedQueries = <String>[];

  @override
  Future<List<SourceMangaCandidate>> search({
    required String query,
    required MangaLanguage language,
  }) async {
    recordedQueries.add(query);
    if (searchHandler == null) return const <SourceMangaCandidate>[];
    return searchHandler!(query, language);
  }

  @override
  Future<List<MangaChapter>> findChapters(
    SourceMangaCandidate candidate,
  ) async {
    if (chaptersHandler == null) return const <MangaChapter>[];
    return chaptersHandler!(candidate);
  }

  @override
  Future<ChapterPageBundle> fetchChapterPages(
    MangaChapter chapter, {
    bool forceRefresh = false,
  }) async {
    return ChapterPageBundle(urls: chapter.pageUrls, headers: chapter.headers);
  }

  @override
  Future<MangaSourceTestResult> testConnection() async {
    return MangaSourceTestResult(
      status: MangaSourceTestStatus.success,
      normalizedUri: Uri.parse('https://example.org'),
      message: 'OK',
    );
  }

  @override
  void close() {}
}

AnilistManga _makeManga({
  int id = 1,
  required String romaji,
  String? english,
  List<String> synonyms = const <String>[],
}) {
  return AnilistManga(
    id: id,
    titleRomaji: romaji,
    titleEnglish: english,
    synonyms: synonyms,
    coverUrl: '',
    bannerUrl: '',
    description: '',
    genres: const <String>[],
    format: 'MANGA',
    status: 'RELEASING',
  );
}

SourceMangaCandidate _makeCandidate({
  required String id,
  String sourceId = 'anime_sama',
  required String title,
  List<String> altTitles = const <String>[],
  MangaLanguage language = MangaLanguage.vf,
  int droppedWords = 0,
}) {
  return SourceMangaCandidate(
    id: id,
    sourceId: sourceId,
    title: title,
    altTitles: altTitles,
    catalogueUrl: Uri.parse('https://anime-sama.test/catalogue/$id/'),
    readerUrl: Uri.parse(
      'https://anime-sama.test/catalogue/$id/scan/${language.name}/',
    ),
    language: language,
    droppedWords: droppedWords,
  );
}

MangaChapter _makeChapter({String id = '1', String sourceId = 'anime_sama'}) {
  return MangaChapter(
    id: id,
    title: 'Chapitre $id',
    sourceId: sourceId,
    sourceIndex: 0,
    headers: const <String, String>{},
    pageUrls: <Uri>[Uri.parse('https://cdn.example.org/p1.jpg')],
  );
}

void main() {
  const service = SmartSourceMatchingService();

  group('SmartSourceMatchingService — Formule 1 (docs/01_PRD.md)', () {
    test(
      'Solo Leveling vs Solo Bug Player (d=1) retourne score < 0.50 -> tier none',
      () {
        final manga = _makeManga(romaji: 'Solo Leveling');
        final candidate = _makeCandidate(
          id: 'solo-bug-player',
          title: 'Solo Bug Player',
          droppedWords: 1,
        );

        final scored = SmartSourceMatchingService.scoreCandidate(
          manga: manga,
          candidate: candidate,
        );
        final decision = SmartSourceMatchingService.evaluateScoredCandidates(
          <ScoredMangaCandidate>[scored],
          activeSourceId: 'anime_sama',
        );

        expect(scored.score, lessThan(0.50));
        expect(scored.score, closeTo(0.2037, 0.02));
        expect(decision.confidence, MatchConfidenceTier.none);
        expect(decision.isAutoResolved, isFalse);
      },
    );

    test(
      'Attack on Titan avec synonyme L\'Attaque des Titans vs L\'Attaque des Titans (VF) -> exact 1.0',
      () {
        final manga = _makeManga(
          romaji: 'Shingeki no Kyojin',
          english: 'Attack on Titan',
          synonyms: const <String>["L'Attaque des Titans"],
        );
        final candidate = _makeCandidate(
          id: 'snk',
          title: "L'Attaque des Titans (VF)",
        );

        final scored = SmartSourceMatchingService.scoreCandidate(
          manga: manga,
          candidate: candidate,
        );
        final decision = SmartSourceMatchingService.evaluateScoredCandidates(
          <ScoredMangaCandidate>[scored],
          activeSourceId: 'anime_sama',
        );

        expect(scored.score, closeTo(1.0, 0.0001));
        expect(scored.isExactNormalizedMatch, isTrue);
        expect(decision.confidence, MatchConfidenceTier.exact);
        expect(decision.selectedCandidate?.id, 'snk');
      },
    );

    test(
      'Garde-fou mot unique : Kingdom vs Kingdom of Ruin plafonné <= 0.79 (jamais auto-sélectionné)',
      () {
        final manga = _makeManga(romaji: 'Kingdom');
        final candidate = _makeCandidate(
          id: 'kingdom-of-ruin',
          title: 'Kingdom of Ruin',
        );

        final scored = SmartSourceMatchingService.scoreCandidate(
          manga: manga,
          candidate: candidate,
        );
        final decision = SmartSourceMatchingService.evaluateScoredCandidates(
          <ScoredMangaCandidate>[scored],
          activeSourceId: 'anime_sama',
        );

        expect(scored.score, lessThanOrEqualTo(0.79));
        expect(decision.confidence, isNot(MatchConfidenceTier.exact));
        expect(decision.confidence, isNot(MatchConfidenceTier.high));
        expect(decision.isAutoResolved, isFalse);
      },
    );

    test(
      'Marge < 0.08 entre top 2 candidats non exacts -> MatchConfidenceTier.ambiguous',
      () {
        final manga = _makeManga(romaji: 'Dragon Ball Super Hero');
        final c1 = _makeCandidate(id: 'c1', title: 'Dragon Ball Super');
        final c2 = _makeCandidate(id: 'c2', title: 'Dragon Ball Heroes');

        final scored = <ScoredMangaCandidate>[
          SmartSourceMatchingService.scoreCandidate(
            manga: manga,
            candidate: c1,
          ),
          SmartSourceMatchingService.scoreCandidate(
            manga: manga,
            candidate: c2,
          ),
        ];

        // Force two close high scores to verify the 0.08 margin invariant.
        final closeScored = <ScoredMangaCandidate>[
          ScoredMangaCandidate(
            candidate: c1,
            score: 0.86,
            matchedVariant: manga.titleRomaji,
          ),
          ScoredMangaCandidate(
            candidate: c2,
            score: 0.81,
            matchedVariant: manga.titleRomaji,
          ),
        ];
        final decision = SmartSourceMatchingService.evaluateScoredCandidates(
          closeScored,
          activeSourceId: 'anime_sama',
        );

        expect(scored.length, 2);
        expect(decision.confidence, MatchConfidenceTier.ambiguous);
        expect(decision.isAutoResolved, isFalse);
        expect(decision.candidates.length, 2);
      },
    );

    test(
      'Fallback borné : ne descend jamais sous 2 mots significatifs (Solo Leveling ne cherche jamais Solo)',
      () async {
        final manga = _makeManga(romaji: 'Solo Leveling');
        final connector = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, _) async => const <SourceMangaCandidate>[],
        );

        await service.resolve(
          manga: manga,
          connectors: <MangaSourceConnector>[connector],
          language: MangaLanguage.vf,
        );

        expect(connector.recordedQueries, contains('Solo Leveling'));
        expect(
          connector.recordedQueries.any(
            (q) => q.trim().toLowerCase() == 'solo',
          ),
          isFalse,
        );
      },
    );

    test(
      'Fallback multi-sources automatique : Anime-Sama vide -> bascule sur MangaDex',
      () async {
        final manga = _makeManga(romaji: 'Chainsaw Man');
        final animeSama = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, _) async => const <SourceMangaCandidate>[],
        );
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          searchHandler: (_, language) async => <SourceMangaCandidate>[
            _makeCandidate(
              id: 'md-csm',
              sourceId: 'mangadex',
              title: 'Chainsaw Man',
              language: language,
            ),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '1', sourceId: 'mangadex'),
          ],
        );

        final result = await service.resolve(
          manga: manga,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
        );

        expect(result.confidence, MatchConfidenceTier.exact);
        expect(result.activeSourceId, 'mangadex');
        expect(result.chapters.length, 1);
      },
    );

    test(
      'Vérification post-match : un candidat exact à 0 chapitres est rejeté',
      () async {
        final manga = _makeManga(romaji: 'Ghost Manga');
        final connector = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, language) async => <SourceMangaCandidate>[
            _makeCandidate(
              id: 'ghost-empty',
              title: 'Ghost Manga',
              language: language,
            ),
          ],
          chaptersHandler: (_) async => const <MangaChapter>[],
        );

        final result = await service.resolve(
          manga: manga,
          connectors: <MangaSourceConnector>[connector],
          language: MangaLanguage.vf,
        );

        expect(result.isAutoResolved, isFalse);
        expect(result.chapters, isEmpty);
      },
    );

    test(
      'Association manuelle confirmée prioritaire sur la recherche automatique',
      () async {
        final manga = _makeManga(id: 99, romaji: 'Original Title');
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          chaptersHandler: (candidate) async {
            if (candidate.id == 'uuid-confirmed') {
              return <MangaChapter>[
                _makeChapter(id: '42', sourceId: 'mangadex'),
              ];
            }
            return const <MangaChapter>[];
          },
        );

        final result = await service.resolve(
          manga: manga,
          connectors: <MangaSourceConnector>[mangadex],
          language: MangaLanguage.vf,
          savedAssociation: const ManualAssociation(
            sourceId: 'mangadex',
            title: 'Confirmed Override',
            fichePath: 'uuid-confirmed',
            readerPath: '/title/uuid-confirmed',
            language: 'vf',
            isUserConfirmed: true,
          ),
        );

        expect(result.confidence, MatchConfidenceTier.exact);
        expect(result.activeSourceId, 'mangadex');
        expect(result.chapters.single.id, '42');
        expect(mangadex.recordedQueries, isEmpty);
      },
    );

    test(
      'Régression Naruto -> Boruto : un sous-panneau panneauScan("Scans Boruto", ...) sur /catalogue/naruto/ n\'est jamais ouvert comme Naruto',
      () async {
        final client = MockClient((request) async {
          if (request.url.path.contains('fetch.php')) {
            return http.Response(
              '<a class="asn-search-result" href="/catalogue/naruto/"><h3>Naruto</h3></a>',
              200,
            );
          }
          if (request.url.path == '/catalogue/naruto/') {
            return http.Response(
              'panneauScan("Scans Boruto", "/catalogue/naruto/scan/vf/")',
              200,
            );
          }
          if (request.url.path == '/catalogue/naruto/scan/vf/') {
            return http.Response('<div id="titreOeuvre">Boruto</div>', 200);
          }
          if (request.url.path.contains('get_nb_chap_et_img.php')) {
            return http.Response('{"1": 20}', 200);
          }
          return http.Response('', 404);
        });

        final animeSama = AnimeSamaConnector(client: client);
        final naruto = _makeManga(
          id: 30011,
          romaji: 'NARUTO',
          english: 'Naruto',
        );

        final result = await service.resolve(
          manga: naruto,
          connectors: <MangaSourceConnector>[animeSama],
          language: MangaLanguage.vf,
        );

        expect(result.isAutoResolved, isFalse);
        expect(result.chapters, isEmpty);
        animeSama.close();
      },
    );

    test(
      'Régression Naruto -> Boruto : un #titreOeuvre="Boruto" sous un panneau générique "Scans" est rejeté et bascule vers MangaDex',
      () async {
        final client = MockClient((request) async {
          if (request.url.path.contains('fetch.php')) {
            return http.Response(
              '<a class="asn-search-result" href="/catalogue/naruto/"><h3>Naruto</h3></a>',
              200,
            );
          }
          if (request.url.path == '/catalogue/naruto/') {
            return http.Response(
              'panneauScan("Scans", "/catalogue/naruto/scan/vf/")',
              200,
            );
          }
          if (request.url.path == '/catalogue/naruto/scan/vf/') {
            return http.Response(
              '<div id="titreOeuvre">Boruto: Naruto Next Generations</div>',
              200,
            );
          }
          if (request.url.path.contains('get_nb_chap_et_img.php')) {
            return http.Response('{"1": 20}', 200);
          }
          return http.Response('', 404);
        });

        final animeSama = AnimeSamaConnector(client: client);
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          searchHandler: (_, language) async => <SourceMangaCandidate>[
            _makeCandidate(
              id: 'md-naruto',
              sourceId: 'mangadex',
              title: 'Naruto',
              language: language,
            ),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '1', sourceId: 'mangadex'),
          ],
        );
        final naruto = _makeManga(
          id: 30011,
          romaji: 'NARUTO',
          english: 'Naruto',
        );

        final result = await service.resolve(
          manga: naruto,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
        );

        expect(result.confidence, MatchConfidenceTier.exact);
        expect(result.activeSourceId, 'mangadex');
        expect(result.chapters.single.sourceId, 'mangadex');
        animeSama.close();
      },
    );
  });
}

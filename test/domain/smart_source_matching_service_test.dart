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

  group('SmartSourceMatchingService — Moteur 4 Verrous (Slice 7)', () {
    test(
      'Verrou 1 : Pont ID AniList (links.al) sur MangaDex injecte altTitles.fr vers Anime-Sama',
      () async {
        final apothecary = _makeManga(
          id: 86444,
          romaji: 'Kusuriya no Hitorigoto',
          english: 'The Apothecary Diaries',
        );
        final animeSama = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (query, language) async {
            if (query.toLowerCase().contains('carnets de l\'apothicaire')) {
              return <SourceMangaCandidate>[
                _makeCandidate(
                  id: 'carnets-apothicaire',
                  sourceId: 'anime_sama',
                  title: "Les Carnets de l'Apothicaire",
                  language: language,
                ),
              ];
            }
            return const <SourceMangaCandidate>[];
          },
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '75', sourceId: 'anime_sama'),
          ],
        );
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          searchHandler: (_, language) async => <SourceMangaCandidate>[
            SourceMangaCandidate(
              id: 'dex-apothecary',
              sourceId: 'mangadex',
              title: 'The Apothecary Diaries',
              frenchAltTitles: const <String>["Les Carnets de l'Apothicaire"],
              linkedAnilistId: 86444,
              catalogueUrl: Uri.parse(
                'https://mangadex.org/title/dex-apothecary',
              ),
              readerUrl: Uri.parse(
                'https://api.mangadex.org/manga/dex-apothecary/feed',
              ),
              language: language,
            ),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '60', sourceId: 'mangadex'),
          ],
        );

        final result = await service.resolve(
          manga: apothecary,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
        );

        expect(result.confidence, MatchConfidenceTier.exact);
        // Anime-Sama has VF ch. 75 > MangaDex VF ch. 60 -> picks Anime-Sama!
        expect(result.activeSourceId, 'anime_sama');
        expect(result.chapters.single.id, '75');
        expect(
          result.certifiedSourceIds,
          containsAll(<String>['anime_sama', 'mangadex']),
        );
      },
    );

    test(
      'Verrou 2 : Ne tronque plus les synonymes AniList à 3 (trouve un titre FR en 5e position)',
      () async {
        final slime = _makeManga(
          id: 86399,
          romaji: 'Tensei Shitara Slime Datta Ken',
          english: 'That Time I Got Reincarnated as a Slime',
          synonyms: const <String>[
            'TenSura',
            'Slime Isekai',
            'Regarding Reincarnated to Slime',
            'Moi, quand je me réincarne en Slime',
          ],
        );
        final animeSama = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (query, language) async {
            if (query.contains('réincarne en Slime')) {
              return <SourceMangaCandidate>[
                _makeCandidate(
                  id: 'tensura',
                  title: 'Moi, quand je me réincarne en Slime',
                  language: language,
                ),
              ];
            }
            return const <SourceMangaCandidate>[];
          },
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '120', sourceId: 'anime_sama'),
          ],
        );

        final result = await service.resolve(
          manga: slime,
          connectors: <MangaSourceConnector>[animeSama],
          language: MangaLanguage.vf,
        );

        expect(result.confidence, MatchConfidenceTier.exact);
        expect(result.selectedCandidate?.id, 'tensura');
      },
    );

    test(
      'Verrou 3a : Garde symétrique suite/spin-off bloque Solo Leveling <-> Solo Leveling: Ragnarok et Tokyo Ghoul <-> Tokyo Ghoul:re sans bloquer Re:Zero',
      () {
        final solo = _makeManga(romaji: 'Solo Leveling');
        final ragnarokCand = _makeCandidate(
          id: 'sl-ragnarok',
          title: 'Solo Leveling: Ragnarok',
        );
        final scoredRagnarok = SmartSourceMatchingService.scoreCandidate(
          manga: solo,
          candidate: ragnarokCand,
        );
        expect(scoredRagnarok.hasSpinOffConflict, isTrue);
        expect(scoredRagnarok.score, lessThanOrEqualTo(0.75));
        expect(
          SmartSourceMatchingService.evaluateScoredCandidates(
            <ScoredMangaCandidate>[scoredRagnarok],
          ).isAutoResolved,
          isFalse,
        );

        final tg = _makeManga(romaji: 'Tokyo Ghoul');
        final tgReCand = _makeCandidate(id: 'tg-re', title: 'Tokyo Ghoul:re');
        final scoredTgRe = SmartSourceMatchingService.scoreCandidate(
          manga: tg,
          candidate: tgReCand,
        );
        expect(scoredTgRe.hasSpinOffConflict, isTrue);
        expect(scoredTgRe.score, lessThanOrEqualTo(0.75));

        final reZero = _makeManga(
          romaji: 'Re:Zero kara Hajimeru Isekai Seikatsu',
        );
        final reZeroCand = _makeCandidate(
          id: 'rezero',
          title: 'Re:Zero kara Hajimeru Isekai Seikatsu',
        );
        final scoredReZero = SmartSourceMatchingService.scoreCandidate(
          manga: reZero,
          candidate: reZeroCand,
        );
        expect(scoredReZero.hasSpinOffConflict, isFalse);
        expect(scoredReZero.score, 1.0);
      },
    );

    test(
      'Verrou 3b : Seuil strict 0.92 et garde de cohérence du nombre de chapitres sur manga FINISHED',
      () async {
        // Score 0.88 (< 0.92) -> ambiguous, never auto-resolved.
        final c1 = _makeCandidate(id: 'fuzzy', title: 'Fuzzy Match');
        final decision = SmartSourceMatchingService.evaluateScoredCandidates(
          <ScoredMangaCandidate>[
            ScoredMangaCandidate(
              candidate: c1,
              score: 0.88,
              matchedVariant: 'Fuzzy Match',
            ),
          ],
          activeSourceId: 'anime_sama',
        );
        expect(decision.confidence, MatchConfidenceTier.ambiguous);
        expect(decision.isAutoResolved, isFalse);

        // Finished 200-chapter manga matched against an unverified 4-chapter source -> rejected from auto-open.
        const finishedLongManga = AnilistManga(
          id: 500,
          titleRomaji: 'Long Finished Epic',
          coverUrl: '',
          bannerUrl: '',
          description: '',
          genres: <String>[],
          status: 'FINISHED',
          chapters: 200,
        );
        final tinyConnector = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, language) async => <SourceMangaCandidate>[
            _makeCandidate(
              id: 'tiny-anthology',
              title: 'Long Finished Epic',
              language: language,
            ),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '1'),
            _makeChapter(id: '2'),
            _makeChapter(id: '3'),
          ],
        );

        final res = await service.resolve(
          manga: finishedLongManga,
          connectors: <MangaSourceConnector>[tinyConnector],
          language: MangaLanguage.vf,
        );
        expect(res.isAutoResolved, isFalse);
      },
    );

    test(
      'Verrou 3c : Arbitrage Meilleure VF Auto sélectionne MangaDex si son dernier chapitre VF est plus avancé qu\'Anime-Sama',
      () async {
        final ongoing = _makeManga(id: 777, romaji: 'Ongoing Hit');
        final animeSama = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, lang) async => <SourceMangaCandidate>[
            _makeCandidate(id: 'as-hit', title: 'Ongoing Hit', language: lang),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '85', sourceId: 'anime_sama'),
          ],
        );
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          searchHandler: (_, lang) async => <SourceMangaCandidate>[
            SourceMangaCandidate(
              id: 'md-hit',
              sourceId: 'mangadex',
              title: 'Ongoing Hit',
              linkedAnilistId: 777,
              catalogueUrl: Uri.parse('https://mangadex.org/title/md-hit'),
              readerUrl: Uri.parse(
                'https://api.mangadex.org/manga/md-hit/feed',
              ),
              language: lang,
            ),
          ],
          chaptersHandler: (_) async => <MangaChapter>[
            _makeChapter(id: '142', sourceId: 'mangadex'),
          ],
        );

        final autoResult = await service.resolve(
          manga: ongoing,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
        );
        expect(autoResult.activeSourceId, 'mangadex');
        expect(autoResult.chapters.single.id, '142');

        // Explicit user override (`preferFirstConnectorStrictly: true`) keeps Anime-Sama.
        final strictResult = await service.resolve(
          manga: ongoing,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
          preferFirstConnectorStrictly: true,
        );
        expect(strictResult.activeSourceId, 'anime_sama');
        expect(strictResult.chapters.single.id, '85');
      },
    );

    test(
      'Verrou 3d : Repli automatique sur la VA vérifiée (isLanguageFallback = true) quand aucun chapitre VF n\'existe',
      () async {
        final brandNewManga = _makeManga(id: 909, romaji: 'Brand New Ongoing');
        final animeSama = _FakeConnector(
          sourceId: 'anime_sama',
          displayName: 'Anime-Sama',
          searchHandler: (_, _) async => const <SourceMangaCandidate>[],
        );
        final mangadex = _FakeConnector(
          sourceId: 'mangadex',
          displayName: 'MangaDex',
          searchHandler: (_, lang) async => <SourceMangaCandidate>[
            SourceMangaCandidate(
              id: 'md-new',
              sourceId: 'mangadex',
              title: 'Brand New Ongoing',
              linkedAnilistId: 909,
              catalogueUrl: Uri.parse('https://mangadex.org/title/md-new'),
              readerUrl: Uri.parse(
                'https://api.mangadex.org/manga/md-new/feed',
              ),
              language: lang,
            ),
          ],
          chaptersHandler: (candidate) async {
            if (candidate.language == MangaLanguage.vf) {
              return const <MangaChapter>[];
            }
            return <MangaChapter>[_makeChapter(id: '18', sourceId: 'mangadex')];
          },
        );

        final result = await service.resolve(
          manga: brandNewManga,
          connectors: <MangaSourceConnector>[animeSama, mangadex],
          language: MangaLanguage.vf,
        );

        expect(result.isAutoResolved, isTrue);
        expect(result.activeSourceId, 'mangadex');
        expect(result.resolvedLanguage, MangaLanguage.va);
        expect(result.isLanguageFallback, isTrue);
        expect(result.chapters.single.id, '18');
      },
    );
  });
}

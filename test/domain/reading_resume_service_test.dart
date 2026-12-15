import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/domain/services/reading_resume_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

import '../fixtures/test_factories.dart';

SourceMatchResult _result(
  MatchConfidenceTier tier,
  List<MangaChapter> chapters,
) {
  final candidate = SourceMangaCandidate(
    id: 'solo-leveling',
    sourceId: 'anime_sama',
    title: 'Solo Leveling',
    catalogueUrl: Uri.parse('https://anime-sama.to/catalogue/solo-leveling/'),
    readerUrl: Uri.parse('https://anime-sama.to/catalogue/solo-leveling/scan/'),
    language: MangaLanguage.vf,
  );
  final certified =
      tier == MatchConfidenceTier.exact || tier == MatchConfidenceTier.high;
  return SourceMatchResult(
    confidence: tier,
    candidates: const <ScoredMangaCandidate>[],
    selectedCandidate: certified ? candidate : null,
    chapters: chapters,
  );
}

void main() {
  final manga = buildTestManga(id: 151807, titleEnglish: 'Solo Leveling');
  final online = <MangaChapter>[
    for (var i = 1; i <= 5; i++) buildTestChapter(id: '$i', sourceIndex: i),
  ];

  ReadingResumeService service({
    List<MangaChapter> offline = const <MangaChapter>[],
    Future<SourceMatchResult> Function(AnilistManga manga)? resolver,
    void Function()? onResolve,
  }) {
    return ReadingResumeService(
      loadOfflineChapters: (_) => offline,
      resolveSource: (target) {
        onResolve?.call();
        return resolver?.call(target) ??
            Future<SourceMatchResult>.value(
              _result(MatchConfidenceTier.exact, online),
            );
      },
    );
  }

  group('ReadingResumeService — Reprise 1-clic', () {
    test('sans progression : bascule fiche (noProgress)', () async {
      final result = await service().resolve(manga: manga, lastChapterId: null);
      expect(result, isA<ResumeNeedsDetails>());
      expect(
        (result as ResumeNeedsDetails).reason,
        ResumeFallbackReason.noProgress,
      );
    });

    test('chapitre téléchargé : ouverture offline sans appel source', () async {
      var resolveCalls = 0;
      final offline = [buildTestChapter(id: '3', sourceIndex: 3)];
      final result = await service(
        offline: offline,
        onResolve: () => resolveCalls++,
      ).resolve(manga: manga, lastChapterId: '3');
      expect(result, isA<ResumeReady>());
      expect((result as ResumeReady).chapter.id, '3');
      expect(result.chapters, same(offline));
      expect(resolveCalls, 0);
    });

    test('source certifiée : ouvre directement le chapitre mémorisé', () async {
      final result = await service().resolve(manga: manga, lastChapterId: '4');
      expect(result, isA<ResumeReady>());
      expect((result as ResumeReady).chapter.id, '4');
      expect(result.chapters, hasLength(5));
    });

    test(
      'chapitre terminé : ouvre le chapitre suivant (tri naturel)',
      () async {
        final result = await service().resolve(
          manga: manga,
          lastChapterId: '2',
          completed: true,
        );
        expect((result as ResumeReady).chapter.id, '3');
      },
    );

    test('dernier chapitre terminé : reste sur le dernier', () async {
      final result = await service().resolve(
        manga: manga,
        lastChapterId: '5',
        completed: true,
      );
      expect((result as ResumeReady).chapter.id, '5');
    });

    test('correspondance ambiguë : jamais d’ouverture silencieuse', () async {
      final result = await service(
        resolver: (_) async => _result(MatchConfidenceTier.ambiguous, online),
      ).resolve(manga: manga, lastChapterId: '4');
      expect(
        (result as ResumeNeedsDetails).reason,
        ResumeFallbackReason.uncertainMatch,
      );
    });

    test('chapitre absent de la source : chapterNotFound', () async {
      final result = await service().resolve(manga: manga, lastChapterId: '99');
      expect(
        (result as ResumeNeedsDetails).reason,
        ResumeFallbackReason.chapterNotFound,
      );
    });

    test('source en échec sans téléchargement : sourceUnavailable', () async {
      final result = await service(
        resolver: (_) => Future<SourceMatchResult>.error(StateError('offline')),
      ).resolve(manga: manga, lastChapterId: '4');
      expect(
        (result as ResumeNeedsDetails).reason,
        ResumeFallbackReason.sourceUnavailable,
      );
    });

    test(
      'terminé + source en échec : repli sur le chapitre téléchargé',
      () async {
        final offline = [buildTestChapter(id: '2', sourceIndex: 2)];
        final result = await service(
          offline: offline,
          resolver: (_) =>
              Future<SourceMatchResult>.error(StateError('offline')),
        ).resolve(manga: manga, lastChapterId: '2', completed: true);
        expect((result as ResumeReady).chapter.id, '2');
      },
    );

    test('identifiant hérité legacy_index résolu par sourceIndex', () async {
      final result = await service().resolve(
        manga: manga,
        lastChapterId: 'legacy_index:2',
      );
      expect((result as ResumeReady).chapter.id, '2');
    });
  });

  group('Badge +N nouv. & progression série', () {
    test('newChapterCount compare au dernier chapitre connu', () {
      expect(
        newChapterCount(lastReadChapterId: '42', latestKnownNumber: 45),
        3,
      );
      expect(
        newChapterCount(lastReadChapterId: '45.5', latestKnownNumber: 45),
        0,
      );
      expect(
        newChapterCount(lastReadChapterId: '42', latestKnownNumber: null),
        0,
      );
      expect(
        newChapterCount(
          lastReadChapterId: 'legacy_index:3',
          latestKnownNumber: 10,
        ),
        0,
      );
    });

    test(
      'seriesProgress : total AniList, puis dernier connu, puis chapitre',
      () {
        expect(
          seriesProgress(
            lastReadChapterId: '50',
            chapterProgress: 0.3,
            totalChapters: 200,
          ),
          0.25,
        );
        expect(
          seriesProgress(
            lastReadChapterId: '30',
            chapterProgress: 0.3,
            latestKnownNumber: 60,
          ),
          0.5,
        );
        expect(
          seriesProgress(
            lastReadChapterId: 'legacy_index:1',
            chapterProgress: 0.4,
          ),
          0.4,
        );
        expect(
          seriesProgress(
            lastReadChapterId: '80',
            chapterProgress: 0,
            totalChapters: 60,
          ),
          1.0,
        );
      },
    );
  });
}

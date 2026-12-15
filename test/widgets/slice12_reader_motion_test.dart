import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/utils/chapter_display.dart';
import 'package:manga_app/widgets/details/chapter_list_tile.dart';
import 'package:manga_app/widgets/reader/page_viewer.dart';
import 'package:manga_app/widgets/reader/reader_overlays.dart';
import 'package:manga_app/widgets/reader/reader_route.dart';
import 'package:manga_app/widgets/reader/zoomable_reader_page.dart';
import 'package:manga_app/widgets/shared/staggered_reveal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

MangaChapter _chapter(String id, [String? title]) => MangaChapter(
  id: id,
  title: title ?? 'Chapitre $id',
  sourceIndex: 0,
  pageUrls: const [],
  headers: const {},
);

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

Future<void> _doubleTap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(finder);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Titre propre de chapitre', () {
    test('ne répète pas « Chapitre N »', () {
      expect(chapterCleanTitle(_chapter('12')), isNull);
      expect(chapterPrimaryLabel(_chapter('12')), 'Chapitre 12');
      expect(
        chapterCleanTitle(_chapter('128', 'Chapitre 128 - Le retour')),
        'Le retour',
      );
      expect(chapterCleanTitle(_chapter('3', 'Ch. 3: Aube')), 'Aube');
      expect(chapterCleanTitle(_chapter('1', 'Prologue')), 'Prologue');
    });
  });

  group('Zoom du lecteur', () {
    testWidgets('double-tap animé : zoom puis retour ×1', (tester) async {
      final states = <bool>[];
      await tester.pumpWidget(
        _app(
          ZoomableReaderPage(
            onZoomChanged: states.add,
            child: const SizedBox.expand(key: ValueKey('page')),
          ),
        ),
      );
      final viewer = find.byType(InteractiveViewer);
      double scale() => tester
          .widget<InteractiveViewer>(viewer)
          .transformationController!
          .value
          .getMaxScaleOnAxis();

      await _doubleTap(tester, find.byKey(const ValueKey('page')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(), inExclusiveRange(1.0, 2.5), reason: 'zoom progressif');
      await tester.pumpAndSettle();
      expect(scale(), closeTo(2.5, 0.001));
      expect(states, [true]);

      await _doubleTap(tester, find.byKey(const ValueKey('page')));
      await tester.pumpAndSettle();
      expect(scale(), closeTo(1, 0.001));
      expect(states, [true, false]);
    });

    testWidgets('animations réduites : zoom instantané', (tester) async {
      await tester.pumpWidget(
        _app(
          const ZoomableReaderPage(child: SizedBox.expand(key: ValueKey('p'))),
          reduceMotion: true,
        ),
      );
      await _doubleTap(tester, find.byKey(const ValueKey('p')));
      await tester.pump();
      final scale = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(scale, closeTo(2.5, 0.001));
      // Laisse expirer le minuteur du détecteur de double-tap.
      await tester.pump(const Duration(milliseconds: 400));
    });

    testWidgets('page zoomée : le PageView ne tourne plus', (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          PageViewer(
            pageController: controller,
            itemCount: 3,
            direction: ReadingDirection.ltr,
            onCenterTap: () {},
            onPageChanged: (_) {},
            itemBuilder: (context, index) =>
                SizedBox.expand(key: ValueKey('content-$index')),
          ),
        ),
      );
      ScrollPhysics? physics() =>
          tester.widget<PageView>(find.byType(PageView)).physics;
      expect(physics(), isNot(isA<NeverScrollableScrollPhysics>()));

      await _doubleTap(tester, find.byKey(const ValueKey('content-0')));
      await tester.pumpAndSettle();
      expect(physics(), isA<NeverScrollableScrollPhysics>());

      await _doubleTap(tester, find.byKey(const ValueKey('content-0')));
      await tester.pumpAndSettle();
      expect(physics(), isNot(isA<NeverScrollableScrollPhysics>()));
    });
  });

  group('Repères du lecteur', () {
    double opacityOf(WidgetTester tester, String key) => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    testWidgets('progression visible HUD masqué, cachée HUD visible', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ReaderProgressIndicator(
            visible: true,
            currentPage: 12,
            totalPages: 45,
          ),
        ),
      );
      expect(find.text('12 / 45'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 12 sur 45'), findsOneWidget);
      final finder = find.byKey(const ValueKey('reader-progress-indicator'));
      expect(tester.widget<AnimatedOpacity>(finder).opacity, 1);

      await tester.pumpWidget(
        _app(
          const ReaderProgressIndicator(
            visible: false,
            currentPage: 12,
            totalPages: 45,
          ),
        ),
      );
      expect(tester.widget<AnimatedOpacity>(finder).opacity, 0);
    });

    testWidgets('introduction du chapitre : numéro et titre propre', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          ReaderChapterIntro(
            visible: true,
            chapter: _chapter('128', 'Chapitre 128 - Le retour'),
          ),
        ),
      );
      expect(find.text('Chapitre 128'), findsOneWidget);
      expect(find.text('Le retour'), findsOneWidget);
      expect(find.text('Touchez le centre pour les commandes'), findsOneWidget);
      expect(opacityOf(tester, 'reader-chapter-intro'), 1);
    });

    testWidgets('ReaderRoute ouvre la page en fondu', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(ReaderRoute<void>(builder: (_) => const Text('Lecteur'))),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Lecteur'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0.0, 1.0));
      await tester.pumpAndSettle();
      expect(find.text('Lecteur'), findsOneWidget);
    });
  });

  group('Liste des chapitres', () {
    late LibraryProvider library;
    final manga = AnilistManga(
      id: 7,
      titleRomaji: 'Test',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: const [],
      format: 'MANGA',
      status: 'RELEASING',
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
      await library.initialized;
    });

    Future<void> pumpTile(WidgetTester tester, MangaChapter chapter) =>
        tester.pumpWidget(
          _app(
            ChapterListTile(
              manga: manga,
              chapter: chapter,
              library: library,
              onTap: () {},
            ),
          ),
        );

    testWidgets('chapitre en cours : Reprendre + page + progression', (
      tester,
    ) async {
      final chapter = _chapter('5', 'Chapitre 5 - Tempête');
      // Hors du temps simulé : la persistance utilise de vrais minuteurs.
      await tester.runAsync(() async {
        library.updateReadingProgress(
          '7',
          chapter,
          12,
          chapterProgress: 0.4,
          forcePersist: true,
        );
      });
      await pumpTile(tester, chapter);

      expect(find.byKey(const ValueKey('current-chapter-5')), findsOneWidget);
      expect(find.text('Reprendre'), findsOneWidget);
      expect(find.text('Tempête'), findsOneWidget);
      expect(find.text('Page 12'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.4, 0.001));
    });

    testWidgets('chapitre lu : estompé avec « Lu », sans Reprendre', (
      tester,
    ) async {
      final chapter = _chapter('4');
      await tester.runAsync(() => library.markChapterRead('7', chapter));
      await pumpTile(tester, chapter);

      expect(find.text('Chapitre 4'), findsOneWidget);
      expect(find.text('Lu'), findsOneWidget);
      expect(find.text('Reprendre'), findsNothing);
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        lessThan(1),
      );
    });
  });

  group('StaggeredReveal', () {
    Widget list(StaggerGate gate, {bool reduceMotion = false}) => _app(
      ListView(
        children: [
          for (var i = 0; i < 14; i++)
            StaggeredReveal(gate: gate, index: i, child: Text('item $i')),
        ],
      ),
      reduceMotion: reduceMotion,
    );

    Finder opacityAbove(String text) =>
        find.ancestor(of: find.text(text), matching: find.byType(Opacity));

    testWidgets('fondu échelonné des premiers éléments seulement', (
      tester,
    ) async {
      await tester.pumpWidget(list(StaggerGate()));
      await tester.pump(const Duration(milliseconds: 100));
      final first = tester.widget<Opacity>(opacityAbove('item 0')).opacity;
      final fifth = tester.widget<Opacity>(opacityAbove('item 5')).opacity;
      expect(first, greaterThan(fifth));
      expect(opacityAbove('item 12'), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(opacityAbove('item 5')).opacity, 1);
    });

    testWidgets('animations réduites : aucun mouvement', (tester) async {
      await tester.pumpWidget(list(StaggerGate(), reduceMotion: true));
      expect(opacityAbove('item 0'), findsNothing);
    });

    testWidgets('fenêtre expirée : plus d’animation', (tester) async {
      final gate = StaggerGate(window: Duration.zero);
      await tester.pumpWidget(list(gate));
      expect(opacityAbove('item 0'), findsNothing);
    });
  });
}

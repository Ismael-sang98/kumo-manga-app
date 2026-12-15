import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/offline_download.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/home_screen.dart';
import 'package:manga_app/screens/main_screen.dart';
import 'package:manga_app/screens/reader_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:manga_app/widgets/home/hero_spotlight_carousel.dart';
import 'package:manga_app/widgets/home/home_skeleton.dart';
import 'package:manga_app/widgets/home/top_ten_numbered_carousel.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_factories.dart';

List<AnilistManga> _mangas(int count, {int offset = 0}) => [
  for (var i = 1; i <= count; i++)
    buildTestManga(
      id: offset + i,
      titleEnglish: 'Titre ${offset + i}',
      status: i.isOdd ? 'RELEASING' : 'FINISHED',
    ),
];

Future<(LibraryProvider, AnilistProvider)> _providers() async {
  final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
  final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
  await Future.wait([library.initialized, anilist.initialized]);
  return (library, anilist);
}

Widget _wrap(
  LibraryProvider library,
  AnilistProvider anilist,
  Widget home, {
  bool disableAnimations = true,
  MangaSourceProvider? sources,
  SettingsProvider? settings,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: library),
      ChangeNotifierProvider.value(value: anilist),
      if (sources != null) ChangeNotifierProvider.value(value: sources),
      if (settings != null) ChangeNotifierProvider.value(value: settings),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(420, 900),
          disableAnimations: disableAnimations,
        ),
        child: home,
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('MainScreen expose 4 onglets Accueil/Catalogue/Biblio/Télé', (
    tester,
  ) async {
    final (library, anilist) = await _providers();
    final sources = MangaSourceProvider();
    final settings = SettingsProvider();
    await Future.wait([sources.initialized, settings.initialized]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: anilist),
          ChangeNotifierProvider.value(value: sources),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: const MaterialApp(home: MainScreen()),
      ),
    );
    await tester.pump();

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations, hasLength(4));
    for (final label in [
      'Accueil',
      'Catalogue',
      'Bibliothèque',
      'Téléchargements',
    ]) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('HomeScreen : pilules, Hero, Top 10 et changement de portée', (
    tester,
  ) async {
    final (library, anilist) = await _providers();
    final requests = <(ShowcaseFeed, HomeScope)>[];
    Future<PagedMangaResult> fetcher(
      ShowcaseFeed feed,
      HomeScope scope,
      int page,
    ) async {
      requests.add((feed, scope));
      return (items: _mangas(12), hasNextPage: false);
    }

    await tester.pumpWidget(
      _wrap(library, anilist, HomeScreen(showcaseFetcher: fetcher)),
    );
    await tester.pump();
    await tester.pump();

    for (final scope in HomeScope.values) {
      expect(find.text(scope.label), findsOneWidget);
    }
    expect(find.byType(HeroSpotlightCarousel), findsOneWidget);
    expect(find.text('Top 10 du moment'), findsOneWidget);
    expect(find.byType(TopTenNumberedCarousel), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Top 1 :')), findsOneWidget);
    expect(requests.map((r) => r.$2).toSet(), {HomeScope.all});

    await tester.tap(find.text('Manhwa'));
    await tester.pump();
    await tester.pump();

    expect(
      requests.where((r) => r.$2 == HomeScope.manhwaKr).map((r) => r.$1),
      containsAll(ShowcaseFeed.values),
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final width in <double>[320, 360, 411]) {
    testWidgets('Squelette de chargement sans débordement à $width dp', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final (library, anilist) = await _providers();
      final pending = Completer<PagedMangaResult>();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: library),
            ChangeNotifierProvider.value(value: anilist),
          ],
          child: MaterialApp(
            home: HomeScreen(showcaseFetcher: (_, _, _) => pending.future),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(HomeSkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('HeroSpotlightCarousel avance automatiquement toutes les 6 s', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HeroSpotlightCarousel(
            mangas: _mangas(3),
            onOpenManga: (_, _) {},
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Diapositive 1 sur 3'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.bySemanticsLabel('Diapositive 2 sur 3'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('HeroSpotlightCarousel immobile si animations réduites', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: HeroSpotlightCarousel(
              mangas: _mangas(3),
              onOpenManga: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 13));
    expect(find.bySemanticsLabel('Diapositive 1 sur 3'), findsOneWidget);
  });

  testWidgets('TopTenNumberedCarousel numérote #1..#10 et ouvre la fiche', (
    tester,
  ) async {
    AnilistManga? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TopTenNumberedCarousel(
            mangas: _mangas(14),
            onOpenManga: (manga, _) => opened = manga,
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Top 1 :')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(opened?.id, 1);

    await tester.dragUntilVisible(
      find.text('10'),
      find.byType(ListView),
      const Offset(-300, 0),
    );
    expect(find.text('10'), findsOneWidget);
    expect(find.text('11'), findsNothing, reason: 'limité au Top 10');
  });

  testWidgets('Reprise 1-clic ouvre directement ReaderScreen au bon chapitre', (
    tester,
  ) async {
    final (library, anilist) = await _providers();
    final manga = buildTestManga(id: 42, titleEnglish: 'Solo Leveling');
    final chapters = [
      buildTestChapter(id: '11', sourceIndex: 11, pageCount: 0),
      buildTestChapter(id: '12', sourceIndex: 12, pageCount: 0),
    ];
    library.offlineDownloads['42'] = OfflineMangaDownload(
      manga: manga,
      chapters: chapters,
    );
    await library.saveRecentlyRead(manga);
    await library.markChapterOpened('42', chapters.last);
    final sources = MangaSourceProvider();
    final settings = SettingsProvider();
    await Future.wait([sources.initialized, settings.initialized]);

    await tester.pumpWidget(
      _wrap(
        library,
        anilist,
        sources: sources,
        settings: settings,
        HomeScreen(
          showcaseFetcher: (_, _, _) async =>
              (items: const <AnilistManga>[], hasNextPage: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Continuer la lecture'), findsOneWidget);
    expect(find.text('Ch. 12 · p. 1'), findsOneWidget);

    await tester.tap(find.text('Reprendre'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final reader = tester.widget<ReaderScreen>(find.byType(ReaderScreen));
    expect(reader.chapter.id, '12');
    expect(reader.allChapters, hasLength(2));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('MangaChapter id numérique cohérent avec le badge +N', () {
    expect(buildTestChapter(id: '12').numericNumber, 12);
    expect(
      const MangaChapter(
        id: '12.5',
        title: 'Chapitre 12.5',
        sourceIndex: 0,
        pageUrls: <Uri>[],
        headers: <String, String>{},
      ).numericNumber,
      12.5,
    );
  });
}

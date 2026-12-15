import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/library_filter_options.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/home_screen.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/screens/manga_list_screen.dart';
import 'package:manga_app/screens/search_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:manga_app/widgets/catalogue/quick_preview_sheet.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:manga_app/widgets/library/library_filter_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_factories.dart';

AnilistManga _manga(int id) => buildTestManga(
  id: id,
  titleEnglish: 'Titre $id',
  status: 'RELEASING',
  genres: const ['Adventure', 'Slice of Life'],
);

class _Env {
  _Env(this.library, this.anilist, this.sources, this.settings);

  final LibraryProvider library;
  final AnilistProvider anilist;
  final MangaSourceProvider sources;
  final SettingsProvider settings;

  static Future<_Env> create() async {
    final env = _Env(
      LibraryProvider(downloadStorage: MemoryDownloadStorage()),
      AnilistProvider(tokenStorage: MemoryTokenStorage()),
      MangaSourceProvider(),
      SettingsProvider(),
    );
    await Future.wait([
      env.library.initialized,
      env.anilist.initialized,
      env.sources.initialized,
      env.settings.initialized,
    ]);
    return env;
  }

  Widget wrap(Widget home) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: library),
      ChangeNotifierProvider.value(value: anilist),
      ChangeNotifierProvider.value(value: sources),
      ChangeNotifierProvider.value(value: settings),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(411, 900),
          disableAnimations: true,
        ),
        child: home,
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('Catalogue : grille, filtres multi-critères et puces actives', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final env = await _Env.create();
    final calls = <CatalogueFilterOptions>[];

    await tester.pumpWidget(
      env.wrap(
        SearchScreen(
          catalogueFetcher: (filters, page) async {
            calls.add(filters);
            return (items: [_manga(1), _manga(2)], hasNextPage: false);
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.text('Titre 1'), findsOneWidget);
    expect(find.text('Surprends-moi'), findsOneWidget);

    await tester.tap(find.text('Filtres'));
    await tester.pumpAndSettle();
    expect(find.text('Filtres du catalogue'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'En cours'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Manhwa KR'));
    final adventure = find.widgetWithText(FilterChip, 'Aventure');
    await tester.ensureVisible(adventure);
    await tester.pumpAndSettle();
    await tester.tap(adventure);
    await tester.pump();
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    final applied = calls.last;
    expect(applied.status, CatalogueStatus.releasing);
    expect(applied.origin, CatalogueOrigin.manhwaKr);
    expect(applied.genres, {'Adventure'});
    expect(find.widgetWithText(InputChip, 'Aventure'), findsOneWidget);
    expect(find.text('3'), findsOneWidget, reason: 'badge filtres actifs');

    final removeAdventure = find.byTooltip('Retirer le filtre Aventure');
    await tester.ensureVisible(removeAdventure);
    await tester.pumpAndSettle();
    await tester.tap(removeAdventure);
    await tester.pump();
    expect(calls.last.genres, isEmpty);
    expect(calls.last.origin, CatalogueOrigin.manhwaKr);

    await tester.pumpWidget(const SizedBox());
  });

  for (final width in <double>[320, 360, 411]) {
    testWidgets('Catalogue sans débordement à $width dp', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final env = await _Env.create();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: env.library),
            ChangeNotifierProvider.value(value: env.anilist),
          ],
          child: MaterialApp(
            home: SearchScreen(
              catalogueFetcher: (_, _) async => (
                items: [for (var i = 1; i <= 9; i++) _manga(i)],
                hasNextPage: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Titre 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Appui long : QuickPreviewSheet (genres FR, favori, fiche)', (
    tester,
  ) async {
    final env = await _Env.create();
    await tester.pumpWidget(
      env.wrap(
        SearchScreen(
          catalogueFetcher: (_, _) async =>
              (items: [_manga(7)], hasNextPage: false),
        ),
      ),
    );
    await tester.pump();

    await tester.longPress(find.text('Titre 7'));
    await tester.pumpAndSettle();

    expect(find.byType(QuickPreviewSheet), findsOneWidget);
    expect(find.text('Aventure · Tranche de vie'), findsOneWidget);
    expect(find.text('En cours'), findsWidgets);
    expect(find.text('Ouvrir la fiche'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pump();
    expect(env.library.isFavorite('7'), isTrue);
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Surprends-moi ouvre la fiche d’un manga inconnu', (
    tester,
  ) async {
    final env = await _Env.create();
    await env.library.toggleFavorite(_manga(1));
    await tester.pumpWidget(
      env.wrap(
        SearchScreen(
          catalogueFetcher: (_, _) async =>
              (items: [_manga(1), _manga(2)], hasNextPage: false),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Surprends-moi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final details = tester.widget<MangaDetailsScreen>(
      find.byType(MangaDetailsScreen),
    );
    expect(details.anilistManga.id, 2, reason: 'favori 1 exclu');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('LibraryFilterSheet renvoie statut, rattrapage, format, genre', (
    tester,
  ) async {
    LibraryFilterOptions? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => LibraryFilterSheet(
                  currentFilters: const LibraryFilterOptions(searchQuery: 'x'),
                  availableGenres: const ['Action', 'Romance'],
                  onFiltersChanged: (filters) => result = filters,
                ),
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'En cours'));
    await tester.tap(find.text('Chapitres non lus à rattraper'));
    await tester.tap(find.widgetWithText(FilterChip, 'Manhwa'));
    await tester.tap(find.widgetWithText(FilterChip, 'Romance'));
    await tester.pump();
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    expect(result?.searchQuery, 'x');
    expect(result?.releaseStatus, LibraryReleaseStatus.releasing);
    expect(result?.onlyUnread, isTrue);
    expect(result?.formats, {LibraryFormat.manhwa});
    expect(result?.genres, {'Romance'});
    expect(result?.activeFilterCount, 4);
  });

  testWidgets('Accueil : Voir plus d’un rail ouvre MangaListScreen', (
    tester,
  ) async {
    final env = await _Env.create();
    await tester.pumpWidget(
      env.wrap(
        HomeScreen(
          showcaseFetcher: (feed, scope, page) async => (
            items: [for (var i = 1; i <= 12; i++) _manga(i)],
            hasNextPage: feed == ShowcaseFeed.releasingPopular,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('En cours de diffusion'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final rail = find.ancestor(
      of: find.text('En cours de diffusion'),
      matching: find.byType(MangaHorizontalSection),
    );
    final seeMore = find.descendant(
      of: rail,
      matching: find.text('Voir\nplus'),
    );
    await tester.scrollUntilVisible(
      seeMore,
      300,
      scrollable: find.descendant(of: rail, matching: find.byType(Scrollable)),
    );
    await tester.tap(seeMore);
    await tester.pumpAndSettle();

    expect(find.byType(MangaListScreen), findsOneWidget);
    expect(find.text('En cours de diffusion'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });
}

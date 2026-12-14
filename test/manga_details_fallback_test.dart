import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/fake_adapters.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpMangaDetails(
    WidgetTester tester, {
    required AnilistManga manga,
    required LibraryProvider library,
    required MangaSourceProvider sourceProvider,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
    final settings = SettingsProvider();
    await Future.wait([anilist.initialized, settings.initialized]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: anilist),
          ChangeNotifierProvider.value(value: sourceProvider),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: MaterialApp(
          home: Scaffold(body: MangaDetailsScreen(anilistManga: manga)),
        ),
      ),
    );
    await tester.pump(); // Initial render
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1)); // Give time for microtasks
  }

  testWidgets(
    'Cas 1 : Le comportement actuel sélectionne le premier résultat avec des chapitres',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
      await library.initialized;

      final client = MockClient((request) async {
        if (request.url.path.contains('fetch.php')) {
          return http.Response(
            '<a class="asn-search-result" href="/catalogue/test1/"><h3>Manga Test</h3></a>'
            '<a class="asn-search-result" href="/catalogue/test2/"><h3>Manga Test 2</h3></a>',
            200,
          );
        }
        if (request.url.path.contains('catalogue/test1/')) {
          return http.Response(
            'panneauScan("VF", "/catalogue/test1/scan/vf/")\n<div id="titreOeuvre">Manga Test</div>',
            200,
          );
        }
        if (request.url.path.contains('get_nb_chap_et_img.php') &&
            request.url.queryParameters['oeuvre'] == 'Manga Test') {
          return http.Response('{"1": 1, "2": 1}', 200); // 2 chapters
        }
        return http.Response('', 404);
      });

      final sourceProvider = MangaSourceProvider(
        serviceFactory: (config) =>
            MangaSamaProvider(configuration: config, client: client),
      );
      await sourceProvider.initialized;

      final manga = AnilistManga(
        id: 1,
        titleRomaji: 'Manga Test',
        coverUrl: '',
        bannerUrl: '',
        description: '',
        genres: const [],
        format: 'MANGA',
        status: 'FINISHED',
      );

      await pumpMangaDetails(
        tester,
        manga: manga,
        library: library,
        sourceProvider: sourceProvider,
      );

      // Assert that chapters are displayed
      expect(find.text('Chapitre 2'), findsOneWidget);
      expect(find.text('Chapitre 1'), findsOneWidget);

      // No manual search button should be visible
      expect(find.text('Rechercher manuellement'), findsNothing);
    },
  );

  testWidgets('Cas 2 : Une association manuelle priorise la source correspondante', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'manual_links': '{"1": "Manga Test 2"}',
    });
    final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
    await library.initialized;

    final client = MockClient((request) async {
      if (request.url.path.contains('fetch.php')) {
        return http.Response(
          '<a class="asn-search-result" href="/catalogue/test1/"><h3>Manga Test</h3></a>'
          '<a class="asn-search-result" href="/catalogue/test2/"><h3>Manga Test 2</h3></a>',
          200,
        );
      }
      if (request.url.path.contains('catalogue/test2/')) {
        return http.Response(
          'panneauScan("VF", "/catalogue/test2/scan/vf/")\n<div id="titreOeuvre">Manga Test 2</div>',
          200,
        );
      }
      if (request.url.path.contains('get_nb_chap_et_img.php') &&
          request.url.queryParameters['oeuvre'] == 'Manga Test 2') {
        return http.Response('{"10": 1}', 200); // 1 chapter
      }
      return http.Response('', 404);
    });

    final sourceProvider = MangaSourceProvider(
      serviceFactory: (config) =>
          MangaSamaProvider(configuration: config, client: client),
    );
    await sourceProvider.initialized;

    final manga = AnilistManga(
      id: 1,
      titleRomaji: 'Manga Test',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: const [],
      format: 'MANGA',
      status: 'FINISHED',
    );

    await pumpMangaDetails(
      tester,
      manga: manga,
      library: library,
      sourceProvider: sourceProvider,
    );

    // Assert that only chapter 10 is displayed
    expect(find.text('Chapitre 10'), findsOneWidget);
    expect(find.text('Chapitre 1'), findsNothing);
  });

  testWidgets(
    'Cas 3 : (Fallback) Le premier résultat a 0 chapitres, il ne cherche pas le suivant et propose la recherche manuelle',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
      await library.initialized;

      final client = MockClient((request) async {
        if (request.url.path.contains('fetch.php')) {
          return http.Response(
            '<a class="asn-search-result" href="/catalogue/test1/"><h3>Manga Test</h3></a>'
            '<a class="asn-search-result" href="/catalogue/test2/"><h3>Manga Test 2</h3></a>',
            200,
          );
        }
        if (request.url.path.contains('catalogue/test1/')) {
          return http.Response(
            'panneauScan("VF", "/catalogue/test1/scan/vf/")\n<div id="titreOeuvre">Manga Test</div>',
            200,
          );
        }
        if (request.url.path.contains('get_nb_chap_et_img.php') &&
            request.url.queryParameters['oeuvre'] == 'Manga Test') {
          return http.Response('{}', 200); // 0 chapters
        }

        if (request.url.path.contains('catalogue/test2/')) {
          return http.Response(
            'panneauScan("VF", "/catalogue/test2/scan/vf/")\n<div id="titreOeuvre">Manga Test 2</div>',
            200,
          );
        }
        if (request.url.path.contains('get_nb_chap_et_img.php') &&
            request.url.queryParameters['oeuvre'] == 'Manga Test 2') {
          return http.Response('{"15": 1}', 200); // 1 chapter
        }
        return http.Response('', 404);
      });

      final sourceProvider = MangaSourceProvider(
        serviceFactory: (config) =>
            MangaSamaProvider(configuration: config, client: client),
      );
      await sourceProvider.initialized;

      final manga = AnilistManga(
        id: 1,
        titleRomaji: 'Manga Test',
        coverUrl: '',
        bannerUrl: '',
        description: '',
        genres: const [],
        format: 'MANGA',
        status: 'FINISHED',
      );

      await pumpMangaDetails(
        tester,
        manga: manga,
        library: library,
        sourceProvider: sourceProvider,
      );

      // Assert that no fallback chapter is displayed
      expect(find.text('Chapitre 15'), findsNothing);

      // Assert that the Slice 1 ambiguous confirmation banner + manual search UI are displayed
      expect(find.text('Confirmez le manga correspondant'), findsOneWidget);
      expect(find.text('Choisir le bon titre'), findsOneWidget);
      expect(find.text('Recherche manuelle'), findsOneWidget);
    },
  );
}

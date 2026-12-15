import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Fiche série longue : saut au chapitre et filtre Téléchargés', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final chapterJson = List<String>.generate(
      12,
      (i) => '"${i + 1}": 1',
    ).join(', ');
    final client = MockClient((request) async {
      if (request.url.path.contains('fetch.php')) {
        return http.Response(
          '<a class="asn-search-result" href="/catalogue/test1/">'
          '<h3>Manga Test</h3></a>',
          200,
        );
      }
      if (request.url.path.contains('catalogue/test1/')) {
        return http.Response(
          'panneauScan("VF", "/catalogue/test1/scan/vf/")\n'
          '<div id="titreOeuvre">Manga Test</div>',
          200,
        );
      }
      if (request.url.path.contains('get_nb_chap_et_img.php')) {
        return http.Response('{$chapterJson}', 200);
      }
      return http.Response('', 404);
    });
    final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
    final sources = MangaSourceProvider(
      serviceFactory: (config) =>
          MangaSamaProvider(configuration: config, client: client),
    );
    final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
    final settings = SettingsProvider();
    await Future.wait([
      library.initialized,
      sources.initialized,
      anilist.initialized,
      settings.initialized,
    ]);
    final manga = AnilistManga(
      id: 1,
      titleRomaji: 'Manga Test',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: const [],
      format: 'MANGA',
      status: 'RELEASING',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: anilist),
          ChangeNotifierProvider.value(value: sources),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: MaterialApp(
          home: Scaffold(body: MangaDetailsScreen(anilistManga: manga)),
        ),
      ),
    );
    for (final ms in [0, 50, 500, 1000]) {
      await tester.pump(Duration(milliseconds: ms));
    }

    expect(find.text('Chapitre 12'), findsOneWidget);
    expect(find.text('Tout télécharger'), findsNothing);

    await tester.enterText(find.byType(TextField), '7');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pump();
    expect(find.text('Chapitre trouvé'), findsOneWidget);
    expect(find.text('Chapitre 7'), findsWidgets);

    await tester.tap(find.byTooltip('Fermer le résultat'));
    await tester.pump();
    expect(find.text('Chapitre trouvé'), findsNothing);

    await tester.enterText(find.byType(TextField), '99,5');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pump();
    // Numéro absent : le plus proche (12) est proposé.
    expect(find.text('Chapitre trouvé'), findsOneWidget);

    await tester.ensureVisible(find.text('Téléchargés'));
    await tester.tap(find.text('Téléchargés'));
    await tester.pump();
    expect(find.text('Chapitre 1'), findsNothing);
  });
}

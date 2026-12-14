import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/search_screen.dart';
import 'package:manga_app/screens/manga_list_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/fake_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('appuie sur Voir plus ouvre MangaListScreen', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());

    // Create enough mock mangas to trigger the "Voir plus" button.
    final mockMangas = List.generate(
      20,
      (index) => {
        'id': index + 1,
        'title': {'romaji': 'Manga $index'},
        'coverImage': {'large': 'https://example.com/cover.jpg'},
        'status': 'RELEASING',
        'description': 'Description',
      },
    );

    final mockResponse = jsonEncode({
      'data': {
        'Page': {
          'pageInfo': {'hasNextPage': true},
          'media': mockMangas,
        },
      },
    });

    final anilist = AnilistProvider(
      client: MockClient((request) async {
        return http.Response(
          mockResponse,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      tokenStorage: MemoryTokenStorage(),
    );
    await Future.wait([library.initialized, anilist.initialized]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: anilist),
        ],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Scroll the Trending horizontal ListView (index 1, after the genre chips ListView)
    final trendingListView = find
        .byWidgetPredicate(
          (widget) =>
              widget is ListView && widget.scrollDirection == Axis.horizontal,
        )
        .at(1);
    final trendingScrollable = find.descendant(
      of: trendingListView,
      matching: find.byType(Scrollable),
    );
    final seeMoreFinder = find.textContaining('Voir\nplus');
    await tester.scrollUntilVisible(
      seeMoreFinder,
      300,
      scrollable: trendingScrollable,
    );
    expect(seeMoreFinder, findsWidgets);

    // Tap on the first "Voir plus" button (which should be in the Trending section)
    await tester.ensureVisible(seeMoreFinder.first);
    await tester.tap(seeMoreFinder.first);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Verify navigation to MangaListScreen
    expect(find.byType(MangaListScreen), findsOneWidget);
    expect(find.text('Tendances actuelles'), findsWidgets);

    // Verify we can go back
    final backButton = find.byTooltip('Back');
    expect(backButton, findsOneWidget);
    await tester.tap(backButton);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MangaListScreen), findsNothing);
    expect(find.byType(SearchScreen), findsOneWidget);

    library.dispose();
    anilist.dispose();
  });
}

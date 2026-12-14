import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/search_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/fake_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('affiche un état hors ligne sans message technique AniList', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
    final anilist = AnilistProvider(
      client: MockClient((request) async {
        throw http.ClientException('Connexion à AniList impossible.');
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
    await tester.pumpAndSettle();

    expect(find.text('MODE HORS LIGNE'), findsOneWidget);
    expect(
      find.text('Pas de connexion internet. Vérifiez votre réseau.'),
      findsOneWidget,
    );
    expect(find.text('Vérifier la connexion'), findsOneWidget);
    expect(find.textContaining('Connexion à AniList impossible'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    library.dispose();
    anilist.dispose();
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/library_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/fake_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('la bibliothèque expose le catalogue hors ligne', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
    final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
    await Future.wait([library.initialized, anilist.initialized]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: anilist),
        ],
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Téléchargés'), findsOneWidget);
    await tester.tap(find.text('Téléchargés'));
    await tester.pumpAndSettle();

    expect(find.text('Aucun téléchargement'), findsOneWidget);

    library.dispose();
    anilist.dispose();
  });
}

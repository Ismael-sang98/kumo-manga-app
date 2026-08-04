import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/widgets/manga_source_settings_section.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('les boutons Tester, Enregistrer et Restaurer fonctionnent', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final provider = MangaSourceProvider(
      serviceFactory: (configuration) => MangaSamaProvider(
        configuration: configuration,
        client: MockClient(
          (request) async => http.Response(
            '<a class="asn-search-result" href="/catalogue/test/">'
            '<h3>Test</h3></a>',
            200,
          ),
        ),
      ),
    );
    await provider.initialized;
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: MangaSourceSettingsSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = find.byKey(const ValueKey('manga-source-url-field'));
    final testButton = find.byKey(const ValueKey('manga-source-test-button'));
    final saveButton = find.byKey(const ValueKey('manga-source-save-button'));
    final restoreButton = find.byKey(
      const ValueKey('manga-source-restore-button'),
    );
    expect(field, findsOneWidget);
    expect(testButton, findsOneWidget);
    expect(saveButton, findsOneWidget);
    expect(restoreButton, findsOneWidget);

    await tester.enterText(field, ' https://mirror.example/source ');
    await tester.tap(testButton);
    await tester.pumpAndSettle();
    expect(provider.feedback?.level, MangaSourceFeedbackLevel.success);
    expect(
      tester.widget<TextField>(field).controller?.text,
      'https://mirror.example/source/',
    );

    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(provider.activeBaseUri.toString(), 'https://mirror.example/source/');
    expect(find.textContaining('Source active'), findsOneWidget);

    await tester.ensureVisible(restoreButton);
    await tester.tap(restoreButton);
    await tester.pumpAndSettle();
    expect(provider.activeBaseUri.toString(), 'https://anime-sama.to/');
    expect(find.textContaining('Adresse par défaut restaurée'), findsOneWidget);
  });
}

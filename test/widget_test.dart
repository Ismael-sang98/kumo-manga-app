import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/main.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MangaApp applique le thème et affiche son écran', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'is_dark_mode': true});
    final settings = SettingsProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: const MangaApp(home: Scaffold(body: Text('Accueil Kumo'))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accueil Kumo'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Kumo');
    expect(app.themeMode, ThemeMode.dark);
  });
}

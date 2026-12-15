import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/downloads_screen.dart';
import 'package:manga_app/widgets/downloads/storage_quota_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Slice 4 — Downloads UI', () {
    testWidgets(
      'StorageQuotaCard affiche espace utilisé, Wi-Fi uniquement et alerte ERR_STORAGE_QUOTA_EXCEEDED',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: StorageQuotaCard(
                  usedBytes: 2 * 1024 * 1024 * 1024,
                  limitGb: 1,
                  wifiOnly: true,
                  quotaExceeded: true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Stockage hors ligne'), findsOneWidget);
        expect(find.text('Wi-Fi uniquement'), findsOneWidget);
        expect(find.textContaining('2.00 Go / 1 Go'), findsOneWidget);
        expect(
          find.textContaining('ERR_STORAGE_QUOTA_EXCEEDED'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DownloadSettingsSheet configure Wi-Fi, Différé 24h, Conserver N et Quota 5 Go',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settings = SettingsProvider();
        await settings.initialized;

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: settings,
            child: const MaterialApp(
              home: Scaffold(body: DownloadSettingsSheet()),
            ),
          ),
        );

        await tester.tap(
          find.byKey(const ValueKey('download-wifi-only-switch')),
        );
        await tester.pumpAndSettle();
        expect(settings.downloadWifiOnly, isTrue);

        await tester.tap(find.text('Différé 24h'));
        await tester.pumpAndSettle();
        expect(settings.autoCleanupMode, 2);

        await tester.tap(find.text('3'));
        await tester.pumpAndSettle();
        expect(settings.keepLastChapters, 3);

        await tester.tap(find.byKey(const ValueKey('quota-chip-5')));
        await tester.pumpAndSettle();
        expect(settings.maxStorageLimitGB, 5);
      },
    );

    testWidgets('DownloadsScreen affiche StorageQuotaCard et l\'état vide', (
      tester,
    ) async {
      final library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
      final settings = SettingsProvider();
      await Future.wait([library.initialized, settings.initialized]);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: library),
            ChangeNotifierProvider.value(value: settings),
          ],
          child: const MaterialApp(home: DownloadsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('storage-quota-card')), findsOneWidget);
      expect(
        find.text('Aucun téléchargement en cours ou terminé.'),
        findsOneWidget,
      );
    });
  });
}

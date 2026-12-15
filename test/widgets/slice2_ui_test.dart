import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/offline_download.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/library_screen.dart';
import 'package:manga_app/screens/profile_screen.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:manga_app/widgets/explore/genre_chips_bar.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Slice 2 — UI Stabilization & Accessibility', () {
    testWidgets(
      'ProfileScreen affiche le toggle thème même en mode déconnecté',
      (tester) async {
        final settings = SettingsProvider();
        final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
        final sourceProvider = MangaSourceProvider();
        await Future.wait([
          settings.initialized,
          anilist.initialized,
          sourceProvider.initialized,
        ]);

        expect(anilist.isAuthenticated, isFalse);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: settings),
              ChangeNotifierProvider.value(value: anilist),
              ChangeNotifierProvider.value(value: sourceProvider),
            ],
            child: const MaterialApp(home: ProfileScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mode sombre'), findsOneWidget);
        final switchFinder = find.byType(Switch).first;
        await tester.ensureVisible(switchFinder);
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(settings.themeMode, ThemeMode.light);
      },
    );

    testWidgets(
      'GenreChipsBar affiche les genres sans troncature et déclenche la sélection',
      (tester) async {
        String? selected;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: GenreChipsBar(
                  genres: const <String>['Action', 'Adventure', 'Comedy'],
                  selectedGenre: null,
                  onGenreSelected: (genre) => selected = genre,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Action'), findsOneWidget);
        expect(find.text('Adventure'), findsOneWidget);
        expect(find.text('Comedy'), findsOneWidget);

        await tester.tap(find.text('Adventure'));
        await tester.pumpAndSettle();
        expect(selected, 'Adventure');
      },
    );

    testWidgets(
      'GlassSurface encapsule BackdropFilter dans un RepaintBoundary',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: GlassSurface(child: Text('Contenu'))),
          ),
        );

        expect(find.text('Contenu'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(BackdropFilter),
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'LibraryScreen menu contextuel supprime les téléchargements après confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final library = LibraryProvider(
          downloadStorage: MemoryDownloadStorage(),
        );
        final anilist = AnilistProvider(tokenStorage: MemoryTokenStorage());
        final sourceProvider = MangaSourceProvider();
        await Future.wait([
          library.initialized,
          anilist.initialized,
          sourceProvider.initialized,
        ]);

        const manga = AnilistManga(
          id: 77,
          titleRomaji: 'Vagabond',
          coverUrl: '',
          bannerUrl: '',
          description: 'Samurai',
          genres: <String>['Action'],
          format: 'MANGA',
          status: 'HIATUS',
        );
        const chapter = MangaChapter(
          id: '1',
          title: 'Chapitre 1',
          sourceIndex: 0,
          pageUrls: <Uri>[],
          headers: <String, String>{},
        );
        library.offlineDownloads['77'] = const OfflineMangaDownload(
          manga: manga,
          chapters: <MangaChapter>[chapter],
          totalSize: 4096,
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: library),
              ChangeNotifierProvider.value(value: anilist),
              ChangeNotifierProvider.value(value: sourceProvider),
            ],
            child: const MaterialApp(
              home: LibraryScreen(initialTab: MainLibraryTab.downloaded),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vagabond'), findsOneWidget);
        await tester.longPress(find.text('Vagabond'));
        await tester.pumpAndSettle();

        expect(find.text('Détails du manga'), findsOneWidget);
        expect(find.text('Supprimer les téléchargements'), findsOneWidget);

        await tester.tap(find.text('Supprimer les téléchargements'));
        await tester.pumpAndSettle();

        expect(find.text('Supprimer les téléchargements ?'), findsOneWidget);
        await tester.tap(find.text('Supprimer'));
        await tester.pumpAndSettle();

        expect(library.downloadedChaptersFor('77'), isEmpty);
      },
    );
  });
}

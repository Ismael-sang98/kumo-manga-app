import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/domain/services/chapter_batch_selector.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/chapter_alert_activator.dart';
import 'package:manga_app/providers/home_suggestions_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:manga_app/widgets/details/chapter_toolbar.dart';
import 'package:manga_app/widgets/details/manga_related_section.dart';
import 'package:manga_app/widgets/home/home_suggestion_rails.dart';
import 'package:manga_app/widgets/reader/reader_end_of_chapter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_factories.dart';

Map<String, Object?> _mediaJson(int id, String title) => {
  'id': id,
  'title': {'romaji': title, 'english': title},
  'coverImage': {'large': 'https://images.example/$id.jpg'},
  'genres': ['Action'],
  'status': 'FINISHED',
  'format': 'MANGA',
  'type': 'MANGA',
};

/// AniList simulé : recommandations 1 (favori connu), 201, 202 ; suite 301.
MockClient _relatedClient() => MockClient((request) async {
  final body = jsonEncode({
    'data': {
      'Media': {
        'recommendations': {
          'nodes': [
            {'mediaRecommendation': _mediaJson(1, 'Déjà en favori')},
            {'mediaRecommendation': _mediaJson(201, 'Lame Céleste')},
            {'mediaRecommendation': _mediaJson(202, 'Brume Rouge')},
          ],
        },
        'relations': {
          'edges': [
            {'relationType': 'SEQUEL', 'node': _mediaJson(301, 'Suite Bleue')},
          ],
        },
      },
    },
  });
  return http.Response.bytes(
    utf8.encode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
});

class _Env {
  _Env(this.library, this.anilist, this.settings);

  final LibraryProvider library;
  final AnilistProvider anilist;
  final SettingsProvider settings;

  static Future<_Env> create({http.Client? client}) async {
    final env = _Env(
      LibraryProvider(downloadStorage: MemoryDownloadStorage()),
      AnilistProvider(client: client, tokenStorage: MemoryTokenStorage()),
      SettingsProvider(),
    );
    await Future.wait([
      env.library.initialized,
      env.anilist.initialized,
      env.settings.initialized,
    ]);
    return env;
  }

  Widget wrap(Widget child, {List<ChangeNotifierProvider> extra = const []}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: library),
        ChangeNotifierProvider.value(value: anilist),
        ChangeNotifierProvider.value(value: settings),
        ...extra,
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(411, 900),
            disableAnimations: true,
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(411, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('Fin de chapitre intelligente', () {
    final releasing = buildTestManga(id: 42, status: 'RELEASING');

    testWidgets('dernier chapitre RELEASING : alerte 1 tap + similaires', (
      tester,
    ) async {
      _phone(tester);
      final env = await _Env.create(client: _relatedClient());
      await env.library.toggleFavorite(buildTestManga(id: 1));
      final scheduler = FakeBackgroundSchedulerAdapter();
      final notifications = FakeLocalNotificationAdapter();

      await tester.pumpWidget(
        env.wrap(
          ReaderEndOfChapter(
            manga: releasing,
            hasNextChapter: false,
            onNextChapter: () {},
            alertActivator: ChapterAlertActivator(
              notifications: notifications,
              scheduler: scheduler,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vous êtes à jour'), findsOneWidget);
      expect(find.text('Dans la même veine'), findsOneWidget);
      expect(find.text('Lame Céleste'), findsOneWidget);
      // Un manga déjà connu (favori) n'est jamais suggéré.
      expect(find.text('Déjà en favori'), findsNothing);

      await tester.tap(find.text('Me prévenir du prochain chapitre'));
      await tester.pumpAndSettle();

      expect(notifications.permissionRequestCount, 1);
      expect(env.library.isFavorite('42'), isTrue);
      expect(env.library.isMangaNotificationsMuted(42), isFalse);
      expect(env.settings.chapterNotificationsEnabled, isTrue);
      expect(scheduler.scheduledFrequency, const Duration(hours: 12));
      expect(find.text('Alerte activée'), findsOneWidget);
      expect(find.textContaining('vous serez prévenu'), findsOneWidget);
    });

    testWidgets('permission refusée : rien n’est activé', (tester) async {
      _phone(tester);
      final env = await _Env.create(client: _relatedClient());
      final scheduler = FakeBackgroundSchedulerAdapter();

      await tester.pumpWidget(
        env.wrap(
          ReaderEndOfChapter(
            manga: releasing,
            hasNextChapter: false,
            onNextChapter: () {},
            alertActivator: ChapterAlertActivator(
              notifications: FakeLocalNotificationAdapter(
                grantPermission: false,
              ),
              scheduler: scheduler,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Me prévenir du prochain chapitre'));
      await tester.pumpAndSettle();

      expect(env.library.isFavorite('42'), isFalse);
      expect(env.settings.chapterNotificationsEnabled, isFalse);
      expect(scheduler.scheduledFrequency, isNull);
      expect(find.textContaining('refusée'), findsOneWidget);
    });

    testWidgets('série terminée : similaires sans alerte ; chapitre suivant '
        'disponible : enchaînement direct', (tester) async {
      _phone(tester);
      final env = await _Env.create(client: _relatedClient());
      var nextCalls = 0;

      await tester.pumpWidget(
        env.wrap(
          ReaderEndOfChapter(
            manga: buildTestManga(id: 43, status: 'FINISHED'),
            hasNextChapter: false,
            onNextChapter: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vous êtes à jour'), findsOneWidget);
      expect(find.text('Me prévenir du prochain chapitre'), findsNothing);
      expect(find.text('Dans la même veine'), findsOneWidget);

      await tester.pumpWidget(
        env.wrap(
          ReaderEndOfChapter(
            manga: releasing,
            hasNextChapter: true,
            onNextChapter: () => nextCalls++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vous êtes à jour'), findsNothing);
      await tester.tap(find.text('Chapitre suivant'));
      expect(nextCalls, 1);
    });
  });

  testWidgets('Fiche : « Si vous aimez ce titre » et « Œuvres liées »', (
    tester,
  ) async {
    _phone(tester);
    final env = await _Env.create(client: _relatedClient());
    await env.library.toggleFavorite(buildTestManga(id: 1));

    await tester.pumpWidget(
      env.wrap(MangaRelatedSection(manga: buildTestManga(id: 42))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Si vous aimez ce titre'), findsOneWidget);
    expect(find.text('Brume Rouge'), findsOneWidget);
    expect(find.text('Déjà en favori'), findsNothing);
    expect(find.text('Œuvres liées'), findsOneWidget);
    expect(find.text('Suite Bleue'), findsOneWidget);
    expect(find.text('Suite'), findsOneWidget);
  });

  testWidgets(
    'Accueil : rails « Recommandé pour toi » / « Parce que tu lis »',
    (tester) async {
      _phone(tester);
      final env = await _Env.create();
      final seed = buildTestManga(id: 9, titleEnglish: 'Graine');
      final suggestions = HomeSuggestionsProvider(source: _StaticSource());
      await suggestions.load(
        const RecommendationEngineService().buildProfile(recentlyRead: [seed]),
      );

      await tester.pumpWidget(
        env.wrap(
          HomeSuggestionRails(onOpenManga: (_, _) {}),
          extra: [
            ChangeNotifierProvider<HomeSuggestionsProvider>.value(
              value: suggestions,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recommandé pour toi'), findsOneWidget);
      expect(find.text('Parce que tu lis Graine'), findsOneWidget);
      expect(find.text('Pour Toi 11'), findsOneWidget);
      expect(find.text('Similaire 12'), findsOneWidget);
    },
  );

  testWidgets('Barre chapitres : saut, filtre et lot « 5 prochains non lus »', (
    tester,
  ) async {
    _phone(tester);
    final jumps = <String>[];
    final filters = <ChapterListFilter>[];
    final batches = <ChapterBatchMode>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChapterToolbar(
            visibleCount: 25,
            totalCount: 25,
            isAscending: true,
            onToggleSort: () {},
            filter: ChapterListFilter.all,
            onFilterChanged: filters.add,
            onJump: jumps.add,
            onBatchDownload: batches.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '12,5');
    await tester.tap(find.byTooltip('Aller au chapitre'));
    expect(jumps, ['12,5']);

    await tester.tap(find.text('Non lus'));
    expect(filters, [ChapterListFilter.unread]);

    await tester.tap(find.byTooltip('Télécharger un lot de chapitres'));
    await tester.pumpAndSettle();
    expect(find.text('10 prochains non lus'), findsOneWidget);
    expect(find.text('Tous les chapitres'), findsOneWidget);
    await tester.tap(find.text('5 prochains non lus'));
    await tester.pumpAndSettle();
    expect(batches, [ChapterBatchMode.nextFiveUnread]);
  });
}

class _StaticSource implements SuggestionSource {
  @override
  Future<List<AnilistManga>> candidatesFor(List<String> topGenres) async => [
    buildTestManga(id: 11, titleEnglish: 'Pour Toi 11'),
  ];

  @override
  Future<List<AnilistManga>> similarTo(int mangaId) async => [
    buildTestManga(id: 12, titleEnglish: 'Similaire 12'),
  ];
}

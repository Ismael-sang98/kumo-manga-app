import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/theme/app_theme.dart';
import 'package:manga_app/widgets/details/source_candidate_picker_sheet.dart';
import 'package:manga_app/widgets/details/source_language_bar.dart';

ThemeData _testTheme() {
  return ThemeData.dark(useMaterial3: true).copyWith(
    extensions: const <ThemeExtension<dynamic>>[
      AppThemeExtension(
        surfaceElevated: Color(0xFF122131),
        glassSurface: Color(0x99051424),
        glassBorder: Color(0x1AFFFFFF),
        primaryAccent: Color(0xFFA078FF),
        secondaryText: Color(0xFFCBC3D7),
        success: Color(0xFF4CAF50),
        warning: Color(0xFFFFC107),
        error: Color(0xFFCF6679),
        offline: Color(0xFF9E9E9E),
      ),
    ],
  );
}

void main() {
  group('SourceCandidatePickerSheet', () {
    testWidgets(
      'affiche les candidats avec badges % et déclenche les callbacks',
      (tester) async {
        SourceMangaCandidate? picked;
        var manualTapped = false;

        final candidates = <ScoredMangaCandidate>[
          ScoredMangaCandidate(
            candidate: SourceMangaCandidate(
              id: 'c1',
              sourceId: 'anime_sama',
              title: 'Solo Leveling',
              catalogueUrl: Uri.parse('https://anime-sama.test/catalogue/c1/'),
              readerUrl: Uri.parse(
                'https://anime-sama.test/catalogue/c1/scan/vf/',
              ),
              language: MangaLanguage.vf,
            ),
            score: 0.78,
            matchedVariant: 'Solo Leveling',
          ),
          ScoredMangaCandidate(
            candidate: SourceMangaCandidate(
              id: 'c2',
              sourceId: 'mangadex',
              title: 'Solo Leveling: Ragnarok',
              catalogueUrl: Uri.parse('https://mangadex.org/title/c2'),
              readerUrl: Uri.parse('https://mangadex.org/title/c2'),
              language: MangaLanguage.va,
            ),
            score: 0.64,
            matchedVariant: 'Solo Leveling',
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(),
            home: Scaffold(
              body: SourceCandidatePickerSheet(
                mangaTitle: 'Solo Leveling',
                candidates: candidates,
                onCandidateSelected: (candidate) => picked = candidate,
                onManualSearch: () => manualTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Solo Leveling'), findsOneWidget);
        expect(find.text('Solo Leveling: Ragnarok'), findsOneWidget);
        expect(find.text('78 %'), findsOneWidget);
        expect(find.text('64 %'), findsOneWidget);
        expect(find.text('Anime-Sama'), findsOneWidget);
        expect(find.text('MangaDex'), findsOneWidget);
        expect(find.text('VF'), findsOneWidget);
        expect(find.text('VA'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('candidate-item-0')));
        await tester.pump();
        expect(picked?.id, 'c1');

        await tester.tap(
          find.byKey(const ValueKey('candidate-picker-manual-search')),
        );
        await tester.pump();
        expect(manualTapped, isTrue);
      },
    );
  });

  group('SourceLanguageBar', () {
    testWidgets(
      'affiche la source active, le toggle VF/VA et déclenche les callbacks',
      (tester) async {
        MangaLanguage? selectedLang;
        String? switchedSource;
        var fixTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(),
            home: Scaffold(
              body: SourceLanguageBar(
                activeSourceId: 'mangadex',
                selectedLanguage: MangaLanguage.vf,
                onLanguageChanged: (lang) => selectedLang = lang,
                onSourceChanged: (src) => switchedSource = src,
                onFixMatch: () => fixTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('MangaDex'), findsOneWidget);
        expect(find.text('VF'), findsOneWidget);
        expect(find.text('VA'), findsOneWidget);

        await tester.tap(find.text('VA'));
        await tester.pump();
        expect(selectedLang, MangaLanguage.va);

        await tester.tap(find.text('MangaDex'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Anime-Sama'));
        await tester.pumpAndSettle();
        expect(switchedSource, 'anime_sama');

        await tester.tap(find.byKey(const ValueKey('fix-source-match-button')));
        await tester.pump();
        expect(fixTapped, isTrue);
      },
    );
  });
}

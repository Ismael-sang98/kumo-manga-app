import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/services/chapter_batch_selector.dart';
import 'package:manga_app/domain/services/reading_direction_resolver.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/test_factories.dart';

void main() {
  group('Détection automatique du sens de lecture', () {
    test('Manhwa / Manhua → webtoon, quel que soit le défaut global', () {
      for (final origin in ['KR', 'CN', 'TW']) {
        expect(
          resolveReadingDirection(
            globalDefault: ReadingDirection.rtl,
            countryOfOrigin: origin,
          ),
          ReadingDirection.webtoon,
        );
      }
      expect(
        resolveReadingDirection(
          globalDefault: ReadingDirection.ltr,
          format: 'MANHWA',
        ),
        ReadingDirection.webtoon,
      );
    });

    test('Manga JP → rtl si le défaut global est webtoon, sinon défaut', () {
      expect(
        resolveReadingDirection(
          globalDefault: ReadingDirection.webtoon,
          countryOfOrigin: 'JP',
        ),
        ReadingDirection.rtl,
      );
      expect(
        resolveReadingDirection(
          globalDefault: ReadingDirection.ltr,
          countryOfOrigin: 'JP',
        ),
        ReadingDirection.ltr,
      );
    });

    test('la surcharge par manga l’emporte toujours', () {
      expect(
        resolveReadingDirection(
          globalDefault: ReadingDirection.rtl,
          override: ReadingDirection.ltr,
          countryOfOrigin: 'KR',
        ),
        ReadingDirection.ltr,
      );
      expect(readerDirectionMangaKey(42), 'reader_direction_manga_42');
    });
  });

  group('SettingsProvider : surcharge persistée par manga', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('set / reload / clear', () async {
      final manhwa = buildTestManga(id: 7, countryOfOrigin: 'KR');
      final settings = SettingsProvider();
      await settings.initialized;
      expect(settings.directionFor(manhwa), ReadingDirection.webtoon);

      await settings.setMangaReadingDirection(7, ReadingDirection.rtl);
      expect(settings.directionFor(manhwa), ReadingDirection.rtl);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('reader_direction_manga_7'), isNotNull);

      final reloaded = SettingsProvider();
      await reloaded.initialized;
      expect(reloaded.hasDirectionOverride(7), isTrue);
      expect(reloaded.directionFor(manhwa), ReadingDirection.rtl);
      // Les autres œuvres gardent la détection automatique.
      expect(
        reloaded.directionFor(buildTestManga(id: 8, countryOfOrigin: 'CN')),
        ReadingDirection.webtoon,
      );

      await reloaded.clearMangaReadingDirection(7);
      expect(reloaded.hasDirectionOverride(7), isFalse);
      expect(reloaded.directionFor(manhwa), ReadingDirection.webtoon);
      expect(prefs.getString('reader_direction_manga_7'), isNull);
    });
  });

  group('Saut / filtre de chapitres et lots', () {
    final chapters = [
      for (final id in ['12', '3', '1', '2', '10.5', '7', '4', '5', '6', '8'])
        buildTestChapter(id: id),
      for (var i = 13; i <= 25; i++) buildTestChapter(id: '$i'),
    ];
    bool isRead(MangaChapter c) => (c.numericNumber ?? 0) <= 3;
    bool isDownloaded(MangaChapter c) => c.id == '4' || c.id == '20';

    test('filtres Tous / Non lus / Téléchargés', () {
      List<String> ids(ChapterListFilter f) => filterChapters(
        chapters,
        f,
        isRead: isRead,
        isDownloaded: isDownloaded,
      ).map((c) => c.id).toList();

      expect(ids(ChapterListFilter.all), hasLength(chapters.length));
      expect(ids(ChapterListFilter.unread), isNot(contains('1')));
      expect(ids(ChapterListFilter.unread), hasLength(chapters.length - 3));
      expect(ids(ChapterListFilter.downloaded), ['4', '20']);
    });

    test('saut : numéro exact, plus proche, virgule, saisie invalide', () {
      expect(findChapterByNumber(chapters, '7')?.id, '7');
      expect(findChapterByNumber(chapters, '10,5')?.id, '10.5');
      expect(findChapterByNumber(chapters, '11')?.id, anyOf('10.5', '12'));
      expect(findChapterByNumber(chapters, '999')?.id, '25');
      expect(findChapterByNumber(chapters, 'abc'), isNull);
      expect(findChapterByNumber(const [], '3'), isNull);
    });

    test('5 / 10 prochains non lus : ordre croissant, sans lus ni '
        'téléchargés', () {
      List<String> batch(ChapterBatchMode mode) => selectChapterBatch(
        chapters,
        mode,
        isRead: isRead,
        isDownloaded: isDownloaded,
      ).map((c) => c.id).toList();

      expect(batch(ChapterBatchMode.nextFiveUnread), [
        '5',
        '6',
        '7',
        '8',
        '10.5',
      ]);
      expect(batch(ChapterBatchMode.nextTenUnread), [
        '5',
        '6',
        '7',
        '8',
        '10.5',
        '12',
        '13',
        '14',
        '15',
        '16',
      ]);
      final allUnread = batch(ChapterBatchMode.allUnread);
      expect(allUnread, isNot(contains('20')));
      expect(allUnread, hasLength(chapters.length - 3 - 2));
      final all = batch(ChapterBatchMode.all);
      expect(all.first, '1');
      expect(all, hasLength(chapters.length - 2));
    });
  });
}

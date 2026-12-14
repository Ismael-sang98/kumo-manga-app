import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/fake_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Reader Progress Persistence', () {
    late LibraryProvider library;
    late AnilistManga dummyManga;
    late MangaChapter dummyChapter;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      library = LibraryProvider(downloadStorage: MemoryDownloadStorage());
      await library.initialized;
      dummyManga = const AnilistManga(
        id: 1,
        titleRomaji: 'Test Manga',
        titleEnglish: 'Test Manga',
        titleNative: 'Test Manga',
        bannerUrl: '',
        coverUrl: '',
        description: '',
        genres: [],
        averageScore: 0,
        status: 'FINISHED',
        chapters: 10,
        startYear: 2020,
      );
      dummyChapter = MangaChapter(
        id: 'c1',
        title: 'Chapter 1',
        sourceIndex: 1,
        headers: const {},
        pageUrls: [Uri.parse('url1'), Uri.parse('url2'), Uri.parse('url3')],
      );
    });

    tearDown(() {
      library.dispose();
    });

    test('Initial progress is at page 1', () async {
      await library.markChapterOpened(dummyManga.id.toString(), dummyChapter);
      final progress = library.getReadingProgress(dummyManga.id.toString());
      expect(progress?.pageIndex, 1);
      expect(progress?.completed, false);
    });

    test('updateReadingProgress updates values', () async {
      await library.markChapterOpened(dummyManga.id.toString(), dummyChapter);
      library.updateReadingProgress(
        dummyManga.id.toString(),
        dummyChapter,
        2,
        pageOffsetFraction: 0.5,
        chapterProgress: 0.3,
        forcePersist: true,
      );

      final progress = library.getReadingProgress(dummyManga.id.toString());
      expect(progress?.pageIndex, 2);
      expect(progress?.pageOffsetFraction, 0.5);
      expect(progress?.chapterProgress, 0.3);
    });

    test('markChapterRead sets completed to true', () async {
      await library.markChapterOpened(dummyManga.id.toString(), dummyChapter);
      await library.markChapterRead(dummyManga.id.toString(), dummyChapter);

      final progress = library.getReadingProgress(dummyManga.id.toString());
      expect(progress?.completed, true);
    });

    test('resetChapterProgress clears progress', () async {
      await library.markChapterOpened(dummyManga.id.toString(), dummyChapter);
      library.updateReadingProgress(
        dummyManga.id.toString(),
        dummyChapter,
        3,
        forcePersist: true,
      );
      await library.resetChapterProgress(
        dummyManga.id.toString(),
        dummyChapter,
      );

      final progress = library.getReadingProgress(dummyManga.id.toString());
      expect(progress?.pageIndex, 1);
      expect(progress?.completed, false);
    });
  });
}

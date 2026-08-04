import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/utils/chapter_sort.dart';

void main() {
  group('ChapterSort', () {
    MangaChapter createChapter(String title) {
      return MangaChapter(
        id: 'id_$title',
        title: title,
        sourceIndex: 0,
        pageUrls: [],
        headers: {},
      );
    }

    test('natural sort numbers', () {
      final chapters = [
        createChapter('Chapitre 10'),
        createChapter('Chapitre 2'),
        createChapter('Chapitre 1'),
      ];

      final ascending = ChapterSort.sortChapters(
        chapters,
        ChapterSortOrder.ascending,
      );

      expect(ascending[0].title, 'Chapitre 1');
      expect(ascending[1].title, 'Chapitre 2');
      expect(ascending[2].title, 'Chapitre 10');

      final descending = ChapterSort.sortChapters(
        chapters,
        ChapterSortOrder.descending,
      );

      expect(descending[0].title, 'Chapitre 10');
      expect(descending[1].title, 'Chapitre 2');
      expect(descending[2].title, 'Chapitre 1');
    });

    test('natural sort with decimals', () {
      final chapters = [
        createChapter('Chap 1.5'),
        createChapter('Chap 1.12'),
        createChapter('Chap 1.2'),
      ];

      final ascending = ChapterSort.sortChapters(
        chapters,
        ChapterSortOrder.ascending,
      );

      expect(ascending[0].title, 'Chap 1.2');
      expect(ascending[1].title, 'Chap 1.5');
      expect(ascending[2].title, 'Chap 1.12');
    });

    test('complex mixed formats', () {
      final chapters = [
        createChapter('Bonus Chapter 1'),
        createChapter('Chapter 10'),
        createChapter('Chapter 1 (Part 2)'),
        createChapter('Chapter 1 (Part 10)'),
        createChapter('Chapter 2'),
      ];

      final ascending = ChapterSort.sortChapters(
        chapters,
        ChapterSortOrder.ascending,
      );

      expect(ascending[0].title, 'Bonus Chapter 1');
      expect(ascending[1].title, 'Chapter 1 (Part 2)');
      expect(ascending[2].title, 'Chapter 1 (Part 10)');
      expect(ascending[3].title, 'Chapter 2');
      expect(ascending[4].title, 'Chapter 10');
    });
  });
}

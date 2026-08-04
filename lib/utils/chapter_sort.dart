import 'package:manga_app/manga_sama_provider.dart';

enum ChapterSortOrder { ascending, descending }

class ChapterSort {
  /// Sorts a list of MangaChapter naturally based on their titles.
  /// This correctly handles decimals (1.12 > 1.2) and mixed formats like "Chapter 1 (Part 2)".
  static List<MangaChapter> sortChapters(
    List<MangaChapter> chapters,
    ChapterSortOrder order,
  ) {
    final copy = List<MangaChapter>.from(chapters);

    copy.sort((a, b) {
      final aTitle = a.title;
      final bTitle = b.title;

      final comparison = _naturalCompare(aTitle, bTitle);

      if (order == ChapterSortOrder.ascending) {
        return comparison;
      } else {
        return -comparison;
      }
    });

    return copy;
  }

  static int _naturalCompare(String a, String b) {
    final RegExp chunkRegex = RegExp(r'(\d+|\D+)');
    final aChunks = chunkRegex.allMatches(a).map((m) => m.group(0)!).toList();
    final bChunks = chunkRegex.allMatches(b).map((m) => m.group(0)!).toList();

    final length = aChunks.length < bChunks.length
        ? aChunks.length
        : bChunks.length;

    for (int i = 0; i < length; i++) {
      final aChunk = aChunks[i];
      final bChunk = bChunks[i];

      final aIsNum = _isNumeric(aChunk);
      final bIsNum = _isNumeric(bChunk);

      if (aIsNum && bIsNum) {
        final aNum = int.parse(aChunk);
        final bNum = int.parse(bChunk);
        final comparison = aNum.compareTo(bNum);
        if (comparison != 0) return comparison;
      } else if (aIsNum != bIsNum) {
        // Numbers come before strings
        return aIsNum ? -1 : 1;
      } else {
        final comparison = aChunk.compareTo(bChunk);
        if (comparison != 0) return comparison;
      }
    }

    return aChunks.length.compareTo(bChunks.length);
  }

  static bool _isNumeric(String str) {
    return double.tryParse(str) != null;
  }
}

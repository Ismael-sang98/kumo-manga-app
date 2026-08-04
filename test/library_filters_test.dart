import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/library_entry.dart';

void main() {
  group('LibraryEntry Filters', () {
    final manga = const AnilistManga(
      id: 1,
      titleRomaji: 'Naruto',
      titleEnglish: 'Naruto Shippuden',
      titleNative: 'ナルト',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: [],
    );

    final entry = LibraryEntry(
      manga: manga,
      isLocalFavorite: true,
      isAnilistFollowed: true,
      hasDownloads: false,
      anilistStatus: 'CURRENT',
    );

    test('matchesSearch returns true for empty query', () {
      expect(entry.matchesSearch(''), isTrue);
    });

    test('matchesSearch returns true for matching romaji title', () {
      expect(entry.matchesSearch('naruto'), isTrue);
      expect(entry.matchesSearch('NARU'), isTrue);
    });

    test('matchesSearch returns true for matching english title', () {
      expect(entry.matchesSearch('shippuden'), isTrue);
    });

    test('matchesSearch returns false for non-matching query', () {
      expect(entry.matchesSearch('one piece'), isFalse);
    });

    test('matchesStatus returns true for empty filter', () {
      expect(entry.matchesStatus(null), isTrue);
      expect(entry.matchesStatus(''), isTrue);
    });

    test('matchesStatus returns true for exact status match', () {
      expect(entry.matchesStatus('CURRENT'), isTrue);
    });

    test('matchesStatus returns false for different status', () {
      expect(entry.matchesStatus('COMPLETED'), isFalse);
    });

    test('isInLibrary returns true when any flag is true', () {
      expect(entry.isInLibrary, isTrue);
    });
  });
}

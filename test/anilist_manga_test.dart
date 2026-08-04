import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/models/anilist_manga.dart';

void main() {
  test('fromJson nettoie le HTML et tolère les nombres textuels', () {
    final manga = AnilistManga.fromJson({
      'id': '42',
      'title': {'romaji': 'Kumo', 'english': 'Cloud'},
      'coverImage': {'large': 'https://example.com/cover.jpg'},
      'description': 'Ligne 1<br>Ligne &amp; 2',
      'genres': ['Action'],
      'averageScore': '87',
      'chapters': 12.0,
      'startDate': {'year': '2024'},
    });

    expect(manga.id, 42);
    expect(manga.bestTitle, 'Cloud');
    expect(manga.description, contains('Ligne & 2'));
    expect(manga.averageScore, 87);
    expect(manga.chapters, 12);
    expect(manga.startYear, 2024);
  });
}

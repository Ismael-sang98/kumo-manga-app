import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';

void main() {
  test('classe les statuts prioritaires sans modifier la source', () {
    final source = [
      _manga(1, 'Non suivi'),
      _manga(2, 'Pause'),
      _manga(3, 'En cours'),
      _manga(4, 'Terminé'),
      _manga(5, 'À lire'),
      _manga(6, 'Relu'),
      _manga(7, 'Abandonné'),
    ];
    final originalIds = source.map((manga) => manga.id).toList();
    final entries = {
      2: _entry(2, AnilistMediaListStatus.paused),
      3: _entry(3, AnilistMediaListStatus.current),
      4: _entry(4, AnilistMediaListStatus.completed),
      5: _entry(5, AnilistMediaListStatus.planning),
      6: _entry(6, AnilistMediaListStatus.repeating),
      7: _entry(7, AnilistMediaListStatus.dropped),
    };

    final sorted = prioritizeMangaByAnilistStatus(source, entries);

    expect(sorted.map((manga) => manga.id), [3, 6, 5, 2, 1, 4, 7]);
    expect(source.map((manga) => manga.id), originalIds);
  });

  test('conserve un tri stable à priorité égale', () {
    final source = [_manga(3, 'C'), _manga(1, 'A'), _manga(2, 'B')];
    final entries = {
      3: _entry(3, AnilistMediaListStatus.current),
      1: _entry(1, AnilistMediaListStatus.current),
      2: _entry(2, AnilistMediaListStatus.current),
    };

    final sorted = prioritizeMangaByAnilistStatus(source, entries);

    expect(sorted.map((manga) => manga.id), [3, 1, 2]);
  });

  test('fusionne par identifiant AniList sans doublon fiable', () {
    final primary = [_manga(1, 'Original'), _manga(0, 'Local A')];
    final additions = [
      _manga(1, 'Doublon'),
      _manga(2, 'Nouveau'),
      _manga(0, 'Local B'),
    ];

    final merged = mergeMangaByAnilistId(primary, additions);

    expect(merged.map((manga) => manga.titleRomaji), [
      'Original',
      'Local A',
      'Nouveau',
      'Local B',
    ]);
    expect(merged.where((manga) => manga.id == 1), hasLength(1));
  });
}

AnilistManga _manga(int id, String title) {
  return AnilistManga(
    id: id,
    titleRomaji: title,
    coverUrl: '',
    bannerUrl: '',
    description: '',
    genres: const [],
  );
}

AnilistMediaListEntry _entry(int mediaId, AnilistMediaListStatus status) {
  return AnilistMediaListEntry(
    id: mediaId + 100,
    mediaId: mediaId,
    status: status,
    progress: 0,
    repeat: 0,
    updatedAt: 0,
  );
}

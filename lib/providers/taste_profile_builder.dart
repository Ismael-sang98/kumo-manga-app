import 'package:manga_app/domain/models/taste_profile.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';

/// Construit le `TasteProfile` à partir de l'état local (favoris, historique)
/// et de la liste AniList synchronisée — y compris les entrées abandonnées,
/// exclues des suggestions sans peser sur les goûts.
TasteProfile buildTasteProfile(
  LibraryProvider library,
  AnilistProvider anilist, {
  RecommendationEngineService engine = const RecommendationEngineService(),
}) {
  final entries = <(AnilistManga, AnilistMediaListStatus)>[
    for (final manga in anilist.followedMangas)
      if (anilist.mediaListEntryFor(manga.id) case final entry?)
        (manga, entry.status),
  ];
  return engine.buildProfile(
    favorites: library.favoriteMangas,
    recentlyRead: library.recentlyReadMangas,
    anilistEntries: entries,
    alsoExclude: anilist.mediaListEntries.keys.toSet(),
  );
}

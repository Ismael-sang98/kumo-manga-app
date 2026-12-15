import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/home_suggestions_provider.dart';

/// `SuggestionSource` adossée à AniList (requêtes mises en cache).
class AnilistSuggestionSource implements SuggestionSource {
  const AnilistSuggestionSource(this._anilist);

  final AnilistProvider _anilist;

  @override
  Future<List<AnilistManga>> candidatesFor(List<String> topGenres) async {
    if (topGenres.isEmpty) {
      return (await _anilist.getShowcaseFeed(ShowcaseFeed.trending)).items;
    }
    final filters = CatalogueFilterOptions(
      genres: topGenres.toSet(),
      sort: CatalogueSort.popularity,
    );
    // Deux pages : la bibliothèque exclut souvent les plus populaires.
    final pages = await Future.wait([
      _anilist.searchManga(filters: filters),
      _anilist.searchManga(filters: filters, page: 2),
    ]);
    return [for (final page in pages) ...page.items];
  }

  @override
  Future<List<AnilistManga>> similarTo(int mangaId) async =>
      (await _anilist.getMangaRelatedContent(mangaId)).recommendations;
}

import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/library_entry.dart';

/// Statut de parution filtrable en Bibliothèque.
enum LibraryReleaseStatus {
  releasing('En cours', 'RELEASING'),
  finished('Terminé', 'FINISHED');

  const LibraryReleaseStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

/// Format filtrable en Bibliothèque, déduit de `countryOfOrigin`.
enum LibraryFormat {
  manga('Manga'),
  manhwa('Manhwa'),
  manhua('Manhua');

  const LibraryFormat(this.label);

  final String label;

  static LibraryFormat of(AnilistManga manga) =>
      switch (manga.countryOfOrigin) {
        'KR' => LibraryFormat.manhwa,
        'CN' || 'TW' => LibraryFormat.manhua,
        _ => LibraryFormat.manga,
      };
}

/// Filtres avancés de `LibraryScreen` (`LibraryFilterSheet`, Slice 9).
class LibraryFilterOptions {
  const LibraryFilterOptions({
    this.searchQuery = '',
    this.releaseStatus,
    this.onlyUnread = false,
    this.formats = const <LibraryFormat>{},
    this.genres = const <String>{},
  });

  final String searchQuery;
  final LibraryReleaseStatus? releaseStatus;

  /// *Chapitres non lus à rattraper* : `unreadChapterCount > 0`.
  final bool onlyUnread;

  /// Vide = tous les formats.
  final Set<LibraryFormat> formats;

  /// Clés API AniList ; un manga doit posséder **tous** les genres choisis.
  final Set<String> genres;

  /// Filtres actifs hors recherche texte (badge du bouton filtre).
  int get activeFilterCount =>
      (releaseStatus == null ? 0 : 1) +
      (onlyUnread ? 1 : 0) +
      formats.length +
      genres.length;

  bool get hasActiveFilters => activeFilterCount > 0;

  LibraryFilterOptions copyWith({
    String? searchQuery,
    LibraryReleaseStatus? releaseStatus,
    bool clearReleaseStatus = false,
    bool? onlyUnread,
    Set<LibraryFormat>? formats,
    Set<String>? genres,
  }) {
    return LibraryFilterOptions(
      searchQuery: searchQuery ?? this.searchQuery,
      releaseStatus: clearReleaseStatus
          ? null
          : releaseStatus ?? this.releaseStatus,
      onlyUnread: onlyUnread ?? this.onlyUnread,
      formats: formats ?? this.formats,
      genres: genres ?? this.genres,
    );
  }

  /// Filtres avancés remis à zéro, recherche texte conservée.
  LibraryFilterOptions cleared() =>
      LibraryFilterOptions(searchQuery: searchQuery);

  bool matches(LibraryEntry entry) {
    final manga = entry.manga;
    if (!entry.matchesSearch(searchQuery.trim())) return false;
    if (releaseStatus != null && manga.status != releaseStatus!.apiValue) {
      return false;
    }
    if (onlyUnread && entry.unreadChapterCount <= 0) return false;
    if (formats.isNotEmpty && !formats.contains(LibraryFormat.of(manga))) {
      return false;
    }
    if (genres.isNotEmpty && !genres.every(manga.genres.contains)) {
      return false;
    }
    return true;
  }
}

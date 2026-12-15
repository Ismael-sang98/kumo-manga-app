/// Filtres multi-critères de l'onglet *Catalogue* (`S-02`, Slice 9).
///
/// Objet valeur pur (aucune dépendance Flutter) : construction des variables
/// GraphQL AniList testable unitairement.
library;

/// Statut de parution filtrable (`MediaStatus` AniList).
enum CatalogueStatus {
  releasing('En cours', 'RELEASING'),
  finished('Terminé', 'FINISHED'),
  hiatus('En pause', 'HIATUS');

  const CatalogueStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

/// Format / origine : pays (`countryOfOrigin`) et/ou format AniList.
enum CatalogueOrigin {
  mangaJp('Manga JP', country: 'JP', format: 'MANGA'),
  manhwaKr('Manhwa KR', country: 'KR'),
  manhuaCn('Manhua CN', country: 'CN'),
  oneShot('One-shot', format: 'ONE_SHOT');

  const CatalogueOrigin(this.label, {this.country, this.format});

  final String label;
  final String? country;
  final String? format;
}

/// Tri du catalogue (`MediaSort` AniList).
enum CatalogueSort {
  trending('Tendances', 'TRENDING_DESC'),
  popularity('Popularité', 'POPULARITY_DESC'),
  score('Mieux notés', 'SCORE_DESC'),
  startDate('Plus récents', 'START_DATE_DESC');

  const CatalogueSort(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

/// Dictionnaire genres AniList (clé API anglaise) → libellé français.
const Map<String, String> catalogueGenresFr = <String, String>{
  'Action': 'Action',
  'Adventure': 'Aventure',
  'Comedy': 'Comédie',
  'Drama': 'Drame',
  'Fantasy': 'Fantasy',
  'Horror': 'Horreur',
  'Mahou Shoujo': 'Magical girl',
  'Mecha': 'Mecha',
  'Music': 'Musique',
  'Mystery': 'Mystère',
  'Psychological': 'Psychologique',
  'Romance': 'Romance',
  'Sci-Fi': 'Science-fiction',
  'Slice of Life': 'Tranche de vie',
  'Sports': 'Sport',
  'Supernatural': 'Surnaturel',
  'Thriller': 'Thriller',
};

/// Libellé français d'un genre AniList (repli sur la clé brute).
String genreLabelFr(String apiGenre) => catalogueGenresFr[apiGenre] ?? apiGenre;

/// Bornes du filtre *Score minimum* (`averageScore` AniList, 0..100).
const int catalogueMinScoreMax = 90;

class CatalogueFilterOptions {
  const CatalogueFilterOptions({
    this.searchQuery = '',
    this.status,
    this.origin,
    this.genres = const <String>{},
    this.minScore,
    this.startYear,
    this.sort = CatalogueSort.trending,
  });

  final String searchQuery;
  final CatalogueStatus? status;
  final CatalogueOrigin? origin;

  /// Clés API anglaises (cf. [catalogueGenresFr]).
  final Set<String> genres;
  final int? minScore;
  final int? startYear;
  final CatalogueSort sort;

  String get trimmedQuery => searchQuery.trim();

  /// Nombre de filtres actifs hors recherche texte et tri (badge du bouton).
  int get activeFilterCount =>
      (status == null ? 0 : 1) +
      (origin == null ? 0 : 1) +
      genres.length +
      (minScore == null ? 0 : 1) +
      (startYear == null ? 0 : 1);

  bool get hasActiveFilters => activeFilterCount > 0;

  /// Copie ; les drapeaux `clear*` remettent un critère optionnel à `null`.
  CatalogueFilterOptions copyWith({
    String? searchQuery,
    CatalogueStatus? status,
    bool clearStatus = false,
    CatalogueOrigin? origin,
    bool clearOrigin = false,
    Set<String>? genres,
    int? minScore,
    bool clearMinScore = false,
    int? startYear,
    bool clearStartYear = false,
    CatalogueSort? sort,
  }) {
    return CatalogueFilterOptions(
      searchQuery: searchQuery ?? this.searchQuery,
      status: clearStatus ? null : status ?? this.status,
      origin: clearOrigin ? null : origin ?? this.origin,
      genres: genres ?? this.genres,
      minScore: clearMinScore ? null : minScore ?? this.minScore,
      startYear: clearStartYear ? null : startYear ?? this.startYear,
      sort: sort ?? this.sort,
    );
  }

  /// Filtres remis à zéro en conservant la recherche texte.
  CatalogueFilterOptions cleared() =>
      CatalogueFilterOptions(searchQuery: searchQuery);

  /// Variables GraphQL `SearchManga` ; une clé absente ne filtre pas.
  Map<String, Object> toGraphQlVariables({
    required int page,
    required int perPage,
  }) {
    final query = trimmedQuery;
    final sortedGenres = genres.toList()..sort();
    final year = startYear;
    return <String, Object>{
      'page': page,
      'perPage': perPage,
      // Une recherche texte classe d'abord par pertinence.
      'sort': <String>[
        'SEARCH_MATCH',
        sort.apiValue,
      ].sublist(query.isEmpty ? 1 : 0),
      if (query.isNotEmpty) 'search': query,
      if (status != null) 'status': status!.apiValue,
      if (origin?.country != null) 'country': origin!.country!,
      if (origin?.format != null) 'format': origin!.format!,
      if (sortedGenres.isNotEmpty) 'genres': sortedGenres,
      // `averageScore_greater` est strict : `>= minScore`.
      if (minScore != null && minScore! > 0) 'scoreGreater': minScore! - 1,
      if (year != null) ...{
        'startDateGreater': year * 10000,
        'startDateLesser': (year + 1) * 10000,
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CatalogueFilterOptions &&
      other.searchQuery == searchQuery &&
      other.status == status &&
      other.origin == origin &&
      other.genres.length == genres.length &&
      other.genres.containsAll(genres) &&
      other.minScore == minScore &&
      other.startYear == startYear &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    searchQuery,
    status,
    origin,
    Object.hashAllUnordered(genres),
    minScore,
    startYear,
    sort,
  );
}

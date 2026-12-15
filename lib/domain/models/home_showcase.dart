/// Modèles purs de la vitrine *Accueil* (`S-02A`, Slice 8).
///
/// Aucune dépendance Flutter : la construction des variables GraphQL AniList
/// est testable unitairement et partagée par `AnilistProvider`.
library;

/// Portée rapide sélectionnée via les pilules *Tout / En cours / Manga /
/// Manhwa* de `HomeScopePillsBar`.
enum HomeScope {
  all('Tout'),
  releasing('En cours'),
  mangaJp('Manga'),
  manhwaKr('Manhwa');

  const HomeScope(this.label);

  final String label;
}

/// Flux éditoriaux paginés de la vitrine.
enum ShowcaseFeed {
  /// Tendances : alimente le Hero *À la une* et le Top 10 numéroté.
  trending,

  /// *En cours de diffusion* : `status: RELEASING, sort: POPULARITY_DESC`.
  releasingPopular,

  /// *Nouvelles séries en cours* : `status: RELEASING`, démarrées depuis
  /// l'année précédente, triées `TRENDING_DESC`.
  releasingNew,

  /// *Les mieux notés* : `sort: SCORE_DESC` avec plancher de popularité pour
  /// écarter les notes non représentatives.
  topRated,
}

/// Plancher de popularité AniList du flux *Les mieux notés*.
const int topRatedPopularityFloor = 10000;

/// Construit les variables GraphQL d'un flux vitrine pour une portée donnée.
///
/// Les clés absentes ne filtrent pas côté AniList (variables nullables).
Map<String, Object> buildShowcaseVariables({
  required ShowcaseFeed feed,
  required HomeScope scope,
  required int page,
  required int perPage,
  required DateTime now,
}) {
  final variables = <String, Object>{
    'page': page,
    'perPage': perPage,
    'sort': <String>[
      switch (feed) {
        ShowcaseFeed.trending => 'TRENDING_DESC',
        ShowcaseFeed.releasingPopular => 'POPULARITY_DESC',
        ShowcaseFeed.releasingNew => 'TRENDING_DESC',
        ShowcaseFeed.topRated => 'SCORE_DESC',
      },
    ],
  };

  final feedForcesReleasing =
      feed == ShowcaseFeed.releasingPopular ||
      feed == ShowcaseFeed.releasingNew;
  if (feedForcesReleasing || scope == HomeScope.releasing) {
    variables['status'] = 'RELEASING';
  }
  switch (scope) {
    case HomeScope.mangaJp:
      variables['country'] = 'JP';
    case HomeScope.manhwaKr:
      variables['country'] = 'KR';
    case HomeScope.all:
    case HomeScope.releasing:
      break;
  }
  if (feed == ShowcaseFeed.releasingNew) {
    // FuzzyDateInt `YYYYMMDD` : séries démarrées depuis le 1er janvier N-1.
    variables['startDateGreater'] = (now.year - 1) * 10000;
  }
  if (feed == ShowcaseFeed.topRated) {
    variables['popularityGreater'] = topRatedPopularityFloor;
  }
  return variables;
}

/// Clé de cache stable d'une page de flux vitrine.
String showcaseCacheKey(ShowcaseFeed feed, HomeScope scope, int page) =>
    'showcase_${feed.name}_${scope.name}_p$page';

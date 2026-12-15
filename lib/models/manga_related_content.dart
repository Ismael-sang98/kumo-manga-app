import 'package:manga_app/models/anilist_manga.dart';

/// Œuvre liée (`relations` AniList) avec son type de relation.
class MangaRelation {
  const MangaRelation({required this.relationType, required this.manga});

  /// `SEQUEL`, `PREQUEL`, `SPIN_OFF`, `SIDE_STORY`, `PARENT`…
  final String relationType;
  final AnilistManga manga;

  String get label => relationLabelFr(relationType);
}

/// Libellé français d'un `MediaRelation` AniList.
String relationLabelFr(String relationType) => switch (relationType) {
  'SEQUEL' => 'Suite',
  'PREQUEL' => 'Préquelle',
  'SPIN_OFF' => 'Spin-off',
  'SIDE_STORY' => 'Histoire parallèle',
  'PARENT' => 'Œuvre principale',
  'ALTERNATIVE' => 'Version alternative',
  'SUMMARY' => 'Résumé',
  'COMPILATION' => 'Compilation',
  'CONTAINS' => 'Inclut',
  _ => 'Œuvre liée',
};

/// Rails *Si vous aimez ce titre* et *Œuvres liées* d'une fiche manga.
class MangaRelatedContent {
  const MangaRelatedContent({
    this.recommendations = const <AnilistManga>[],
    this.relations = const <MangaRelation>[],
  });

  final List<AnilistManga> recommendations;
  final List<MangaRelation> relations;

  bool get isEmpty => recommendations.isEmpty && relations.isEmpty;

  /// Parse `Media { recommendations { nodes } relations { edges } }` en ne
  /// gardant que les œuvres de type `MANGA`.
  factory MangaRelatedContent.fromMediaJson(Map<String, dynamic> media) {
    final recommendations = <AnilistManga>[];
    final recNodes = switch (media['recommendations']) {
      {'nodes': final List<dynamic> nodes} => nodes,
      _ => const <dynamic>[],
    };
    for (final node in recNodes) {
      if (node case {'mediaRecommendation': final Map<String, dynamic> m}) {
        if (m['type'] == null || m['type'] == 'MANGA') {
          recommendations.add(AnilistManga.fromJson(m));
        }
      }
    }
    final relations = <MangaRelation>[];
    final edges = switch (media['relations']) {
      {'edges': final List<dynamic> edges} => edges,
      _ => const <dynamic>[],
    };
    for (final edge in edges) {
      if (edge case {
        'relationType': final String type,
        'node': final Map<String, dynamic> node,
      } when node['type'] == 'MANGA') {
        relations.add(
          MangaRelation(relationType: type, manga: AnilistManga.fromJson(node)),
        );
      }
    }
    return MangaRelatedContent(
      recommendations: List<AnilistManga>.unmodifiable(recommendations),
      relations: List<MangaRelation>.unmodifiable(relations),
    );
  }
}

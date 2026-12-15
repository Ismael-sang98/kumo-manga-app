import 'package:manga_app/models/anilist_manga.dart';

/// Profil de goûts calculé localement (`GLOSSARY.md`) : poids normalisés des
/// genres et des origines, ensemble d'exclusion et œuvre « graine ».
class TasteProfile {
  const TasteProfile({
    required this.genreWeights,
    required this.originWeights,
    required this.excludedMangaIds,
    this.seed,
  });

  static const empty = TasteProfile(
    genreWeights: <String, double>{},
    originWeights: <String, double>{},
    excludedMangaIds: <int>{},
  );

  /// Somme = 1 (vide en démarrage à froid).
  final Map<String, double> genreWeights;

  /// Clés `countryOfOrigin` (`JP`, `KR`, `CN`…), somme = 1.
  final Map<String, double> originWeights;

  /// Mangas déjà connus : favoris, historique, liste AniList (tous statuts).
  final Set<int> excludedMangaIds;

  /// Œuvre du rail *Parce que tu lis [Titre]*.
  final AnilistManga? seed;

  bool get isColdStart => genreWeights.isEmpty;

  /// Genres dominants, du plus au moins pondéré.
  List<String> topGenres(int count) {
    final sorted = genreWeights.entries.toList()
      ..sort((a, b) {
        final byWeight = b.value.compareTo(a.value);
        return byWeight != 0 ? byWeight : a.key.compareTo(b.key);
      });
    return sorted.take(count).map((e) => e.key).toList(growable: false);
  }
}

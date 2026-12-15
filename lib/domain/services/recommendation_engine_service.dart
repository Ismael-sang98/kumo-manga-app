import 'dart:math' as math;

import 'package:manga_app/domain/models/taste_profile.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';

/// Moteur de Suggestions 360° (Slice 10), entièrement local et déterministe.
///
/// Pondération des signaux :
/// - favori local : `3.0` ;
/// - AniList `CURRENT` / `REPEATING` : `2.5`, `COMPLETED` : `2.0`,
///   `PAUSED` : `1.0`, `PLANNING` : `0.5`, `DROPPED` : `0` (exclu seulement) ;
/// - historique récent : `2.0 × 0.85^rang` (rang 0 = le plus récent).
///
/// Score d'un candidat : `0.7 × affinitéGenres + 0.2 × affinitéOrigine +
/// 0.1 × averageScore / 100`, où l'affinité genres est la somme des poids
/// normalisés des genres du candidat (bornée à 1).
class RecommendationEngineService {
  const RecommendationEngineService();

  static const double favoriteWeight = 3.0;
  static const double recentWeight = 2.0;
  static const double recentDecay = 0.85;

  static double anilistWeight(AnilistMediaListStatus status) =>
      switch (status) {
        AnilistMediaListStatus.current ||
        AnilistMediaListStatus.repeating => 2.5,
        AnilistMediaListStatus.completed => 2.0,
        AnilistMediaListStatus.paused => 1.0,
        AnilistMediaListStatus.planning => 0.5,
        AnilistMediaListStatus.dropped => 0.0,
      };

  TasteProfile buildProfile({
    List<AnilistManga> favorites = const <AnilistManga>[],
    List<AnilistManga> recentlyRead = const <AnilistManga>[],
    List<(AnilistManga, AnilistMediaListStatus)> anilistEntries =
        const <(AnilistManga, AnilistMediaListStatus)>[],
    Set<int> alsoExclude = const <int>{},
  }) {
    final genres = <String, double>{};
    final origins = <String, double>{};
    final excluded = <int>{...alsoExclude};

    void addSignal(AnilistManga manga, double weight) {
      excluded.add(manga.id);
      if (weight <= 0) return;
      for (final genre in manga.genres) {
        genres[genre] = (genres[genre] ?? 0) + weight;
      }
      final origin = manga.countryOfOrigin;
      if (origin != null && origin.isNotEmpty) {
        origins[origin] = (origins[origin] ?? 0) + weight;
      }
    }

    for (final manga in favorites) {
      addSignal(manga, favoriteWeight);
    }
    for (final (manga, status) in anilistEntries) {
      addSignal(manga, anilistWeight(status));
    }
    for (var rank = 0; rank < recentlyRead.length; rank++) {
      addSignal(
        recentlyRead[rank],
        recentWeight * math.pow(recentDecay, rank).toDouble(),
      );
    }

    final readingNow = anilistEntries
        .where(
          (e) =>
              e.$2 == AnilistMediaListStatus.current ||
              e.$2 == AnilistMediaListStatus.repeating,
        )
        .map((e) => e.$1);
    final seed =
        recentlyRead.firstOrNull ??
        readingNow.firstOrNull ??
        favorites.firstOrNull;

    return TasteProfile(
      genreWeights: _normalized(genres),
      originWeights: _normalized(origins),
      excludedMangaIds: Set<int>.unmodifiable(excluded),
      seed: seed,
    );
  }

  double score(TasteProfile profile, AnilistManga manga) {
    final genreAffinity = manga.genres
        .map((genre) => profile.genreWeights[genre] ?? 0)
        .fold<double>(0, (sum, weight) => sum + weight)
        .clamp(0.0, 1.0);
    final originAffinity =
        profile.originWeights[manga.countryOfOrigin ?? ''] ?? 0;
    final quality = (manga.averageScore ?? 0) / 100;
    return 0.7 * genreAffinity + 0.2 * originAffinity + 0.1 * quality;
  }

  /// Rail *Recommandé pour toi* : candidats inconnus classés par affinité.
  /// En démarrage à froid, l'ordre d'origine (popularité) est conservé.
  List<AnilistManga> rankForYou(
    TasteProfile profile,
    List<AnilistManga> candidates, {
    int limit = 10,
  }) {
    final fresh = excludeKnown(profile, candidates);
    if (profile.isColdStart) return fresh.take(limit).toList(growable: false);
    final indexed = fresh.indexed.toList()
      ..sort((a, b) {
        final byScore = score(profile, b.$2).compareTo(score(profile, a.$2));
        return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
      });
    return indexed.take(limit).map((e) => e.$2).toList(growable: false);
  }

  /// Retire 100 % des mangas connus et les doublons, ordre conservé.
  List<AnilistManga> excludeKnown(
    TasteProfile profile,
    List<AnilistManga> candidates, {
    int? limit,
  }) {
    final seen = <int>{};
    final fresh = candidates.where(
      (manga) =>
          !profile.excludedMangaIds.contains(manga.id) && seen.add(manga.id),
    );
    return (limit == null ? fresh : fresh.take(limit)).toList(growable: false);
  }

  static Map<String, double> _normalized(Map<String, double> raw) {
    final total = raw.values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return const <String, double>{};
    return Map<String, double>.unmodifiable(
      raw.map((key, value) => MapEntry(key, value / total)),
    );
  }
}

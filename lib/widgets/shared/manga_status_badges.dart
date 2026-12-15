import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';

/// Libellés de badges vitrine dérivés des métadonnées AniList : origine
/// (`MANHWA` / `MANHUA`) puis statut (`EN COURS`).
List<String> showcaseBadgeLabels(
  AnilistManga manga, {
  bool includeStatus = true,
}) {
  final origin = switch (manga.countryOfOrigin) {
    'KR' => 'MANHWA',
    'CN' || 'TW' => 'MANHUA',
    _ => null,
  };
  return <String>[
    ?origin,
    if (includeStatus && manga.status == 'RELEASING') 'EN COURS',
  ];
}

/// Pile verticale de micro-badges (`microBadge` 10 sp) posée sur une
/// couverture, au-dessus du dégradé bas.
class MangaStatusBadges extends StatelessWidget {
  const MangaStatusBadges({
    super.key,
    required this.manga,
    this.showStatus = true,
  });

  final AnilistManga manga;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final labels = showcaseBadgeLabels(manga, includeStatus: showStatus);
    if (labels.isEmpty) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final label in labels)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: label == 'EN COURS'
                    ? colorScheme.primary
                    : colorScheme.secondary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Text(
                  label,
                  style: TextStyle(
                    color: label == 'EN COURS'
                        ? colorScheme.onPrimary
                        // Noir sur Sakura : contraste >= 5:1 dans les 2 thèmes.
                        : Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Note moyenne `★ 85` lisible sur le dégradé bas d'une couverture.
class MangaScoreLabel extends StatelessWidget {
  const MangaScoreLabel({super.key, required this.score});

  final int? score;

  @override
  Widget build(BuildContext context) {
    final value = score;
    if (value == null || value <= 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 14),
        const SizedBox(width: 4),
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
        ),
      ],
    );
  }
}

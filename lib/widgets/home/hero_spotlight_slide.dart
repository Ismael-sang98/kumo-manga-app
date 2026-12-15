import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/shared/animated_pressable.dart';
import 'package:manga_app/widgets/shared/manga_status_badges.dart';

/// Diapositive *À la une* : bannière plein cadre, couverture `Hero`, titre
/// lisible `bestTitle` et métadonnées en français.
class HeroSpotlightSlide extends StatelessWidget {
  const HeroSpotlightSlide({
    super.key,
    required this.manga,
    required this.rank,
    required this.heroTag,
    required this.onTap,
  });

  final AnilistManga manga;
  final int rank;
  final String heroTag;
  final VoidCallback onTap;

  String get _metadata {
    final parts = <String>[
      if (manga.statusLabel.isNotEmpty) manga.statusLabel,
      ...manga.genres.take(2),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = manga.bannerUrl.isNotEmpty
        ? manga.bannerUrl
        : manga.coverUrl;

    return Semantics(
      button: true,
      label: 'À la une numéro $rank : ${manga.bestTitle}. Ouvrir la fiche.',
      excludeSemantics: true,
      child: AnimatedPressable(
        scaleDown: 0.98,
        onPressed: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                fadeInDuration: kImageFadeIn,
                fadeOutDuration: kImageFadeOut,
                imageUrl: background,
                fit: BoxFit.cover,
                memCacheWidth: 900,
                placeholder: (_, _) =>
                    ColoredBox(color: colorScheme.surfaceContainer),
                errorWidget: (_, _, _) =>
                    ColoredBox(color: colorScheme.surfaceContainer),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.25, 1.0],
                    colors: [Colors.transparent, Color(0xE6051424)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          fadeInDuration: kImageFadeIn,
                          fadeOutDuration: kImageFadeOut,
                          imageUrl: manga.coverUrl,
                          width: 76,
                          height: 114,
                          fit: BoxFit.cover,
                          memCacheWidth: 228,
                          errorWidget: (_, _, _) =>
                              ColoredBox(color: colorScheme.surfaceContainer),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: _SlideText(manga, _metadata)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideText extends StatelessWidget {
  const _SlideText(this.manga, this.metadata);

  final AnilistManga manga;
  final String metadata;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MangaScoreLabel(score: manga.averageScore),
            const SizedBox(width: 8),
            // Le statut figure déjà dans la ligne de métadonnées.
            MangaStatusBadges(manga: manga, showStatus: false),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          manga.bestTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.3,
          ),
        ),
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            metadata,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

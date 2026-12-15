import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/shared/animated_pressable.dart';
import 'package:manga_app/widgets/shared/manga_status_badges.dart';

/// Classement *Top 10* numéroté (`#1..#10`) : grand chiffre en contour
/// lavande chevauché par la couverture.
class TopTenNumberedCarousel extends StatelessWidget {
  const TopTenNumberedCarousel({
    super.key,
    required this.mangas,
    required this.onOpenManga,
  });

  final List<AnilistManga> mangas;
  final void Function(AnilistManga manga, String heroTag) onOpenManga;

  @override
  Widget build(BuildContext context) {
    final items = mangas.take(10).toList(growable: false);
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 226,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          final manga = items[index];
          final heroTag = 'top10_${manga.id}';
          return _RankedTile(
            manga: manga,
            rank: index + 1,
            heroTag: heroTag,
            onTap: () => onOpenManga(manga, heroTag),
          );
        },
      ),
    );
  }
}

class _RankedTile extends StatelessWidget {
  const _RankedTile({
    required this.manga,
    required this.rank,
    required this.heroTag,
    required this.onTap,
  });

  static const double _coverWidth = 112;
  static const double _coverHeight = 168;

  final AnilistManga manga;
  final int rank;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final numeralWidth = rank >= 10 ? 84.0 : 52.0;

    return Semantics(
      button: true,
      label: 'Top $rank : ${manga.bestTitle}. Ouvrir la fiche.',
      excludeSemantics: true,
      child: AnimatedPressable(
        scaleDown: 0.96,
        onPressed: onTap,
        child: SizedBox(
          width: numeralWidth + _coverWidth - 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: _coverHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      bottom: -14,
                      child: _RankNumeral(rank: rank),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: _coverWidth,
                      child: _RankCover(manga: manga, heroTag: heroTag),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: _coverWidth,
                child: Text(
                  manga.bestTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankNumeral extends StatelessWidget {
  const _RankNumeral({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Text(
        '$rank',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: 112,
          fontWeight: FontWeight.w900,
          height: 1.0,
          letterSpacing: rank >= 10 ? -10 : 0,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = colorScheme.primary.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _RankCover extends StatelessWidget {
  const _RankCover({required this.manga, required this.heroTag});

  final AnilistManga manga;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Hero(
      tag: heroTag,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              fadeInDuration: kImageFadeIn,
              fadeOutDuration: kImageFadeOut,
              imageUrl: manga.coverUrl,
              fit: BoxFit.cover,
              memCacheWidth: 250,
              placeholder: (_, _) =>
                  ColoredBox(color: colorScheme.surfaceContainer),
              errorWidget: (_, _, _) =>
                  ColoredBox(color: colorScheme.surfaceContainer),
            ),
            Positioned(
              right: 6,
              bottom: 6,
              child: MangaStatusBadges(manga: manga),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/theme/app_theme.dart';
import 'package:manga_app/widgets/shared/animated_pressable.dart';

class AppMangaCard extends StatelessWidget {
  final AnilistManga manga;
  final String heroTag;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? progressLabel;
  final bool isFavorite;
  final bool isDownloaded;
  final bool isAnilistFollowed;
  final Widget? topRightWidget;

  const AppMangaCard({
    super.key,
    required this.manga,
    required this.heroTag,
    this.onTap,
    this.onLongPress,
    this.progressLabel,
    this.isFavorite = false,
    this.isDownloaded = false,
    this.isAnilistFollowed = false,
    this.topRightWidget,
  });

  Widget _buildBadge(IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 12, color: color),
    );
  }

  Widget _buildTextBadge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();

    return AnimatedPressable(
      onPressed: onTap,
      scaleDown: 0.95,
      child: GestureDetector(
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Cover
                  Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        ext?.radiusCard ?? 12,
                      ),
                      child: CachedNetworkImage(
                        imageUrl: manga.coverUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        memCacheWidth: 250, // Optimize memory for grid cards
                        placeholder: (context, url) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  ),
                  // Bottom scrim gradient for score contrast on bright covers
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            ext?.radiusCard ?? 12,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.58, 1.0],
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.62),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Progress Badge
                  if (progressLabel != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Chap. $progressLabel',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  // Badges
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Row(
                      children: [
                        if (isAnilistFollowed)
                          _buildTextBadge('AL', const Color(0xFF02A9FF)),
                        if (isFavorite)
                          _buildBadge(Icons.favorite, Colors.pinkAccent),
                        if (isDownloaded)
                          _buildBadge(Icons.download, Colors.greenAccent),
                      ],
                    ),
                  ),
                  // Score
                  if (manga.averageScore != null && manga.averageScore! > 0)
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            manga.averageScore.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 4),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Top Right Widget (e.g. Follow button)
                  if (topRightWidget != null)
                    Positioned(top: 2, right: 2, child: topRightWidget!),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Title
            Text(
              manga.titleRomaji,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

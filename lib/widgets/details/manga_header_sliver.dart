import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/theme/app_theme.dart';

class MangaHeaderSliver extends StatelessWidget {
  const MangaHeaderSliver({super.key, required this.manga, this.heroTag});

  final AnilistManga manga;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final bgImageUrl = manga.bannerUrl.isNotEmpty
        ? manga.bannerUrl
        : manga.coverUrl;
    final primaryTitle = manga.bestTitle;
    final hasDistinctRomaji =
        manga.titleRomaji.trim().isNotEmpty &&
        manga.titleRomaji.trim().toLowerCase() !=
            primaryTitle.trim().toLowerCase();
    final isReleasing = manga.status == 'RELEASING';
    final statusColor = isReleasing
        ? (themeExt?.success ?? Colors.green)
        : colorScheme.onSurfaceVariant;

    return Stack(
      children: [
        SizedBox(
          height: 308,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: themeExt?.blurLight ?? 8.0,
                    sigmaY: themeExt?.blurLight ?? 8.0,
                  ),
                  child: CachedNetworkImage(
                    fadeInDuration: kImageFadeIn,
                    fadeOutDuration: kImageFadeOut,
                    imageUrl: bgImageUrl,
                    fit: BoxFit.cover,
                    memCacheWidth: 400,
                  ),
                ),
              ),
              Container(color: Colors.black.withValues(alpha: 0.32)),
            ],
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  colorScheme.surface.withValues(alpha: 0.5),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 20,
          right: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Hero(
                  tag: heroTag ?? 'details_cover_${manga.id}',
                  child: CachedNetworkImage(
                    fadeInDuration: kImageFadeIn,
                    fadeOutDuration: kImageFadeOut,
                    imageUrl: manga.coverUrl,
                    width: 120,
                    height: 180,
                    fit: BoxFit.cover,
                    memCacheWidth: 250,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (manga.averageScore != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 14,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${manga.averageScore}%',
                                  style: TextStyle(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (manga.statusLabel.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              manga.statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      primaryTitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                        height: 1.2,
                      ),
                    ),
                    if (hasDistinctRomaji) ...[
                      const SizedBox(height: 4),
                      Text(
                        manga.titleRomaji,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

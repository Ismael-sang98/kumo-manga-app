import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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

    return Stack(
      children: [
        SizedBox(
          height: 300,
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
                    imageUrl: bgImageUrl,
                    fit: BoxFit.cover,
                    memCacheWidth: 400,
                  ),
                ),
              ),
              Container(color: Colors.black.withValues(alpha: 0.3)),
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
                    const SizedBox(height: 8),
                    Text(
                      manga.titleRomaji,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                        height: 1.2,
                      ),
                    ),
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

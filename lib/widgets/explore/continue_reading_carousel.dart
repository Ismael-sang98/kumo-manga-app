import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/widgets/shared/animated_pressable.dart';
import 'package:provider/provider.dart';

class ContinueReadingCarousel extends StatelessWidget {
  const ContinueReadingCarousel({super.key, required this.onOpenManga});

  final void Function(AnilistManga manga, String heroTag) onOpenManga;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Consumer<LibraryProvider>(
      builder: (context, library, _) {
        final recents = library.recentlyReadMangas;
        if (recents.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Continuer la lecture',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: recents.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final manga = recents[index];
                  final lastChap = library.getLastReadChapterLabel(
                    manga.id.toString(),
                  );
                  final heroTag = 'recent_${manga.id}';
                  return AnimatedPressable(
                    scaleDown: 0.97,
                    onPressed: () => onOpenManga(manga, heroTag),
                    child: SizedBox(
                      width: 280,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: colorScheme.surfaceContainer,
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Row(
                          children: [
                            Hero(
                              tag: heroTag,
                              child: CachedNetworkImage(
                                imageUrl: manga.coverUrl,
                                width: 80,
                                height: 120,
                                fit: BoxFit.cover,
                                memCacheWidth: 200,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    manga.titleRomaji,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (lastChap != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Reprendre Ch.$lastChap',
                                      style: TextStyle(
                                        color: colorScheme.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Continuer',
                                      style: TextStyle(
                                        color: colorScheme.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
          ],
        );
      },
    );
  }
}

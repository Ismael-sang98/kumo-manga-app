import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/models/library_entry.dart';
import 'package:manga_app/screens/manga_details_screen.dart';

class MangaLibraryListTile extends StatelessWidget {
  final LibraryEntry entry;
  final VoidCallback? onLongPress;
  final bool showAnilistBadge;

  const MangaLibraryListTile({
    super.key,
    required this.entry,
    this.onLongPress,
    this.showAnilistBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final manga = entry.manga;
    final hasProgress = entry.localProgressLabel != null;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (context) => MangaDetailsScreen(
              anilistManga: manga,
              heroTag: 'library_list_${manga.id}',
            ),
            settings: RouteSettings(name: '/library/manga/${manga.id}'),
          ),
        );
      },
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover
            Hero(
              tag: 'library_list_${manga.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  fadeInDuration: kImageFadeIn,
                  fadeOutDuration: kImageFadeOut,
                  imageUrl: manga.coverUrl,
                  fit: BoxFit.cover,
                  width: 60,
                  height: 90,
                  placeholder: (context, url) =>
                      Container(color: colorScheme.surfaceContainerHighest),
                  errorWidget: (context, url, error) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manga.bestTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (entry.anilistStatus != null)
                    Text(
                      entry.anilistProgress != null &&
                              entry.anilistProgress! > 0
                          ? '${entry.anilistStatus} • Chap. ${entry.anilistProgress}'
                          : entry.anilistStatus!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (hasProgress)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Lu: Ch. ${entry.localProgressLabel}',
                            style: TextStyle(
                              color: colorScheme.onPrimaryContainer,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (showAnilistBadge && entry.isAnilistFollowed)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF02A9FF,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'AL',
                            style: TextStyle(
                              color: Color(0xFF02A9FF),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (entry.isLocalFavorite)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.favorite,
                            size: 14,
                            color: Colors.pinkAccent,
                          ),
                        ),
                      if (entry.hasDownloads)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.download,
                            size: 14,
                            color: Colors.greenAccent,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:manga_app/widgets/catalogue/quick_preview_header.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:provider/provider.dart';

/// Aperçu rapide au maintien sur une carte (`M-09`) : couverture, synopsis,
/// genres FR, statut, note et actions *Favori* / *Suivre AniList* / *Fiche*.
class QuickPreviewSheet extends StatelessWidget {
  const QuickPreviewSheet({
    super.key,
    required this.manga,
    required this.onOpenDetails,
  });

  final AnilistManga manga;
  final VoidCallback onOpenDetails;

  static Future<void> show(
    BuildContext context, {
    required AnilistManga manga,
    required VoidCallback onOpenDetails,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => GlassSurface(
        borderTopOnly: true,
        borderRadius: 20,
        child: QuickPreviewSheet(manga: manga, onOpenDetails: onOpenDetails),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFavorite = context.select<LibraryProvider, bool>(
      (library) => library.isFavorite(manga.id.toString()),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    fadeInDuration: kImageFadeIn,
                    fadeOutDuration: kImageFadeOut,
                    imageUrl: manga.coverUrl,
                    width: 96,
                    height: 144,
                    fit: BoxFit.cover,
                    memCacheWidth: 250,
                    errorWidget: (_, _, _) =>
                        ColoredBox(color: colorScheme.surfaceContainer),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: QuickPreviewHeader(manga: manga)),
              ],
            ),
            if (manga.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                manga.description,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  isSelected: isFavorite,
                  onPressed: () =>
                      context.read<LibraryProvider>().toggleFavorite(manga),
                  icon: const Icon(Icons.favorite_border),
                  selectedIcon: Icon(
                    Icons.favorite,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                AnilistFollowButton(
                  manga: manga,
                  style: AnilistFollowButtonStyle.compact,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onOpenDetails();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Ouvrir la fiche'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

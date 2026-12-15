import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:manga_app/widgets/app_manga_card.dart';
import 'package:manga_app/widgets/catalogue/quick_preview_sheet.dart';

class MangaHorizontalSection extends StatelessWidget {
  const MangaHorizontalSection({
    super.key,
    required this.title,
    required this.mangas,
    required this.heroPrefix,
    required this.onOpenManga,
    this.onSeeMore,
    this.spacingAfterTitle = 16,
  });

  final String title;
  final List<AnilistManga> mangas;
  final String heroPrefix;
  final void Function(AnilistManga manga, String heroTag) onOpenManga;
  final VoidCallback? onSeeMore;
  final double spacingAfterTitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayCount = mangas.length > 10 ? 10 : mangas.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
              letterSpacing: -0.2,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        SizedBox(height: spacingAfterTitle),
        SizedBox(
          height: 240,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: displayCount + (onSeeMore == null ? 0 : 1),
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              if (index == displayCount) {
                return _SeeMoreCard(onTap: onSeeMore!);
              }
              final manga = mangas[index];
              final heroTag = '${heroPrefix}_${manga.id}';
              return SizedBox(
                width: 120,
                child: AppMangaCard(
                  manga: manga,
                  heroTag: heroTag,
                  onTap: () => onOpenManga(manga, heroTag),
                  onLongPress: () => QuickPreviewSheet.show(
                    context,
                    manga: manga,
                    onOpenDetails: () => onOpenManga(manga, heroTag),
                  ),
                  topRightWidget: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: AnilistFollowButton(
                      manga: manga,
                      style: AnilistFollowButtonStyle.compact,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SeeMoreCard extends StatelessWidget {
  const _SeeMoreCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 120,
      margin: const EdgeInsets.only(bottom: 54),
      child: Material(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.4),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            button: true,
            label: 'Afficher toutes les tendances',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.arrow_forward_ios,
                  color: colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  'Voir\nplus',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

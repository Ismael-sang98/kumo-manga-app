import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/home/continue_reading_actions.dart';
import 'package:manga_app/widgets/shared/animated_pressable.dart';

/// Carte *Continuer la lecture* : couverture, chapitre/page, progression
/// série, badge `+N nouv.` et bouton **Reprendre** (1 clic vers le lecteur).
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.manga,
    required this.heroTag,
    required this.chapterLabel,
    required this.pageIndex,
    required this.progress,
    required this.newChapters,
    required this.isResuming,
    required this.onOpenDetails,
    required this.onResume,
  });

  final AnilistManga manga;
  final String heroTag;
  final String? chapterLabel;
  final int pageIndex;
  final double progress;
  final int newChapters;
  final bool isResuming;
  final VoidCallback onOpenDetails;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final position = chapterLabel == null
        ? 'Pas encore commencé'
        : 'Ch. $chapterLabel · p. $pageIndex';

    return AnimatedPressable(
      scaleDown: 0.98,
      onPressed: onOpenDetails,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Hero(
              tag: heroTag,
              child: CachedNetworkImage(
                fadeInDuration: kImageFadeIn,
                fadeOutDuration: kImageFadeOut,
                imageUrl: manga.coverUrl,
                width: 88,
                height: double.infinity,
                fit: BoxFit.cover,
                memCacheWidth: 200,
                errorWidget: (_, _, _) =>
                    ColoredBox(color: colorScheme.surfaceContainerHigh),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      manga.bestTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      position,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    _ProgressLine(progress: progress),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (newChapters > 0)
                          ContinueReadingNewBadge(count: newChapters),
                        const Spacer(),
                        ContinueReadingResumeButton(
                          isResuming: isResuming,
                          title: manga.bestTitle,
                          onResume: onResume,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final percent = (progress * 100).round();
    return Semantics(
      label: 'Progression $percent %',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 4,
          backgroundColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
        ),
      ),
    );
  }
}

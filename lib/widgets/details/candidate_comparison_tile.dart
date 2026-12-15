import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/theme/app_theme.dart';

class CandidateComparisonTile extends StatelessWidget {
  const CandidateComparisonTile({
    super.key,
    required this.index,
    required this.scored,
    required this.onTap,
  });

  final int index;
  final ScoredMangaCandidate scored;
  final VoidCallback onTap;

  String _sourceLabel(String sourceId) => switch (sourceId) {
    KumoDatabase.animeSamaSourceId => 'Anime-Sama',
    KumoDatabase.mangadexSourceId => 'MangaDex',
    _ => sourceId,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final textTheme = Theme.of(context).textTheme;
    final candidate = scored.candidate;
    final percent = scored.scorePercent;
    final isHigh = scored.isVerifiedAnilistId || percent >= 92;
    final badgeColor = isHigh
        ? (themeExt?.success ?? colorScheme.primary)
        : (themeExt?.warning ?? colorScheme.secondary);
    final coverUrl = candidate.coverUrl;

    return Material(
      color: colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('candidate-item-$index'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: coverUrl != null && coverUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: coverUrl,
                          width: 44,
                          height: 62,
                          fit: BoxFit.cover,
                          memCacheWidth: 140,
                          errorWidget: (_, _, _) =>
                              _FallbackCover(colorScheme: colorScheme),
                        )
                      : _FallbackCover(colorScheme: colorScheme),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _CandidatePill(
                            label: _sourceLabel(candidate.sourceId),
                            background: colorScheme.primaryContainer.withValues(
                              alpha: 0.25,
                            ),
                            foreground: colorScheme.primary,
                          ),
                          _CandidatePill(
                            label: candidate.language == MangaLanguage.vf
                                ? 'VF'
                                : 'VA',
                            background: colorScheme.surfaceContainerHighest,
                            foreground: colorScheme.onSurfaceVariant,
                          ),
                          if (scored.isVerifiedAnilistId)
                            _CandidatePill(
                              key: ValueKey('verified-id-badge-$index'),
                              label: 'ID AniList vérifié',
                              icon: Icons.verified_rounded,
                              background: (themeExt?.success ?? Colors.green)
                                  .withValues(alpha: 0.18),
                              foreground:
                                  themeExt?.success ?? colorScheme.primary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$percent %',
                    style: textTheme.labelMedium?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 62,
    color: colorScheme.surfaceContainerHighest,
    alignment: Alignment.center,
    child: Icon(
      Icons.menu_book_rounded,
      size: 20,
      color: colorScheme.onSurfaceVariant,
    ),
  );
}

class _CandidatePill extends StatelessWidget {
  const _CandidatePill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

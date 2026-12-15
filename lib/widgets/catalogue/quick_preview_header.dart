import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/shared/manga_status_badges.dart';

/// En-tête de `QuickPreviewSheet` : titre, statut, format/année, note, genres.
class QuickPreviewHeader extends StatelessWidget {
  const QuickPreviewHeader({super.key, required this.manga});

  final AnilistManga manga;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final meta = <String>[
      if (manga.formatLabel.isNotEmpty) manga.formatLabel,
      if (manga.startYear != null) '${manga.startYear}',
      if (manga.chapters != null) '${manga.chapters} ch.',
    ].join(' · ');
    final score = manga.averageScore;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          manga.bestTitle,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.3,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (manga.statusLabel.isNotEmpty)
              _Pill(
                label: manga.statusLabel,
                highlighted: manga.status == 'RELEASING',
              ),
            MangaStatusBadges(manga: manga, showStatus: false),
            if (score != null && score > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 2),
                  Text(
                    '$score',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            meta,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (manga.genres.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            manga.genres.take(4).map(genreLabelFr).join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlighted ? colorScheme.primary : colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: highlighted
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

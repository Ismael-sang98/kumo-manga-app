import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/widgets/details/candidate_comparison_tile.dart';
import 'package:manga_app/widgets/glass_surface.dart';

class SourceCandidatePickerSheet extends StatelessWidget {
  const SourceCandidatePickerSheet({
    super.key,
    required this.mangaTitle,
    required this.candidates,
    required this.onCandidateSelected,
    required this.onManualSearch,
    this.referenceCoverUrl,
  });

  final String mangaTitle;
  final List<ScoredMangaCandidate> candidates;
  final ValueChanged<SourceMangaCandidate> onCandidateSelected;
  final VoidCallback onManualSearch;
  final String? referenceCoverUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visibleCandidates = candidates.take(5).toList(growable: false);
    final hasRefCover =
        referenceCoverUrl != null && referenceCoverUrl!.trim().isNotEmpty;

    return GlassSurface(
      borderTopOnly: true,
      borderRadius: 20,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Confirmez la correspondance',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                key: const ValueKey('anilist-reference-header'),
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (hasRefCover) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        fadeInDuration: kImageFadeIn,
                        fadeOutDuration: kImageFadeOut,
                        imageUrl: referenceCoverUrl!,
                        width: 42,
                        height: 60,
                        fit: BoxFit.cover,
                        memCacheWidth: 140,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      'Comparez la fiche AniList « $mangaTitle » aux couvertures '
                      'trouvées ci-dessous pour enregistrer le bon manga.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (visibleCandidates.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Aucun candidat fiable trouvé.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: visibleCandidates.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final scored = visibleCandidates[index];
                      return CandidateComparisonTile(
                        index: index,
                        scored: scored,
                        onTap: () => onCandidateSelected(scored.candidate),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('candidate-picker-manual-search'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onManualSearch,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Rechercher manuellement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/theme/app_theme.dart';
import 'package:manga_app/widgets/glass_surface.dart';

class SourceCandidatePickerSheet extends StatelessWidget {
  const SourceCandidatePickerSheet({
    super.key,
    required this.mangaTitle,
    required this.candidates,
    required this.onCandidateSelected,
    required this.onManualSearch,
  });

  final String mangaTitle;
  final List<ScoredMangaCandidate> candidates;
  final ValueChanged<SourceMangaCandidate> onCandidateSelected;
  final VoidCallback onManualSearch;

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
    final visibleCandidates = candidates.take(5).toList(growable: false);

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
              const SizedBox(height: 4),
              Text(
                'Plusieurs titres correspondent à « $mangaTitle ». '
                'Sélectionnez le bon manga pour l’enregistrer.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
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
                      final candidate = scored.candidate;
                      final percent = scored.scorePercent;
                      final badgeColor = percent >= 70
                          ? (themeExt?.success ?? colorScheme.primary)
                          : (themeExt?.warning ?? colorScheme.secondary);
                      return Material(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          key: ValueKey('candidate-item-$index'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onCandidateSelected(candidate),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 56),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          candidate.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          children: [
                                            _MiniPill(
                                              label: _sourceLabel(
                                                candidate.sourceId,
                                              ),
                                              background: colorScheme
                                                  .primaryContainer
                                                  .withValues(alpha: 0.25),
                                              foreground: colorScheme.primary,
                                            ),
                                            _MiniPill(
                                              label:
                                                  candidate.language ==
                                                      MangaLanguage.vf
                                                  ? 'VF'
                                                  : 'VA',
                                              background: colorScheme
                                                  .surfaceContainerHighest,
                                              foreground:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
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

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }
}

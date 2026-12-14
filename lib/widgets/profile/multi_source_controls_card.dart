import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';

class MultiSourceControlsCard extends StatelessWidget {
  const MultiSourceControlsCard({super.key, required this.provider});

  final MangaSourceProvider provider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sources = provider.managedSources;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Langue par défaut des scans',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SegmentedButton<MangaLanguage>(
              key: const ValueKey('profile-global-language-segmented'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment<MangaLanguage>(
                  value: MangaLanguage.vf,
                  label: Text('VF'),
                ),
                ButtonSegment<MangaLanguage>(
                  value: MangaLanguage.va,
                  label: Text('VA'),
                ),
              ],
              selected: {provider.preferredLanguage},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  provider.setPreferredLanguage(selection.first);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Sources actives & priorité',
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        for (final source in sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              source.displayName,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (source.priorityOrder == 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Prioritaire',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          source.baseUri.host,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (source.sourceId == KumoDatabase.mangadexSourceId)
                    IconButton(
                      key: const ValueKey('mangadex-test-button'),
                      tooltip: 'Tester MangaDex',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: provider.isBusy
                          ? null
                          : () => provider.testSourceById(source.sourceId),
                      icon: const Icon(Icons.network_check),
                    ),
                  if (source.priorityOrder != 0 && source.isEnabled)
                    TextButton(
                      key: ValueKey('set-primary-${source.sourceId}'),
                      onPressed: provider.isBusy
                          ? null
                          : () => provider.setPrimarySource(source.sourceId),
                      child: const Text('Prioriser'),
                    ),
                  Switch(
                    key: ValueKey('toggle-source-${source.sourceId}'),
                    value: source.isEnabled,
                    onChanged: provider.isBusy
                        ? null
                        : (val) =>
                              provider.setSourceEnabled(source.sourceId, val),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

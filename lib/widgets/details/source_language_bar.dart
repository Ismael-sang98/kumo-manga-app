import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/manga_sama_provider.dart';

class SourceLanguageBar extends StatelessWidget {
  const SourceLanguageBar({
    super.key,
    required this.activeSourceId,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onFixMatch,
    this.availableSourceIds = const <String>[
      KumoDatabase.animeSamaSourceId,
      KumoDatabase.mangadexSourceId,
    ],
    this.onSourceChanged,
    this.matchedTitle,
  });

  final String activeSourceId;
  final MangaLanguage selectedLanguage;
  final ValueChanged<MangaLanguage> onLanguageChanged;
  final VoidCallback onFixMatch;
  final List<String> availableSourceIds;
  final ValueChanged<String>? onSourceChanged;
  final String? matchedTitle;

  String _sourceLabel(String sourceId) => switch (sourceId) {
    KumoDatabase.animeSamaSourceId => 'Anime-Sama',
    KumoDatabase.mangadexSourceId => 'MangaDex',
    _ => sourceId,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dns_outlined, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              if (availableSourceIds.length > 1 && onSourceChanged != null)
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('source-selector-dropdown'),
                    value: availableSourceIds.contains(activeSourceId)
                        ? activeSourceId
                        : availableSourceIds.first,
                    isDense: true,
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    items: availableSourceIds
                        .map(
                          (id) => DropdownMenuItem<String>(
                            value: id,
                            child: Text(_sourceLabel(id)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null && value != activeSourceId) {
                        onSourceChanged!(value);
                      }
                    },
                  ),
                )
              else
                Text(
                  _sourceLabel(activeSourceId),
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const Spacer(),
              SegmentedButton<MangaLanguage>(
                key: const ValueKey('source-language-segmented'),
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const WidgetStatePropertyAll(Size(48, 36)),
                ),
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
                selected: {selectedLanguage},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    onLanguageChanged(selection.first);
                  }
                },
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const ValueKey('fix-source-match-button'),
                tooltip: 'Corriger la correspondance',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.tune_rounded, color: colorScheme.primary),
                onPressed: onFixMatch,
              ),
            ],
          ),
          if (matchedTitle != null && matchedTitle!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Associé à : $matchedTitle',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

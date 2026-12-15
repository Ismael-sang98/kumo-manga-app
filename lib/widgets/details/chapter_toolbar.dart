import 'package:flutter/material.dart';
import 'package:manga_app/domain/services/chapter_batch_selector.dart';
import 'package:manga_app/widgets/details/chapter_jump_field.dart';

/// Barre d'outils de la liste de chapitres (séries longues) : compteur, tri,
/// filtres rapides *Tous / Non lus / Téléchargés*, saut par numéro et
/// téléchargement par lot intelligent.
class ChapterToolbar extends StatelessWidget {
  const ChapterToolbar({
    super.key,
    required this.visibleCount,
    required this.totalCount,
    required this.isAscending,
    required this.onToggleSort,
    required this.filter,
    required this.onFilterChanged,
    required this.onJump,
    this.onBatchDownload,
  });

  final int visibleCount;
  final int totalCount;
  final bool isAscending;
  final VoidCallback onToggleSort;
  final ChapterListFilter filter;
  final ValueChanged<ChapterListFilter> onFilterChanged;
  final ValueChanged<String> onJump;

  /// `null` si les téléchargements ne sont pas disponibles (web).
  final ValueChanged<ChapterBatchMode>? onBatchDownload;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final countLabel = visibleCount == totalCount
        ? '$totalCount chapitres'
        : '$visibleCount / $totalCount chapitres';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                countLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (onBatchDownload != null)
              PopupMenuButton<ChapterBatchMode>(
                tooltip: 'Télécharger un lot de chapitres',
                icon: const Icon(Icons.download_for_offline_outlined),
                onSelected: onBatchDownload,
                itemBuilder: (_) => [
                  for (final mode in ChapterBatchMode.values)
                    PopupMenuItem<ChapterBatchMode>(
                      value: mode,
                      child: Text(mode.label),
                    ),
                ],
              ),
            TextButton.icon(
              onPressed: onToggleSort,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: Icon(
                isAscending ? Icons.arrow_downward : Icons.arrow_upward,
                size: 18,
              ),
              label: Text(isAscending ? 'Croissant' : 'Décroissant'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<ChapterListFilter>(
          showSelectedIcon: false,
          segments: [
            for (final value in ChapterListFilter.values)
              ButtonSegment<ChapterListFilter>(
                value: value,
                label: Text(value.label),
              ),
          ],
          selected: {filter},
          onSelectionChanged: (selection) => onFilterChanged(selection.first),
        ),
        const SizedBox(height: 12),
        ChapterJumpField(onJump: onJump),
      ],
    );
  }
}

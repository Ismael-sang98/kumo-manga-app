import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/reader_settings.dart';

/// Choix du sens de lecture : RTL (Manga), LTR (Comic), Vertical (Webtoon).
class ReadingDirectionChips extends StatelessWidget {
  const ReadingDirectionChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReadingDirection selected;
  final ValueChanged<ReadingDirection> onSelected;

  static const _labels = <ReadingDirection, String>{
    ReadingDirection.rtl: 'Droite à gauche (Manga)',
    ReadingDirection.ltr: 'Gauche à droite (Comic)',
    ReadingDirection.webtoon: 'Vertical (Webtoon)',
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in _labels.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: selected == entry.key,
            onSelected: (value) {
              if (value) onSelected(entry.key);
            },
          ),
      ],
    );
  }
}

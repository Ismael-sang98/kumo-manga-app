import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';

/// Curseur *Score minimum* (`0` = tous, pas de `10`, borne `90`).
class MinScoreSlider extends StatelessWidget {
  const MinScoreSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final current = value ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Score minimum',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                current == 0 ? 'Tous' : '★ $current+',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Slider(
            value: current.toDouble(),
            max: catalogueMinScoreMax.toDouble(),
            divisions: catalogueMinScoreMax ~/ 10,
            label: current == 0 ? 'Tous' : '$current+',
            semanticFormatterCallback: (v) =>
                v == 0 ? 'Tous les scores' : 'Score minimum ${v.round()}',
            onChanged: (v) => onChanged(v == 0 ? null : v.round()),
          ),
        ],
      ),
    );
  }
}

/// Sélecteur *Année de début* (`null` = toutes).
class StartYearSelector extends StatelessWidget {
  const StartYearSelector({
    super.key,
    required this.value,
    required this.onChanged,
    required this.currentYear,
  });

  static const int oldestYear = 1980;

  final int? value;
  final ValueChanged<int?> onChanged;
  final int currentYear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Année de début',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DropdownButton<int?>(
            value: value,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(12),
            menuMaxHeight: 320,
            items: [
              const DropdownMenuItem<int?>(child: Text('Toutes')),
              for (var year = currentYear; year >= oldestYear; year--)
                DropdownMenuItem<int?>(value: year, child: Text('$year')),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

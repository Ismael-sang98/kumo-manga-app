import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';

/// Puces des filtres actifs, chacune supprimable d'un tap (`InputChip`).
class CatalogueActiveFiltersBar extends StatelessWidget {
  const CatalogueActiveFiltersBar({
    super.key,
    required this.filters,
    required this.onChanged,
  });

  final CatalogueFilterOptions filters;
  final ValueChanged<CatalogueFilterOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, CatalogueFilterOptions)>[
      if (filters.sort != CatalogueSort.trending)
        (filters.sort.label, filters.copyWith(sort: CatalogueSort.trending)),
      if (filters.status != null)
        (filters.status!.label, filters.copyWith(clearStatus: true)),
      if (filters.origin != null)
        (filters.origin!.label, filters.copyWith(clearOrigin: true)),
      for (final genre in filters.genres.toList()..sort())
        (
          genreLabelFr(genre),
          filters.copyWith(genres: {...filters.genres}..remove(genre)),
        ),
      if (filters.minScore != null)
        ('★ ${filters.minScore}+', filters.copyWith(clearMinScore: true)),
      if (filters.startYear != null)
        ('${filters.startYear}', filters.copyWith(clearStartYear: true)),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (label, without) = chips[index];
          return Center(
            child: InputChip(
              label: Text(label),
              onDeleted: () => onChanged(without),
              deleteButtonTooltipMessage: 'Retirer le filtre $label',
            ),
          );
        },
      ),
    );
  }
}

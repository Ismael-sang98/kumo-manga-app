import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/widgets/catalogue/catalogue_filter_controls.dart';
import 'package:manga_app/widgets/shared/filter_sheet_scaffold.dart';

/// Panneau de filtres multi-critères du Catalogue (`M-08`).
class CatalogueFilterSheet extends StatefulWidget {
  const CatalogueFilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
    this.currentYear,
  });

  final CatalogueFilterOptions initialFilters;
  final ValueChanged<CatalogueFilterOptions> onApply;

  /// Injecté en test ; par défaut l'année courante.
  final int? currentYear;

  @override
  State<CatalogueFilterSheet> createState() => _CatalogueFilterSheetState();
}

class _CatalogueFilterSheetState extends State<CatalogueFilterSheet> {
  late CatalogueFilterOptions _draft = widget.initialFilters;

  void _update(CatalogueFilterOptions next) => setState(() => _draft = next);

  void _toggleGenre(String genre) {
    final next = Set<String>.of(_draft.genres);
    if (!next.remove(genre)) next.add(genre);
    _update(_draft.copyWith(genres: next));
  }

  @override
  Widget build(BuildContext context) {
    final canReset =
        _draft.hasActiveFilters || _draft.sort != CatalogueSort.trending;
    return FilterSheetScaffold(
      title: 'Filtres du catalogue',
      onReset: canReset ? () => _update(_draft.cleared()) : null,
      onApply: () {
        widget.onApply(_draft);
        Navigator.of(context).pop();
      },
      children: [
        FilterSection(
          title: 'Trier par',
          chips: [
            for (final sort in CatalogueSort.values)
              ChoiceChip(
                label: Text(sort.label),
                selected: _draft.sort == sort,
                onSelected: (_) => _update(_draft.copyWith(sort: sort)),
              ),
          ],
        ),
        FilterSection(
          title: 'Statut',
          chips: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: _draft.status == null,
              onSelected: (_) => _update(_draft.copyWith(clearStatus: true)),
            ),
            for (final status in CatalogueStatus.values)
              ChoiceChip(
                label: Text(status.label),
                selected: _draft.status == status,
                onSelected: (_) => _update(_draft.copyWith(status: status)),
              ),
          ],
        ),
        FilterSection(
          title: 'Format & origine',
          chips: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: _draft.origin == null,
              onSelected: (_) => _update(_draft.copyWith(clearOrigin: true)),
            ),
            for (final origin in CatalogueOrigin.values)
              ChoiceChip(
                label: Text(origin.label),
                selected: _draft.origin == origin,
                onSelected: (_) => _update(_draft.copyWith(origin: origin)),
              ),
          ],
        ),
        FilterSection(
          title: 'Genres',
          chips: [
            for (final entry in catalogueGenresFr.entries)
              FilterChip(
                label: Text(entry.value),
                selected: _draft.genres.contains(entry.key),
                onSelected: (_) => _toggleGenre(entry.key),
              ),
          ],
        ),
        MinScoreSlider(
          value: _draft.minScore,
          onChanged: (score) => _update(
            score == null
                ? _draft.copyWith(clearMinScore: true)
                : _draft.copyWith(minScore: score),
          ),
        ),
        StartYearSelector(
          value: _draft.startYear,
          currentYear: widget.currentYear ?? DateTime.now().year,
          onChanged: (year) => _update(
            year == null
                ? _draft.copyWith(clearStartYear: true)
                : _draft.copyWith(startYear: year),
          ),
        ),
      ],
    );
  }
}

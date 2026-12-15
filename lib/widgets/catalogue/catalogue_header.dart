import 'package:flutter/material.dart';
import 'package:manga_app/providers/catalogue_provider.dart';
import 'package:manga_app/widgets/catalogue/catalogue_active_filters_bar.dart';
import 'package:manga_app/widgets/explore/explore_search_bar.dart';
import 'package:provider/provider.dart';

/// En-tête du Catalogue : recherche debounced, *Filtres* (badge du nombre de
/// filtres actifs), *Surprends-moi* et puces des filtres actifs.
class CatalogueHeader extends StatelessWidget {
  const CatalogueHeader({
    super.key,
    required this.searchController,
    required this.onOpenFilters,
    required this.onSurprise,
  });

  final TextEditingController searchController;
  final VoidCallback onOpenFilters;
  final VoidCallback onSurprise;

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final filters = catalogue.filters;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ExploreSearchBar(
            controller: searchController,
            onChanged: catalogue.setQuery,
            onSubmitted: (text) =>
                catalogue.applyFilters(filters.copyWith(searchQuery: text)),
            onClear: () {
              searchController.clear();
              catalogue.applyFilters(filters.copyWith(searchQuery: ''));
            },
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenFilters,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: BorderSide(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  icon: Badge.count(
                    count: filters.activeFilterCount,
                    isLabelVisible: filters.hasActiveFilters,
                    child: const Icon(Icons.tune_rounded, size: 20),
                  ),
                  label: const Text('Filtres'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: catalogue.isSurprising ? null : onSurprise,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: catalogue.isSurprising
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.casino_outlined, size: 20),
                  label: const Text('Surprends-moi'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        CatalogueActiveFiltersBar(
          filters: filters,
          onChanged: catalogue.applyFilters,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

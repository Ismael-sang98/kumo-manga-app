import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/catalogue_provider.dart';
import 'package:manga_app/widgets/app_manga_card.dart';
import 'package:manga_app/widgets/explore/offline_state_card.dart';
import 'package:manga_app/widgets/library/library_empty_state.dart';
import 'package:provider/provider.dart';

/// Grille dense infinie du Catalogue (`2..6` colonnes) et ses états.
class CatalogueGrid extends StatelessWidget {
  const CatalogueGrid({
    super.key,
    required this.onOpenManga,
    required this.onPreview,
  });

  final void Function(AnilistManga manga, String heroTag) onOpenManga;
  final void Function(AnilistManga manga, String heroTag) onPreview;

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final items = catalogue.items;

    if (catalogue.isLoading && items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (catalogue.errorMessage != null && items.isEmpty) {
      return SliverToBoxAdapter(
        child: OfflineStateCard(
          onRetry: catalogue.refresh,
          errorMessage: catalogue.errorMessage,
          compact: true,
        ),
      );
    }
    if (items.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: LibraryEmptyState(
          title: 'Aucun manga ne correspond',
          subtitle: catalogue.filters.hasActiveFilters
              ? 'Retirez un filtre ou changez de recherche.'
              : 'Essayez un autre titre.',
          icon: Icons.search_off,
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.crossAxisExtent;
              final columns = (width / 120).floor().clamp(2, 6);
              final cardWidth = (width - 12 * (columns - 1)) / columns;
              // Couverture 2:3 + espace + titre 2 lignes.
              final ratio = cardWidth / (cardWidth * 1.5 + 44);
              return SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: ratio,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final manga = items[index];
                  final heroTag = 'catalogue_${manga.id}';
                  return AppMangaCard(
                    manga: manga,
                    heroTag: heroTag,
                    onTap: () => onOpenManga(manga, heroTag),
                    onLongPress: () => onPreview(manga, heroTag),
                  );
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(child: _GridFooter(catalogue: catalogue)),
      ],
    );
  }
}

class _GridFooter extends StatelessWidget {
  const _GridFooter({required this.catalogue});

  final CatalogueProvider catalogue;

  @override
  Widget build(BuildContext context) {
    if (catalogue.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!catalogue.hasMore) return const SizedBox(height: 24);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: TextButton.icon(
          onPressed: catalogue.loadMore,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.expand_more),
          label: const Text('Charger plus'),
        ),
      ),
    );
  }
}

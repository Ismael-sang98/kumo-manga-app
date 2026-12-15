import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/catalogue_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/widgets/catalogue/catalogue_filter_sheet.dart';
import 'package:manga_app/widgets/catalogue/catalogue_grid.dart';
import 'package:manga_app/widgets/catalogue/catalogue_header.dart';
import 'package:manga_app/widgets/catalogue/quick_preview_sheet.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:manga_app/widgets/shared/profile_avatar_button.dart';
import 'package:provider/provider.dart';

/// Onglet *Catalogue* (`S-02`) : recherche debounced, filtres multi-critères,
/// *Surprends-moi*, grille dense infinie et aperçu rapide au maintien.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.catalogueFetcher});

  /// Source des résultats ; par défaut `AnilistProvider.searchManga`.
  final CatalogueFetcher? catalogueFetcher;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  late final CatalogueProvider _catalogue;

  @override
  void initState() {
    super.initState();
    final anilist = context.read<AnilistProvider>();
    final library = context.read<LibraryProvider>();
    _catalogue = CatalogueProvider(
      fetcher:
          widget.catalogueFetcher ??
          (filters, page) => anilist.searchManga(filters: filters, page: page),
      excludedIds: () => <int>{
        for (final manga in library.favoriteMangas) manga.id,
        for (final manga in library.recentlyReadMangas) manga.id,
        for (final manga in anilist.followedMangas) manga.id,
      },
    );
    _catalogue.refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _catalogue.dispose();
    super.dispose();
  }

  void _openDetails(AnilistManga manga, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
      ),
    );
  }

  void _preview(AnilistManga manga, String heroTag) {
    QuickPreviewSheet.show(
      context,
      manga: manga,
      onOpenDetails: () => _openDetails(manga, heroTag),
    );
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => GlassSurface(
        borderTopOnly: true,
        borderRadius: 20,
        child: CatalogueFilterSheet(
          initialFilters: _catalogue.filters,
          onApply: _catalogue.applyFilters,
        ),
      ),
    );
  }

  Future<void> _surprise() async {
    final manga = await _catalogue.surprise();
    if (!mounted) return;
    if (manga == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Aucune surprise trouvée. Réessayez dans un instant.'),
        ),
      );
      return;
    }
    _openDetails(manga, 'surprise_${manga.id}');
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis == Axis.vertical &&
        metrics.pixels >= metrics.maxScrollExtent - 400) {
      _catalogue.loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CatalogueProvider>.value(
      value: _catalogue,
      child: Scaffold(
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RefreshIndicator(
            onRefresh: _catalogue.refresh,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverAppBar(
                  floating: true,
                  snap: true,
                  centerTitle: false,
                  title: Text('Catalogue'),
                  actions: [ProfileAvatarButton(), SizedBox(width: 8)],
                ),
                SliverToBoxAdapter(
                  child: CatalogueHeader(
                    searchController: _searchController,
                    onOpenFilters: _openFilters,
                    onSurprise: _surprise,
                  ),
                ),
                CatalogueGrid(onOpenManga: _openDetails, onPreview: _preview),
                const SliverToBoxAdapter(child: SizedBox(height: 112)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/models/library_entry.dart';
import 'package:manga_app/models/library_filter_options.dart';
import 'package:manga_app/widgets/library/library_filter_sheet.dart';
import 'package:manga_app/widgets/library/manga_library_card.dart';
import 'package:manga_app/widgets/library/manga_library_list_tile.dart';
import 'package:manga_app/widgets/library/library_empty_state.dart';

enum LibrarySortBy {
  lastRead('Dernière lecture'),
  lastUpdated('Dernière mise à jour'),
  alphabeticalAsc('Titre A-Z'),
  alphabeticalDesc('Titre Z-A'),
  progress('Progression'),
  score('Score'),
  dateAdded('Date d\'ajout'),
  downloadSize('Taille téléchargée');

  final String label;
  const LibrarySortBy(this.label);
}

enum MainLibraryTab {
  anilist('AniList'),
  favorites('Favoris locaux'),
  downloaded('Téléchargés');

  final String label;
  const MainLibraryTab(this.label);
}

enum AniListStatusCategory {
  all('Tous', null),
  current('En cours', 'CURRENT'),
  repeating('Relecture', 'REPEATING'),
  planning('À lire', 'PLANNING'),
  paused('En pause', 'PAUSED'),
  completed('Terminés', 'COMPLETED'),
  dropped('Abandonnés', 'DROPPED');

  final String label;
  final String? apiValue;
  const AniListStatusCategory(this.label, this.apiValue);
}

class LibraryScreen extends StatefulWidget {
  final LibraryFilterOptions? initialFilters;
  final MainLibraryTab? initialTab;

  const LibraryScreen({super.key, this.initialFilters, this.initialTab});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AniListStatusCategory _selectedAniListStatus = AniListStatusCategory.all;
  LibrarySortBy _sortBy = LibrarySortBy.lastUpdated;
  bool _isGridView = true;
  LibraryFilterOptions _filters = const LibraryFilterOptions();
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialFilters != null) {
      _filters = widget.initialFilters!;
    }
    _tabController = TabController(
      initialIndex: widget.initialTab?.index ?? 0,
      length: MainLibraryTab.values.length,
      vsync: this,
    );
    _tabController.addListener(_onTabChanged);
    _searchController.addListener(() {
      setState(() {
        _filters = _filters.copyWith(searchQuery: _searchController.text);
      });
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      setState(() {});
    }
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) {
        return GlassSurface(
          borderTopOnly: true,
          borderRadius: 16.0,
          child: LibraryFilterSheet(
            currentFilters: _filters,
            onFiltersChanged: (newFilters) {
              setState(() {
                _filters = newFilters;
              });
            },
          ),
        );
      },
    );
  }

  void _showContextMenu(BuildContext context, LibraryEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) {
        return GlassSurface(
          borderTopOnly: true,
          borderRadius: 16.0,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('Détails du manga'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      '/library/manga/${entry.manga.id}',
                    );
                  },
                ),
                ListTile(
                  leading: Icon(
                    entry.isLocalFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: entry.isLocalFavorite ? Colors.pinkAccent : null,
                  ),
                  title: Text(
                    entry.isLocalFavorite
                        ? 'Retirer des favoris'
                        : 'Ajouter aux favoris',
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    final lib = context.read<LibraryProvider>();
                    lib.toggleFavorite(entry.manga);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          entry.isLocalFavorite
                              ? 'Retiré des favoris locaux'
                              : 'Ajouté aux favoris locaux',
                        ),
                      ),
                    );
                  },
                ),
                if (entry.hasDownloads)
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text(
                      'Supprimer les téléchargements',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<LibraryEntry> _buildUnifiedLibrary(
    LibraryProvider library,
    AnilistProvider anilist,
  ) {
    final Map<int, LibraryEntry> entries = {};

    // 1. Favoris locaux
    for (final manga in library.favoriteMangas) {
      entries[manga.id] = LibraryEntry(
        manga: manga,
        isLocalFavorite: true,
        isAnilistFollowed: false,
        hasDownloads: false,
      );
    }

    // 2. Téléchargements
    for (final manga in library.downloadedMangas) {
      if (entries.containsKey(manga.id)) {
        final existing = entries[manga.id]!;
        entries[manga.id] = LibraryEntry(
          manga: manga,
          isLocalFavorite: existing.isLocalFavorite,
          isAnilistFollowed: existing.isAnilistFollowed,
          hasDownloads: true,
        );
      } else {
        entries[manga.id] = LibraryEntry(
          manga: manga,
          isLocalFavorite: false,
          isAnilistFollowed: false,
          hasDownloads: true,
        );
      }
    }

    // 3. AniList
    for (final manga in anilist.followedMangas) {
      final anilistEntry = anilist.mediaListEntryFor(manga.id);
      if (entries.containsKey(manga.id)) {
        final existing = entries[manga.id]!;
        entries[manga.id] = LibraryEntry(
          manga: manga,
          isLocalFavorite: existing.isLocalFavorite,
          isAnilistFollowed: true,
          hasDownloads: existing.hasDownloads,
          anilistStatus: anilistEntry?.status.apiValue,
          anilistProgress: anilistEntry?.progress,
        );
      } else {
        entries[manga.id] = LibraryEntry(
          manga: manga,
          isLocalFavorite: false,
          isAnilistFollowed: true,
          hasDownloads: false,
          anilistStatus: anilistEntry?.status.apiValue,
          anilistProgress: anilistEntry?.progress,
        );
      }
    }

    final list = entries.values.toList();

    // 4. Add local progress
    for (var i = 0; i < list.length; i++) {
      final entry = list[i];
      final localProg = library.getLastReadChapterLabel(
        entry.manga.id.toString(),
      );
      if (localProg != null) {
        list[i] = LibraryEntry(
          manga: entry.manga,
          isLocalFavorite: entry.isLocalFavorite,
          isAnilistFollowed: entry.isAnilistFollowed,
          hasDownloads: entry.hasDownloads,
          anilistStatus: entry.anilistStatus,
          anilistProgress: entry.anilistProgress,
          localProgressLabel: localProg,
        );
      }
    }

    return list;
  }

  List<LibraryEntry> _filterAndSort(
    List<LibraryEntry> list,
    MainLibraryTab currentTab,
  ) {
    var filtered = list;

    // 1. Filtrer par onglet principal
    if (currentTab == MainLibraryTab.anilist) {
      filtered = filtered.where((entry) => entry.isAnilistFollowed).toList();
      if (_selectedAniListStatus.apiValue != null) {
        filtered = filtered
            .where(
              (entry) => entry.matchesStatus(_selectedAniListStatus.apiValue),
            )
            .toList();
      }
    } else if (currentTab == MainLibraryTab.favorites) {
      filtered = filtered.where((entry) => entry.isLocalFavorite).toList();
    } else if (currentTab == MainLibraryTab.downloaded) {
      filtered = filtered.where((entry) => entry.hasDownloads).toList();
    }

    // 2. Filtrer par recherche
    if (_filters.searchQuery.isNotEmpty) {
      filtered = filtered
          .where((entry) => entry.matchesSearch(_filters.searchQuery))
          .toList();
    }

    // 3. Trier
    filtered.sort((a, b) {
      switch (_sortBy) {
        case LibrarySortBy.alphabeticalAsc:
          return a.manga.titleRomaji.compareTo(b.manga.titleRomaji);
        case LibrarySortBy.alphabeticalDesc:
          return b.manga.titleRomaji.compareTo(a.manga.titleRomaji);
        case LibrarySortBy.score:
          return (b.manga.averageScore ?? 0).compareTo(
            a.manga.averageScore ?? 0,
          );
        case LibrarySortBy.progress:
          final aProg =
              double.tryParse(a.localProgressLabel ?? '') ??
              a.anilistProgress?.toDouble() ??
              -1;
          final bProg =
              double.tryParse(b.localProgressLabel ?? '') ??
              b.anilistProgress?.toDouble() ??
              -1;
          return bProg.compareTo(aProg);
        case LibrarySortBy.lastRead:
          // Simulate last read sorting for now
          final aRead = double.tryParse(a.localProgressLabel ?? '') ?? -1;
          final bRead = double.tryParse(b.localProgressLabel ?? '') ?? -1;
          return bRead.compareTo(aRead);
        case LibrarySortBy.lastUpdated:
        case LibrarySortBy.dateAdded:
        case LibrarySortBy.downloadSize:
          // Keep stability if logic is missing
          return a.manga.id.compareTo(b.manga.id);
      }
    });

    return filtered;
  }

  Widget _buildEmptyState(
    BuildContext context,
    bool isLibraryEmpty,
    MainLibraryTab currentTab,
  ) {
    if (_filters.searchQuery.isNotEmpty) {
      return const LibraryEmptyState(
        title: 'Aucun résultat',
        subtitle: 'Vérifiez l\'orthographe ou modifiez votre recherche.',
        icon: Icons.search_off,
      );
    }

    if (currentTab == MainLibraryTab.anilist) {
      return const LibraryEmptyState(
        title: 'Aucun manga AniList',
        subtitle: 'Connectez-vous ou modifiez le filtre de statut.',
        icon: Icons.cloud_off,
      );
    } else if (currentTab == MainLibraryTab.favorites) {
      return const LibraryEmptyState(
        title: 'Aucun favori local',
        subtitle: 'Ajoutez des mangas en favoris pour les retrouver ici.',
        icon: Icons.favorite_border,
      );
    } else {
      return const LibraryEmptyState(
        title: 'Aucun téléchargement',
        subtitle: 'Téléchargez des chapitres pour les lire hors connexion.',
        icon: Icons.download_done,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<LibraryProvider>(
      builder: (context, library, child) {
        if (!library.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }

        final anilist = context.watch<AnilistProvider>();
        final unifiedList = _buildUnifiedLibrary(library, anilist);
        final currentTab = MainLibraryTab.values[_tabController.index];
        final mangas = _filterAndSort(unifiedList, currentTab);

        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  forceElevated: innerBoxIsScrolled,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  surfaceTintColor: Colors.transparent,
                  title: _isSearchExpanded
                      ? TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Rechercher un manga...',
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(fontSize: 16),
                        )
                      : const Text('Bibliothèque'),
                  actions: [
                    IconButton(
                      icon: Icon(
                        _isSearchExpanded ? Icons.close : Icons.search,
                      ),
                      tooltip: 'Rechercher',
                      onPressed: () {
                        setState(() {
                          if (_isSearchExpanded) {
                            _isSearchExpanded = false;
                            _searchController.clear();
                          } else {
                            _isSearchExpanded = true;
                          }
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      tooltip: 'Filtres avancés',
                      onPressed: _openFilters,
                    ),
                    PopupMenuButton<LibrarySortBy>(
                      icon: const Icon(Icons.sort),
                      tooltip: 'Trier',
                      initialValue: _sortBy,
                      onSelected: (value) => setState(() => _sortBy = value),
                      itemBuilder: (context) => LibrarySortBy.values
                          .map(
                            (sort) => PopupMenuItem(
                              value: sort,
                              child: Text(sort.label),
                            ),
                          )
                          .toList(),
                    ),
                    IconButton(
                      icon: Icon(
                        _isGridView ? Icons.view_list : Icons.grid_view,
                      ),
                      tooltip: 'Changer de vue',
                      onPressed: () {
                        setState(() {
                          _isGridView = !_isGridView;
                        });
                      },
                    ),
                  ],
                  floating: true,
                  pinned: true,
                  bottom: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabs: MainLibraryTab.values.map((cat) {
                      int count = 0;
                      if (cat == MainLibraryTab.anilist) {
                        count = unifiedList
                            .where((e) => e.isAnilistFollowed)
                            .length;
                      } else if (cat == MainLibraryTab.favorites) {
                        count = unifiedList
                            .where((e) => e.isLocalFavorite)
                            .length;
                      } else if (cat == MainLibraryTab.downloaded) {
                        count = unifiedList.where((e) => e.hasDownloads).length;
                      }
                      return Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(cat.label),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                count.toString(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ];
            },
            body: Column(
              children: [
                if (currentTab == MainLibraryTab.anilist)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: AniListStatusCategory.values.map((status) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(status.label),
                            selected: _selectedAniListStatus == status,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedAniListStatus = status;
                                });
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                Expanded(
                  child: mangas.isEmpty
                      ? _buildEmptyState(
                          context,
                          unifiedList.isEmpty,
                          currentTab,
                        )
                      : _isGridView
                      ? LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = (constraints.maxWidth / 120)
                                .floor()
                                .clamp(2, 6);
                            return GridView.builder(
                              key: PageStorageKey(
                                'library_grid_${currentTab.name}',
                              ),
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 16,
                                bottom: 100,
                                top: 16,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    childAspectRatio: 0.6,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 16,
                                  ),
                              itemCount: mangas.length,
                              itemBuilder: (context, index) {
                                return MangaLibraryCard(
                                  entry: mangas[index],
                                  showAnilistBadge:
                                      currentTab != MainLibraryTab.anilist,
                                  onLongPress: () =>
                                      _showContextMenu(context, mangas[index]),
                                );
                              },
                            );
                          },
                        )
                      : ListView.builder(
                          key: PageStorageKey(
                            'library_list_${currentTab.name}',
                          ),
                          padding: const EdgeInsets.only(bottom: 100),
                          itemCount: mangas.length,
                          itemBuilder: (context, index) {
                            return MangaLibraryListTile(
                              entry: mangas[index],
                              showAnilistBadge:
                                  currentTab != MainLibraryTab.anilist,
                              onLongPress: () =>
                                  _showContextMenu(context, mangas[index]),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

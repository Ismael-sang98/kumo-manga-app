import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/screens/library_screen.dart';
import 'package:manga_app/screens/profile_screen.dart';
import 'package:manga_app/utils/app_errors.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:manga_app/screens/manga_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/widgets/app_manga_card.dart';
import 'package:manga_app/theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounceTimer;

  List<AnilistManga> _searchResults = [];
  List<AnilistManga> _trendingManga = [];
  List<AnilistManga> _popularManga = [];

  bool _isLoadingSearch = false;
  bool _isLoadingMore = false;
  bool _isLoadingInitial = true;
  String? _errorMessage;
  bool _hasConnectionError = false;
  bool _isSearching = false;
  bool _hasMoreResults = false;

  bool _hasMoreTrending = true;
  bool _hasMorePopular = true;
  int _searchGeneration = 0;
  int _currentSearchPage = 1;
  String? _lastQuery;
  String? _lastGenre;

  String? _selectedGenre;
  final List<String> _genres = [
    'Action',
    'Adventure',
    'Comedy',
    'Drama',
    'Fantasy',
    'Horror',
    'Mystery',
    'Psychological',
    'Romance',
    'Sci-Fi',
    'Slice of Life',
    'Sports',
    'Supernatural',
    'Thriller',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isSearching && !_isLoadingMore && _hasMoreResults) {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMoreResults();
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    if (value.isEmpty && _selectedGenre == null) {
      setState(() => _isSearching = false);
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) _performSearch();
    });
  }

  Future<void> _loadInitialData() async {
    if (mounted) {
      setState(() {
        _isLoadingInitial = true;
        _errorMessage = null;
        _hasConnectionError = false;
      });
    }
    try {
      final provider = context.read<AnilistProvider>();
      final results = await Future.wait<PagedMangaResult>([
        provider.getTrendingManga(),
        provider.getPopularManga(),
      ]);
      if (mounted) {
        setState(() {
          _trendingManga = results[0].items;
          _popularManga = results[1].items;
          _hasMoreTrending = results[0].hasNextPage;
          _hasMorePopular = results[1].hasNextPage;
          _errorMessage = null;
          _hasConnectionError = false;
          _isLoadingInitial = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          final appError = ErrorHandler.handle(e);
          _errorMessage = appError.userMessage;
          _hasConnectionError =
              appError.type == ErrorType.noConnection ||
              appError.type == ErrorType.timeout ||
              appError.type == ErrorType.serverUnreachable;
          _isLoadingInitial = false;
        });
      }
    }
  }

  void _appendUnique(List<AnilistManga> target, List<AnilistManga> additions) {
    final existingIds = target.map((manga) => manga.id).toSet();
    target.addAll(additions.where((manga) => existingIds.add(manga.id)));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<bool> _performSearch({bool reset = true}) async {
    final query = _searchController.text;

    if (query.trim().isEmpty && _selectedGenre == null) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _errorMessage = null;
        _hasConnectionError = false;
      });
      return true;
    }

    if (reset) {
      _searchGeneration++;
      setState(() {
        _isLoadingSearch = true;
        _errorMessage = null;
        _hasConnectionError = false;
        _searchResults = [];
        _isSearching = true;
        _currentSearchPage = 1;
        _hasMoreResults = false;
        _lastQuery = query.trim().isEmpty ? null : query.trim();
        _lastGenre = _selectedGenre;
      });
    }

    final generation = _searchGeneration;
    final requestedPage = _currentSearchPage;
    final requestedQuery = _lastQuery;
    final requestedGenre = _lastGenre;

    try {
      final results = await context.read<AnilistProvider>().searchManga(
        search: requestedQuery,
        genre: requestedGenre,
        page: requestedPage,
      );
      if (mounted && generation == _searchGeneration) {
        setState(() {
          _appendUnique(_searchResults, results.items);
          _hasMoreResults = results.hasNextPage;
          if (_searchResults.isEmpty) {
            _errorMessage = 'Aucun manga trouvé.';
            _hasConnectionError = false;
          }
        });
      }
      return generation == _searchGeneration;
    } catch (e) {
      if (mounted && generation == _searchGeneration) {
        setState(() {
          final appError = ErrorHandler.handle(e);
          _errorMessage = appError.userMessage;
          _hasConnectionError =
              appError.type == ErrorType.noConnection ||
              appError.type == ErrorType.timeout ||
              appError.type == ErrorType.serverUnreachable;
        });
      }
      return false;
    } finally {
      if (mounted && generation == _searchGeneration) {
        setState(() {
          _isLoadingSearch = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _loadMoreResults() async {
    if (_isLoadingMore || !_hasMoreResults) return;
    setState(() {
      _isLoadingMore = true;
      _currentSearchPage++;
    });
    final success = await _performSearch(reset: false);
    if (!success && mounted) {
      setState(() => _currentSearchPage--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Kumo'),
        centerTitle: false,
        flexibleSpace: Builder(
          builder: (context) {
            final ext = Theme.of(context).extension<AppThemeExtension>();
            final sigma = ext?.blurNormal ?? 14.0;
            return ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: Container(
                  color: colorScheme.surface.withValues(alpha: 0.6),
                ),
              ),
            );
          },
        ),
        actions: [
          Consumer<AnilistProvider>(
            builder: (context, anilist, child) {
              final avatarUrl = anilist.currentUser?.avatarUrl;
              return IconButton(
                icon: avatarUrl != null
                    ? CircleAvatar(
                        backgroundImage: NetworkImage(avatarUrl),
                        radius: 16,
                      )
                    : const Icon(Icons.person),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Input
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer.withValues(
                        alpha: 0.6,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (_) => _performSearch(),
                      onChanged: _onSearchChanged,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un manga...',
                        hintStyle: TextStyle(
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchGeneration++;
                                  _searchController.clear();
                                  _debounceTimer?.cancel();
                                  setState(() {
                                    _isSearching = false;
                                    _searchResults = [];
                                    _errorMessage = null;
                                    _hasConnectionError = false;
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Genres List
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _genres.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final genre = _genres[index];
                        final isSelected = _selectedGenre == genre;
                        return FilterChip(
                          label: Text(genre),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(
                              () => _selectedGenre = selected ? genre : null,
                            );
                            _performSearch();
                          },
                          backgroundColor: colorScheme.surfaceContainer,
                          selectedColor: colorScheme.primary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? colorScheme.primary
                                  : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Expanded(child: _buildBodyContent(colorScheme)),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent(ColorScheme colorScheme) {
    final anilist = context.watch<AnilistProvider>();
    final priorityFollowedMangas = anilist.priorityFollowedMangas;
    if (_isSearching) {
      if (_isLoadingSearch) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_errorMessage != null && _searchResults.isEmpty) {
        if (_hasConnectionError) {
          return _buildOfflineState(
            colorScheme,
            errorMessage: _errorMessage,
            compact: true,
          );
        }
        return Center(
          child: Text(
            _errorMessage!,
            style: TextStyle(color: colorScheme.error),
          ),
        );
      }
      return _buildSearchResults(colorScheme);
    }

    if (_isLoadingInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildOfflineState(colorScheme, errorMessage: _errorMessage);
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (anilist.isAuthenticated) ...[
            _buildSectionTitle('Mes suivis AniList', colorScheme),
            const SizedBox(height: 12),
            if (anilist.isSyncingMediaList && priorityFollowedMangas.isEmpty)
              const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (anilist.mediaListSyncError != null &&
                priorityFollowedMangas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        anilist.mediaListSyncError!,
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Réessayer la synchronisation',
                      onPressed: anilist.syncMediaList,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              )
            else if (priorityFollowedMangas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Aucune lecture AniList prioritaire.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              )
            else
              _buildHorizontalList(
                priorityFollowedMangas,
                colorScheme,
                heroPrefix: 'followed',
              ),
            const SizedBox(height: 28),
          ],
          // ---- Section "Continuer la lecture" ----
          Consumer<LibraryProvider>(
            builder: (context, library, child) {
              final recents = library.recentlyReadMangas;
              if (recents.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Continuer la lecture', colorScheme),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: recents.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final manga = recents[index];
                        final lastChap = library.getLastReadChapterLabel(
                          manga.id.toString(),
                        );
                        return GestureDetector(
                          onTap: () =>
                              _openMangaDetails(manga, 'recent_${manga.id}'),
                          child: SizedBox(
                            width: 280,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: colorScheme.surfaceContainer,
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: Row(
                                children: [
                                  Hero(
                                    tag: 'recent_${manga.id}',
                                    child: CachedNetworkImage(
                                      imageUrl: manga.coverUrl,
                                      width: 80,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      memCacheWidth: 200,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          manga.titleRomaji,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.onSurface,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (lastChap != null) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            'Reprendre Ch.$lastChap',
                                            style: TextStyle(
                                              color: colorScheme.primary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary
                                                .withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            'Continuer',
                                            style: TextStyle(
                                              color: colorScheme.primary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              );
            },
          ),
          _buildSectionTitle('Tendances actuelles', colorScheme),
          const SizedBox(height: 16),
          _buildHorizontalList(
            anilist.prioritizeManga(_trendingManga),
            colorScheme,
            heroPrefix: 'trending',
            onSeeMore: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => MangaListScreen(
                    title: 'Tendances actuelles',
                    fetchPage: (page) => anilist.getTrendingManga(page: page),
                    initialMangas: _trendingManga,
                    initialHasNextPage: _hasMoreTrending,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          _buildSectionTitle('Les plus populaires', colorScheme),
          const SizedBox(height: 16),
          _buildHorizontalList(
            anilist.prioritizeManga(_popularManga),
            colorScheme,
            heroPrefix: 'popular',
            onSeeMore: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => MangaListScreen(
                    title: 'Les plus populaires',
                    fetchPage: (page) => anilist.getPopularManga(page: page),
                    initialMangas: _popularManga,
                    initialHasNextPage: _hasMorePopular,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineState(
    ColorScheme colorScheme, {
    String? errorMessage,
    bool compact = false,
  }) {
    final downloads = context.watch<LibraryProvider>().downloadedMangas.length;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, compact ? 12 : 24, 24, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primaryContainer.withValues(alpha: 0.55),
                  colorScheme.surfaceContainer.withValues(alpha: 0.72),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.08),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 38,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.offline_bolt_rounded,
                        size: 15,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'MODE HORS LIGNE',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSearching ? _performSearch : _loadInitialData,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Vérifier la connexion'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const LibraryScreen(
                            initialTab: MainLibraryTab.downloaded,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.download_done_rounded),
                    label: Text(
                      downloads > 0
                          ? 'Voir mes téléchargements ($downloads)'
                          : 'Voir la bibliothèque locale',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(ColorScheme colorScheme) {
    final prioritizedResults = context.watch<AnilistProvider>().prioritizeManga(
      _searchResults,
    );
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount:
          prioritizedResults.length +
          (_isLoadingMore ? 1 : (_hasMoreResults ? 1 : 0)),
      itemBuilder: (context, index) {
        if (index == prioritizedResults.length) {
          if (_isLoadingMore) {
            return const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          // "Load more" button if hasMore but not auto-loading
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: TextButton.icon(
                onPressed: _loadMoreResults,
                icon: const Icon(Icons.expand_more),
                label: const Text('Charger plus'),
              ),
            ),
          );
        }
        return _buildSearchResultTile(
          prioritizedResults[index],
          colorScheme,
          'search_${prioritizedResults[index].id}',
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildHorizontalList(
    List<AnilistManga> list,
    ColorScheme colorScheme, {
    required String heroPrefix,
    VoidCallback? onSeeMore,
  }) {
    final displayCount = list.length > 10 ? 10 : list.length;
    return SizedBox(
      height: 240,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: displayCount + (onSeeMore == null ? 0 : 1),
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          if (index == displayCount) {
            return _buildLoadMoreCard(colorScheme, onSeeMore!);
          }
          return _buildMangaCard(
            list[index],
            colorScheme,
            '${heroPrefix}_${list[index].id}',
          );
        },
      ),
    );
  }

  Widget _buildLoadMoreCard(ColorScheme colorScheme, VoidCallback onSeeMore) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(
        bottom: 54,
      ), // Reserve text space to match cover height
      child: Material(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.4),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: InkWell(
          onTap: onSeeMore,
          child: Semantics(
            button: true,
            label: 'Afficher toutes les tendances',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.arrow_forward_ios,
                  color: colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  'Voir\nplus',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMangaCard(
    AnilistManga manga,
    ColorScheme colorScheme,
    String heroTag,
  ) {
    return SizedBox(
      width: 120,
      child: AppMangaCard(
        manga: manga,
        heroTag: heroTag,
        onTap: () => _openMangaDetails(manga, heroTag),
        topRightWidget: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.85),
            shape: BoxShape.circle,
          ),
          child: AnilistFollowButton(
            manga: manga,
            style: AnilistFollowButtonStyle.compact,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultTile(
    AnilistManga manga,
    ColorScheme colorScheme,
    String heroTag,
  ) {
    return InkWell(
      onTap: () => _openMangaDetails(manga, heroTag),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: manga.coverUrl,
                  width: 60,
                  height: 80,
                  fit: BoxFit.cover,
                  memCacheWidth: 150,
                  placeholder: (context, url) =>
                      Container(color: Colors.white10, width: 60, height: 80),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manga.titleRomaji,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (manga.genres.isNotEmpty)
                    Text(
                      manga.genres.take(3).join(' • '),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  if (manga.averageScore != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.star,
                            size: 12,
                            color: Colors.amber.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${manga.averageScore}%',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            AnilistFollowButton(
              manga: manga,
              style: AnilistFollowButtonStyle.compact,
            ),
            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  void _openMangaDetails(AnilistManga manga, String heroTag) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
      ),
    );
  }
}

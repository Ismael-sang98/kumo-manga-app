import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/screens/profile_screen.dart';
import 'package:manga_app/utils/app_errors.dart';
import 'package:manga_app/screens/manga_list_screen.dart';
import 'package:manga_app/widgets/explore/continue_reading_carousel.dart';
import 'package:manga_app/widgets/explore/explore_search_bar.dart';
import 'package:manga_app/widgets/explore/genre_chips_bar.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:manga_app/widgets/explore/offline_state_card.dart';
import 'package:manga_app/widgets/explore/search_result_tile.dart';
import 'package:provider/provider.dart';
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
                tooltip: 'Profil et paramètres',
                icon: avatarUrl != null
                    ? CircleAvatar(
                        backgroundImage: CachedNetworkImageProvider(
                          avatarUrl,
                          maxWidth: 96,
                        ),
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
                  ExploreSearchBar(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) => _performSearch(),
                    onClear: () {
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
                  ),
                  const SizedBox(height: 16),
                  GenreChipsBar(
                    genres: _genres,
                    selectedGenre: _selectedGenre,
                    onGenreSelected: (genre) {
                      setState(() => _selectedGenre = genre);
                      _performSearch();
                    },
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
          return OfflineStateCard(
            onRetry: _performSearch,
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
      return _buildSearchResults();
    }

    if (_isLoadingInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return OfflineStateCard(
        onRetry: _loadInitialData,
        errorMessage: _errorMessage,
      );
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (anilist.isAuthenticated) ...[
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
              MangaHorizontalSection(
                title: 'Mes suivis AniList',
                mangas: priorityFollowedMangas,
                heroPrefix: 'followed',
                spacingAfterTitle: 12,
                onOpenManga: _openMangaDetails,
              ),
            const SizedBox(height: 28),
          ],
          ContinueReadingCarousel(onOpenManga: _openMangaDetails),
          MangaHorizontalSection(
            title: 'Tendances actuelles',
            mangas: anilist.prioritizeManga(_trendingManga),
            heroPrefix: 'trending',
            onOpenManga: _openMangaDetails,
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
          MangaHorizontalSection(
            title: 'Les plus populaires',
            mangas: anilist.prioritizeManga(_popularManga),
            heroPrefix: 'popular',
            onOpenManga: _openMangaDetails,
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

  Widget _buildSearchResults() {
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
        final manga = prioritizedResults[index];
        final heroTag = 'search_${manga.id}';
        return SearchResultTile(
          manga: manga,
          heroTag: heroTag,
          onTap: () => _openMangaDetails(manga, heroTag),
        );
      },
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

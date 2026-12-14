import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/utils/app_errors.dart';

class MangaListScreen extends StatefulWidget {
  final String title;
  final Future<PagedMangaResult> Function(int page) fetchPage;
  final List<AnilistManga> initialMangas;
  final bool initialHasNextPage;

  const MangaListScreen({
    super.key,
    required this.title,
    required this.fetchPage,
    this.initialMangas = const [],
    this.initialHasNextPage = true,
  });

  @override
  State<MangaListScreen> createState() => _MangaListScreenState();
}

class _MangaListScreenState extends State<MangaListScreen> {
  final ScrollController _scrollController = ScrollController();

  late List<AnilistManga> _mangas;
  late bool _hasNextPage;
  int _currentPage = 1;

  bool _isLoading = false;
  String? _errorMessage;
  bool _hasConnectionError = false;

  @override
  void initState() {
    super.initState();
    _mangas = List.from(widget.initialMangas);
    _hasNextPage = widget.initialHasNextPage;
    _currentPage = (_mangas.length ~/ 20) + 1;

    if (_mangas.isEmpty) {
      _loadPage();
    }

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoading || !_hasNextPage) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      _loadPage();
    }
  }

  Future<void> _loadPage() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasConnectionError = false;
    });

    try {
      final result = await widget.fetchPage(_currentPage);

      if (mounted) {
        setState(() {
          final existingIds = _mangas.map((m) => m.id).toSet();
          _mangas.addAll(result.items.where((m) => existingIds.add(m.id)));
          _hasNextPage = result.hasNextPage;
          if (result.hasNextPage) _currentPage++;
          _isLoading = false;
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
          _isLoading = false;
        });
      }
    }
  }

  void _openMangaDetails(AnilistManga manga, String heroTag) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
        settings: RouteSettings(name: '/manga/${manga.id}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final anilist = context.watch<AnilistProvider>();
    final prioritizedMangas = anilist.prioritizeManga(_mangas);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _buildBody(colorScheme, prioritizedMangas),
    );
  }

  Widget _buildBody(ColorScheme colorScheme, List<AnilistManga> mangas) {
    if (mangas.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (mangas.isEmpty && _errorMessage != null) {
      return _buildErrorState(colorScheme);
    }

    if (mangas.isEmpty) {
      return const Center(child: Text('Aucun manga trouvé.'));
    }

    return Column(
      children: [
        if (_errorMessage != null && mangas.isNotEmpty)
          Container(
            color: colorScheme.errorContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off,
                  color: colorScheme.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Connexion instable. Affichage des données en cache.',
                    style: TextStyle(
                      color: colorScheme.onErrorContainer,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loadPage,
                  child: Text(
                    'Réessayer',
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 120).floor().clamp(2, 6);
              return GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                ),
                itemCount: mangas.length + (_isLoading ? columns : 0),
                itemBuilder: (context, index) {
                  if (index >= mangas.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return _buildMangaCard(
                    mangas[index],
                    colorScheme,
                    'list_${widget.title.hashCode}_${mangas[index].id}',
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _hasConnectionError ? Icons.cloud_off : Icons.error_outline,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Une erreur est survenue.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loadPage,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMangaCard(
    AnilistManga manga,
    ColorScheme colorScheme,
    String heroTag,
  ) {
    return GestureDetector(
      onTap: () => _openMangaDetails(manga, heroTag),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: manga.coverUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.white10),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                ),
                if (manga.averageScore != null)
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 9,
                            color: Colors.amber.shade400,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${manga.averageScore}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            manga.titleRomaji,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

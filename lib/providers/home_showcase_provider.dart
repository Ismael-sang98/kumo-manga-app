import 'package:flutter/foundation.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/utils/app_errors.dart';

/// Récupère une page de flux vitrine (injecté pour les tests).
typedef ShowcaseFetcher =
    Future<PagedMangaResult> Function(
      ShowcaseFeed feed,
      HomeScope scope,
      int page,
    );

/// État de la vitrine *Accueil* : portée sélectionnée et flux chargés.
class HomeShowcaseProvider extends ChangeNotifier {
  HomeShowcaseProvider({required ShowcaseFetcher fetcher}) : _fetch = fetcher;

  final ShowcaseFetcher _fetch;

  HomeScope _scope = HomeScope.all;
  HomeScope _displayedScope = HomeScope.all;
  Map<ShowcaseFeed, List<AnilistManga>> _feeds = const {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasConnectionError = false;
  int _generation = 0;
  bool _disposed = false;

  HomeScope get scope => _scope;

  /// Portée des flux actuellement affichés (diffère de [scope] pendant un
  /// rechargement).
  HomeScope get displayedScope => _displayedScope;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasConnectionError => _hasConnectionError;
  bool get hasContent => _feeds.values.any((items) => items.isNotEmpty);

  List<AnilistManga> feed(ShowcaseFeed feed) =>
      _feeds[feed] ?? const <AnilistManga>[];

  /// Hero *À la une* : 5 premières tendances avec une bannière exploitable.
  List<AnilistManga> get spotlight {
    final trending = feed(ShowcaseFeed.trending);
    final withBanner = trending.where((m) => m.bannerUrl.isNotEmpty).toList();
    final source = withBanner.length >= 3 ? withBanner : trending;
    return source.take(5).toList(growable: false);
  }

  /// Top 10 numéroté (`#1..#10`).
  List<AnilistManga> get topTen =>
      feed(ShowcaseFeed.trending).take(10).toList(growable: false);

  /// Page suivante d'un flux pour *Voir plus* (`MangaListScreen`).
  Future<PagedMangaResult> fetchPage(ShowcaseFeed feed, int page) =>
      _fetch(feed, _scope, page);

  Future<void> selectScope(HomeScope scope) async {
    if (scope == _scope && hasContent) return;
    _scope = scope;
    await load();
  }

  Future<void> load() async {
    final generation = ++_generation;
    final requestedScope = _scope;
    _isLoading = true;
    _errorMessage = null;
    _hasConnectionError = false;
    _notify();

    final loaded = <ShowcaseFeed, List<AnilistManga>>{};
    AppError? firstError;
    await Future.wait(
      ShowcaseFeed.values.map((feed) async {
        try {
          loaded[feed] = (await _fetch(feed, requestedScope, 1)).items;
        } on Object catch (error) {
          firstError ??= ErrorHandler.handle(error);
        }
      }),
    );
    if (generation != _generation) return;

    if (loaded.isNotEmpty) {
      _feeds = Map<ShowcaseFeed, List<AnilistManga>>.unmodifiable(loaded);
      _displayedScope = requestedScope;
    } else {
      // Échec total : les pilules reflètent à nouveau le contenu affiché.
      _scope = _displayedScope;
    }
    _isLoading = false;
    final error = firstError;
    if (!hasContent && error != null) {
      _errorMessage = error.userMessage;
      _hasConnectionError =
          error.type == ErrorType.noConnection ||
          error.type == ErrorType.timeout ||
          error.type == ErrorType.serverUnreachable;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

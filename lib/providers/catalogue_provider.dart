import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/domain/services/surprise_me_picker.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/utils/app_errors.dart';

/// Page de résultats catalogue pour des filtres donnés (injecté en test).
typedef CatalogueFetcher =
    Future<PagedMangaResult> Function(CatalogueFilterOptions filters, int page);

/// État de l'onglet *Catalogue* : filtres, grille infinie, *Surprends-moi*.
class CatalogueProvider extends ChangeNotifier {
  CatalogueProvider({
    required CatalogueFetcher fetcher,
    Random? random,
    Set<int> Function()? excludedIds,
    this.debounce = const Duration(milliseconds: 600),
  }) : _fetch = fetcher,
       _random = random ?? Random(),
       _excludedIds = excludedIds ?? (() => const <int>{});

  final CatalogueFetcher _fetch;
  final Random _random;
  final Set<int> Function() _excludedIds;
  final Duration debounce;

  CatalogueFilterOptions _filters = const CatalogueFilterOptions();
  List<AnilistManga> _items = const <AnilistManga>[];
  final Set<int> _surprised = <int>{};
  int _page = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSurprising = false;
  String? _errorMessage;
  bool _hasConnectionError = false;
  int _generation = 0;
  Timer? _debounceTimer;
  bool _disposed = false;

  CatalogueFilterOptions get filters => _filters;
  List<AnilistManga> get items => _items;
  bool get hasMore => _hasMore;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSurprising => _isSurprising;
  String? get errorMessage => _errorMessage;
  bool get hasConnectionError => _hasConnectionError;

  /// Recherche texte debounced (`600 ms`, `03_APPFLOW.md`).
  void setQuery(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      applyFilters(_filters.copyWith(searchQuery: text));
    });
  }

  /// Applique immédiatement de nouveaux filtres (recharge la page 1).
  Future<void> applyFilters(CatalogueFilterOptions filters) async {
    _debounceTimer?.cancel();
    if (filters == _filters && _page > 0 && _errorMessage == null) return;
    _filters = filters;
    await refresh();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _hasConnectionError = false;
    _notify();
    try {
      final result = await _fetch(_filters, 1);
      if (generation != _generation) return;
      _items = List<AnilistManga>.unmodifiable(_dedupe(result.items));
      _page = 1;
      _hasMore = result.hasNextPage;
    } on Object catch (error) {
      if (generation != _generation) return;
      _items = const <AnilistManga>[];
      _page = 0;
      _hasMore = false;
      _setError(error);
    }
    _isLoading = false;
    _notify();
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _page == 0) return;
    final generation = _generation;
    _isLoadingMore = true;
    _notify();
    try {
      final result = await _fetch(_filters, _page + 1);
      if (generation != _generation) return;
      _items = List<AnilistManga>.unmodifiable(
        _dedupe(<AnilistManga>[..._items, ...result.items]),
      );
      _page++;
      _hasMore = result.hasNextPage;
    } on Object {
      // Échec de page suivante : on garde la grille, le bouton reste dispo.
      if (generation != _generation) return;
    }
    _isLoadingMore = false;
    _notify();
  }

  /// Tire un manga au hasard parmi les populaires des filtres actifs, en
  /// évitant la bibliothèque et les tirages précédents. `null` si échec.
  Future<AnilistManga?> surprise() async {
    if (_isSurprising) return null;
    _isSurprising = true;
    _notify();
    try {
      final base = _filters.copyWith(
        searchQuery: '',
        sort: CatalogueSort.popularity,
      );
      var result = await _fetch(base, pickSurprisePage(_random));
      if (result.items.isEmpty) result = await _fetch(base, 1);
      final picked = pickSurprise(
        result.items,
        _random,
        excludedIds: <int>{..._excludedIds(), ..._surprised},
      );
      if (picked != null) _surprised.add(picked.id);
      return picked;
    } on Object {
      return null;
    } finally {
      _isSurprising = false;
      _notify();
    }
  }

  static List<AnilistManga> _dedupe(List<AnilistManga> items) {
    final seen = <int>{};
    return items.where((manga) => seen.add(manga.id)).toList(growable: false);
  }

  void _setError(Object error) {
    final appError = ErrorHandler.handle(error);
    _errorMessage = appError.userMessage;
    _hasConnectionError =
        appError.type == ErrorType.noConnection ||
        appError.type == ErrorType.timeout ||
        appError.type == ErrorType.serverUnreachable;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}

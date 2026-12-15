import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/domain/services/anilist_sync_queue_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/models/manga_related_content.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnilistUser {
  const AnilistUser({required this.id, required this.name, this.avatarUrl});

  final int id;
  final String name;
  final String? avatarUrl;
}

class AnilistException implements Exception {
  const AnilistException(
    this.message, {
    this.statusCode,
    this.retryAfterSeconds,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final int? retryAfterSeconds;
  final bool isNetworkError;

  @override
  String toString() => message;
}

typedef PagedMangaResult = ({List<AnilistManga> items, bool hasNextPage});

enum AnilistFollowState { disconnected, notFollowed, syncing, followed, error }

class _CacheEntry {
  _CacheEntry(this.result, {Duration ttl = const Duration(minutes: 10)})
    : expiresAt = DateTime.now().add(ttl);

  final PagedMangaResult result;
  final DateTime expiresAt;

  bool get isValid => DateTime.now().isBefore(expiresAt);
}

class AnilistProvider extends ChangeNotifier {
  AnilistProvider({
    http.Client? client,
    TokenStorage? tokenStorage,
    LibraryRepository? libraryRepository,
    AnilistSyncQueueService? syncQueueService,
    ConnectivityAdapter? connectivityAdapter,
    this.requestTimeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _tokenStorage = tokenStorage ?? SecureTokenStorage(),
       // ignore: prefer_initializing_formals
       _libraryRepository = libraryRepository,
       // ignore: prefer_initializing_formals
       _syncQueueService = syncQueueService,
       // ignore: prefer_initializing_formals
       _connectivityAdapter = connectivityAdapter {
    initialized = _loadToken();
    _connectivitySubscription = _connectivityAdapter?.onStatusChanged.listen(
      _onConnectivityChanged,
    );
  }

  static final Uri _endpoint = Uri.parse('https://graphql.anilist.co');
  static const int _defaultPerPage = 20;
  static const _legacyTokenKey = 'anilist_token';
  static const _mediaListCacheKey = 'anilist_media_list_v1';

  final http.Client _client;
  final bool _ownsClient;
  final TokenStorage _tokenStorage;
  final LibraryRepository? _libraryRepository;
  final AnilistSyncQueueService? _syncQueueService;
  final ConnectivityAdapter? _connectivityAdapter;
  final Duration requestTimeout;
  final Map<String, _CacheEntry> _cache = {};
  final Map<int, AnilistMediaListEntry> _mediaListEntries = {};
  final Set<int> _mutatingMediaIds = {};
  final Map<int, String> _followErrors = {};
  final Map<int, String> _progressErrors = {};

  late final Future<void> initialized;
  StreamSubscription<NetworkStatus>? _connectivitySubscription;

  String? _accessToken;
  AnilistUser? _currentUser;
  int? _cachedUserId;
  String? _authenticationError;
  bool _isLoadingAuthentication = true;
  bool _isSyncingMediaList = false;
  bool _isDrainingQueue = false;
  String? _mediaListSyncError;
  String? _lastDeferredSyncMessage;
  SyncQueueSummary _syncQueueSummary = SyncQueueSummary.empty;
  bool _disposed = false;

  bool get isAuthenticated => _accessToken?.isNotEmpty == true;
  bool get isLoadingAuthentication => _isLoadingAuthentication;
  String? get authenticationError => _authenticationError;
  AnilistUser? get currentUser => _currentUser;
  bool get isSyncingMediaList => _isSyncingMediaList;
  String? get mediaListSyncError => _mediaListSyncError;
  int get pendingSyncCount => _syncQueueSummary.pendingCount;
  int get failedPermanentSyncCount => _syncQueueSummary.failedPermanentCount;
  String? get lastDeferredSyncMessage => _lastDeferredSyncMessage;
  Map<int, AnilistMediaListEntry> get mediaListEntries =>
      Map.unmodifiable(_mediaListEntries);
  List<AnilistManga> get followedMangas => prioritizeMangaByAnilistStatus(
    _mediaListEntries.values.map((entry) => entry.media).whereType(),
    _mediaListEntries,
  );
  List<AnilistManga> get priorityFollowedMangas =>
      prioritizeMangaByAnilistStatus(
        _mediaListEntries.values
            .where((entry) => entry.status.priority < 4)
            .map((entry) => entry.media)
            .whereType(),
        _mediaListEntries,
      );

  AnilistMediaListEntry? mediaListEntryFor(int mediaId) =>
      _mediaListEntries[mediaId];

  bool isMangaFollowed(int mediaId) => _mediaListEntries.containsKey(mediaId);

  String? followErrorFor(int mediaId) => _followErrors[mediaId];
  String? progressErrorFor(int mediaId) => _progressErrors[mediaId];

  AnilistFollowState followStateFor(int mediaId) {
    if (!isAuthenticated || _currentUser == null) {
      return AnilistFollowState.disconnected;
    }
    if (_mutatingMediaIds.contains(mediaId)) {
      return AnilistFollowState.syncing;
    }
    if (_followErrors.containsKey(mediaId)) {
      return AnilistFollowState.error;
    }
    return isMangaFollowed(mediaId)
        ? AnilistFollowState.followed
        : AnilistFollowState.notFollowed;
  }

  List<AnilistManga> prioritizeManga(Iterable<AnilistManga> source) =>
      prioritizeMangaByAnilistStatus(source, _mediaListEntries);

  Future<void> _loadToken() async {
    try {
      _accessToken = await _tokenStorage.read();

      // One-time migration from the former unencrypted SharedPreferences key.
      final preferences = await SharedPreferences.getInstance();
      final legacyToken = preferences.getString(_legacyTokenKey);
      if ((_accessToken == null || _accessToken!.isEmpty) &&
          legacyToken?.isNotEmpty == true) {
        _accessToken = legacyToken;
        await _tokenStorage.write(legacyToken!);
      }
      await preferences.remove(_legacyTokenKey);

      if (isAuthenticated) {
        _restoreCachedSession(preferences);
        await _refreshSyncQueueSummary();
        await _fetchCurrentUser();
        if (_currentUser != null) {
          await _loadMediaListCacheForUser(preferences, _currentUser!.id);
          await drainPendingMutations();
          await syncMediaList();
        }
      }
    } catch (error) {
      _authenticationError = 'Impossible de restaurer la session AniList.';
      debugPrint('AniList authentication restore failed: $error');
    } finally {
      _isLoadingAuthentication = false;
      _safeNotifyListeners();
    }
  }

  Future<void> setToken(String token) async {
    final cleanToken = token.trim();
    final previousUserId = _currentUser?.id ?? _cachedUserId;
    _authenticationError = null;
    _currentUser = null;
    _mediaListEntries.clear();
    _mutatingMediaIds.clear();
    _followErrors.clear();
    _progressErrors.clear();
    _mediaListSyncError = null;
    _lastDeferredSyncMessage = null;
    _isSyncingMediaList = false;
    _accessToken = cleanToken.isEmpty ? null : cleanToken;
    _isLoadingAuthentication = cleanToken.isNotEmpty;
    _safeNotifyListeners();

    if (cleanToken.isEmpty) {
      _cachedUserId = null;
      await _tokenStorage.delete();
      await _clearMediaListCache();
      await _libraryRepository?.clearAnilistSessionData();
      await _syncQueueService?.clearAll();
      await _refreshSyncQueueSummary();
      _isLoadingAuthentication = false;
      _safeNotifyListeners();
      return;
    }

    await _tokenStorage.write(cleanToken);
    await _fetchCurrentUser();
    if (_currentUser != null) {
      if (previousUserId != null && previousUserId != _currentUser!.id) {
        await _clearMediaListCache();
        await _libraryRepository?.clearAnilistSessionData();
        await _syncQueueService?.clearAll();
      }
      _cachedUserId = _currentUser!.id;
      final preferences = await SharedPreferences.getInstance();
      await _loadMediaListCacheForUser(preferences, _currentUser!.id);
      await _refreshSyncQueueSummary();
      await drainPendingMutations();
      await syncMediaList();
    }
    _isLoadingAuthentication = false;
    _safeNotifyListeners();
  }

  Future<void> disconnect() => setToken('');

  Future<void> _fetchCurrentUser() async {
    const query = '''
      query ViewerQuery {
        Viewer {
          id
          name
          avatar { large medium }
        }
      }
    ''';
    final requestedToken = _accessToken;
    if (requestedToken == null) return;

    try {
      final data = await _performGraphQl(query, const {});
      if (_accessToken != requestedToken) return;
      final viewer = data['Viewer'];
      if (viewer is! Map<String, dynamic>) {
        throw const AnilistException('Profil AniList introuvable.');
      }
      final avatar = viewer['avatar'];
      final fetchedUser = AnilistUser(
        id: _readInt(viewer['id'], field: 'Viewer.id'),
        name: viewer['name']?.toString() ?? 'Utilisateur AniList',
        avatarUrl: avatar is Map<String, dynamic>
            ? (avatar['large'] ?? avatar['medium'])?.toString()
            : null,
      );
      if (_cachedUserId != null && _cachedUserId != fetchedUser.id) {
        _mediaListEntries.clear();
        await _clearMediaListCache();
        await _libraryRepository?.clearAnilistSessionData();
        await _syncQueueService?.clearAll();
        await _refreshSyncQueueSummary();
      }
      _currentUser = fetchedUser;
      _cachedUserId = fetchedUser.id;
      _authenticationError = null;
    } on AnilistException catch (error) {
      if (_accessToken != requestedToken) return;
      _authenticationError = error.message;
      if (error.statusCode == 401) {
        await _handleSessionRevoked();
      }
    } catch (error) {
      if (_accessToken != requestedToken) return;
      _authenticationError = 'Impossible de charger le profil AniList.';
      debugPrint('AniList viewer request failed: $error');
    } finally {
      _safeNotifyListeners();
    }
  }

  Future<bool> verifyToken(String token) async {
    const query = 'query ViewerVerification { Viewer { id } }';
    try {
      final data = await _performGraphQl(
        query,
        const {},
        overrideToken: token.trim(),
      );
      return data['Viewer'] is Map<String, dynamic>;
    } catch (_) {
      return false;
    }
  }

  Future<PagedMangaResult> getTrendingManga({int page = 1}) {
    const query = '''
      query TrendingManga(\$page: Int, \$perPage: Int) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          media(type: MANGA, sort: TRENDING_DESC) {
            id
            title { romaji english native }
            synonyms
            countryOfOrigin
            coverImage { extraLarge large }
            bannerImage
            description
            genres
            averageScore
            status
            chapters
            format
            startDate { year }
          }
        }
      }
    ''';
    return _performPagedQuery(query, {
      'page': page,
      'perPage': _defaultPerPage,
    }, cacheKey: 'trending_p$page');
  }

  Future<PagedMangaResult> getPopularManga({int page = 1}) {
    const query = '''
      query PopularManga(\$page: Int, \$perPage: Int) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          media(type: MANGA, sort: POPULARITY_DESC) {
            id
            title { romaji english native }
            synonyms
            countryOfOrigin
            coverImage { extraLarge large }
            bannerImage
            description
            genres
            averageScore
            status
            chapters
            format
            startDate { year }
          }
        }
      }
    ''';
    return _performPagedQuery(query, {
      'page': page,
      'perPage': _defaultPerPage,
    }, cacheKey: 'popular_p$page');
  }

  /// Flux paginé et mis en cache de la vitrine *Accueil* (Slice 8).
  Future<PagedMangaResult> getShowcaseFeed(
    ShowcaseFeed feed, {
    HomeScope scope = HomeScope.all,
    int page = 1,
    DateTime? now,
  }) {
    const query = '''
      query ShowcaseFeed(\$page: Int, \$perPage: Int, \$sort: [MediaSort], \$status: MediaStatus, \$country: CountryCode, \$startDateGreater: FuzzyDateInt, \$popularityGreater: Int) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          media(type: MANGA, isAdult: false, sort: \$sort, status: \$status, countryOfOrigin: \$country, startDate_greater: \$startDateGreater, popularity_greater: \$popularityGreater) {
            id
            title { romaji english native }
            synonyms
            countryOfOrigin
            coverImage { extraLarge large }
            bannerImage
            description
            genres
            averageScore
            status
            chapters
            format
            startDate { year }
          }
        }
      }
    ''';
    final variables = buildShowcaseVariables(
      feed: feed,
      scope: scope,
      page: page,
      perPage: _defaultPerPage,
      now: now ?? DateTime.now(),
    );
    return _performPagedQuery(
      query,
      Map<String, dynamic>.of(variables),
      cacheKey: showcaseCacheKey(feed, scope, page),
    );
  }

  final Map<int, MangaRelatedContent> _relatedCache = {};

  /// Rails *Si vous aimez ce titre* (`recommendations`) et *Œuvres liées*
  /// (`relations`) d'une fiche, mis en cache pour la session.
  Future<MangaRelatedContent> getMangaRelatedContent(int mediaId) async {
    final cached = _relatedCache[mediaId];
    if (cached != null) return cached;
    const query = '''
      query MangaRelated(\$id: Int) {
        Media(id: \$id, type: MANGA) {
          recommendations(sort: [RATING_DESC], perPage: 15) {
            nodes {
              mediaRecommendation {
              id
              title { romaji english native }
              synonyms
              countryOfOrigin
              coverImage { extraLarge large }
              bannerImage
              description
              genres
              averageScore
              status
              chapters
              format
              type
              startDate { year }
              }
            }
          }
          relations {
            edges {
              relationType(version: 2)
              node {
              id
              title { romaji english native }
              synonyms
              countryOfOrigin
              coverImage { extraLarge large }
              bannerImage
              description
              genres
              averageScore
              status
              chapters
              format
              type
              startDate { year }
              }
            }
          }
        }
      }
    ''';
    final data = await _performGraphQl(query, {'id': mediaId});
    final media = data['Media'];
    if (media is! Map<String, dynamic>) {
      throw const AnilistException('Réponse AniList incomplète.');
    }
    final content = MangaRelatedContent.fromMediaJson(media);
    _relatedCache[mediaId] = content;
    return content;
  }

  /// Recherche catalogue multi-critères (Slice 9). [search] / [genre] sont
  /// conservés pour compatibilité et ignorés si [filters] est fourni.
  Future<PagedMangaResult> searchManga({
    String? search,
    String? genre,
    CatalogueFilterOptions? filters,
    int page = 1,
  }) {
    const query = '''
      query SearchManga(\$page: Int, \$perPage: Int, \$search: String, \$sort: [MediaSort], \$status: MediaStatus, \$country: CountryCode, \$format: MediaFormat, \$genres: [String], \$scoreGreater: Int, \$startDateGreater: FuzzyDateInt, \$startDateLesser: FuzzyDateInt) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          media(type: MANGA, isAdult: false, search: \$search, sort: \$sort, status: \$status, countryOfOrigin: \$country, format: \$format, genre_in: \$genres, averageScore_greater: \$scoreGreater, startDate_greater: \$startDateGreater, startDate_lesser: \$startDateLesser) {
            id
            title { romaji english native }
            synonyms
            countryOfOrigin
            coverImage { extraLarge large }
            bannerImage
            description
            genres
            averageScore
            status
            chapters
            format
            startDate { year }
          }
        }
      }
    ''';
    final trimmedGenre = genre?.trim();
    final effective =
        filters ??
        CatalogueFilterOptions(
          searchQuery: search ?? '',
          genres: {
            if (trimmedGenre != null && trimmedGenre.isNotEmpty) trimmedGenre,
          },
          sort: CatalogueSort.popularity,
        );
    final variables = effective.toGraphQlVariables(
      page: page,
      perPage: _defaultPerPage,
    );
    return _performPagedQuery(query, Map<String, dynamic>.of(variables));
  }

  Future<bool> syncMediaList() async {
    final user = _currentUser;
    final requestedToken = _accessToken;
    if (user == null || requestedToken == null || _isSyncingMediaList) {
      return false;
    }
    await drainPendingMutations();
    if (_accessToken != requestedToken || _currentUser == null) {
      return false;
    }

    const query = '''
      query MangaListSync(\$userId: Int!, \$page: Int!, \$perPage: Int!) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          mediaList(
            userId: \$userId
            type: MANGA
            sort: UPDATED_TIME_DESC
          ) {
            id
            mediaId
            status
            progress
            repeat
            updatedAt
            media {
              id
              title { romaji english native }
              synonyms
              countryOfOrigin
              coverImage { extraLarge large }
              bannerImage
              description
              genres
              averageScore
              status
              chapters
              format
              startDate { year }
            }
          }
        }
      }
    ''';

    _isSyncingMediaList = true;
    _mediaListSyncError = null;
    _safeNotifyListeners();

    final synchronizedEntries = <int, AnilistMediaListEntry>{};
    var pageNumber = 1;
    try {
      while (true) {
        final data = await _performGraphQl(query, {
          'userId': user.id,
          'page': pageNumber,
          'perPage': 50,
        });
        if (_accessToken != requestedToken) return false;

        final page = data['Page'];
        if (page is! Map<String, dynamic>) {
          throw const AnilistException('Liste AniList incomplète.');
        }
        final rawEntries = page['mediaList'];
        if (rawEntries is! List) {
          throw const AnilistException('Entrées AniList invalides.');
        }
        for (final rawEntry in rawEntries.whereType<Map<String, dynamic>>()) {
          try {
            final entry = AnilistMediaListEntry.fromJson(rawEntry);
            final existing = synchronizedEntries[entry.mediaId];
            if (existing == null || entry.updatedAt >= existing.updatedAt) {
              synchronizedEntries[entry.mediaId] = entry;
            }
          } on FormatException catch (error) {
            debugPrint('AniList list entry ignored: $error');
          }
        }

        final pageInfo = page['pageInfo'];
        final hasNextPage =
            pageInfo is Map<String, dynamic> && pageInfo['hasNextPage'] == true;
        if (!hasNextPage) break;
        pageNumber++;
      }

      _mediaListEntries
        ..clear()
        ..addAll(synchronizedEntries);
      _followErrors.clear();
      _mediaListSyncError = null;
      await _persistMediaListCache();
      return true;
    } catch (error) {
      if (_accessToken != requestedToken) return false;
      _mediaListSyncError = error is AnilistException
          ? error.message
          : 'Impossible de synchroniser votre liste AniList.';
      debugPrint('AniList media list sync failed: $error');
      return false;
    } finally {
      if (_accessToken == requestedToken) {
        _isSyncingMediaList = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<bool> followManga(
    AnilistManga manga, {
    AnilistMediaListStatus status = AnilistMediaListStatus.current,
  }) {
    return setMediaListStatus(mediaId: manga.id, status: status, manga: manga);
  }

  Future<bool> setMediaListStatus({
    required int mediaId,
    required AnilistMediaListStatus status,
    AnilistManga? manga,
  }) async {
    if (mediaId <= 0 || !isAuthenticated || _currentUser == null) {
      return false;
    }
    if (_mutatingMediaIds.contains(mediaId)) return false;

    const mutation = '''
      mutation SaveMangaFollow(
        \$entryId: Int
        \$mediaId: Int
        \$status: MediaListStatus
      ) {
        SaveMediaListEntry(
          id: \$entryId
          mediaId: \$mediaId
          status: \$status
        ) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
          media {
            id
            title { romaji english native }
            synonyms
            countryOfOrigin
            coverImage { extraLarge large }
            bannerImage
            description
            genres
            averageScore
            status
            chapters
            format
            startDate { year }
          }
        }
      }
    ''';

    final previous = _mediaListEntries[mediaId];
    _mutatingMediaIds.add(mediaId);
    _followErrors.remove(mediaId);
    _safeNotifyListeners();

    try {
      final data = await _performGraphQl(mutation, {
        if (previous != null) 'entryId': previous.id,
        'mediaId': mediaId,
        'status': status.apiValue,
      });
      var saved = _readMediaListEntry(data, 'SaveMediaListEntry');
      if (saved.media == null && manga != null) {
        saved = saved.copyWith(media: manga);
      }
      _mediaListEntries[mediaId] = saved;
      _followErrors.remove(mediaId);
      await _persistMediaListCache();
      return true;
    } catch (error) {
      if (error is AnilistException && error.statusCode == 401) {
        await _handleSessionRevoked();
        return false;
      }
      if (_syncQueueService != null && _isRetryableError(error)) {
        await _syncQueueService.enqueueSetStatus(
          mediaId: mediaId,
          status: status,
          manga: manga ?? previous?.media,
        );
        await _refreshSyncQueueSummary();
        _lastDeferredSyncMessage =
            'Synchronisation différée (${AnilistSyncQueueService.deferredErrorCode}).';
        _followErrors[mediaId] = _lastDeferredSyncMessage!;
        return false;
      }
      _followErrors[mediaId] = error is AnilistException
          ? error.message
          : 'Impossible de modifier ce suivi sur AniList.';
      debugPrint('AniList follow update failed for $mediaId: $error');
      return false;
    } finally {
      _mutatingMediaIds.remove(mediaId);
      _safeNotifyListeners();
    }
  }

  Future<bool> unfollowManga(int mediaId) async {
    final previous = _mediaListEntries[mediaId];
    if (previous == null) return true;
    if (!isAuthenticated ||
        _currentUser == null ||
        _mutatingMediaIds.contains(mediaId)) {
      return false;
    }

    const mutation = '''
      mutation RemoveMangaFollow(\$entryId: Int) {
        DeleteMediaListEntry(id: \$entryId) { deleted }
      }
    ''';

    _mutatingMediaIds.add(mediaId);
    _followErrors.remove(mediaId);
    _safeNotifyListeners();

    try {
      final data = await _performGraphQl(mutation, {'entryId': previous.id});
      final deleted = data['DeleteMediaListEntry'];
      if (deleted is! Map<String, dynamic> || deleted['deleted'] != true) {
        throw const AnilistException('AniList n’a pas confirmé le retrait.');
      }
      _mediaListEntries.remove(mediaId);
      _followErrors.remove(mediaId);
      await _persistMediaListCache();
      return true;
    } catch (error) {
      if (error is AnilistException && error.statusCode == 401) {
        await _handleSessionRevoked();
        return false;
      }
      if (_syncQueueService != null && _isRetryableError(error)) {
        await _syncQueueService.enqueueUnfollow(
          mediaId: mediaId,
          entryId: previous.id,
        );
        await _refreshSyncQueueSummary();
        _lastDeferredSyncMessage =
            'Synchronisation différée (${AnilistSyncQueueService.deferredErrorCode}).';
        _followErrors[mediaId] = _lastDeferredSyncMessage!;
        return false;
      }
      _followErrors[mediaId] = error is AnilistException
          ? error.message
          : 'Impossible de retirer ce manga de votre liste AniList.';
      debugPrint('AniList unfollow failed for $mediaId: $error');
      return false;
    } finally {
      _mutatingMediaIds.remove(mediaId);
      _safeNotifyListeners();
    }
  }

  AnilistMediaListEntry _readMediaListEntry(
    Map<String, dynamic> data,
    String field,
  ) {
    final rawEntry = data[field];
    if (rawEntry is! Map<String, dynamic>) {
      throw const AnilistException('Réponse de suivi AniList incomplète.');
    }
    try {
      return AnilistMediaListEntry.fromJson(rawEntry);
    } on FormatException {
      throw const AnilistException('Réponse de suivi AniList invalide.');
    }
  }

  Future<bool> updateProgress(int mediaId, int progress) async {
    if (!isAuthenticated ||
        _currentUser == null ||
        progress <= 0 ||
        _mutatingMediaIds.contains(mediaId)) {
      return false;
    }

    const progressQuery = '''
      query CurrentProgress(\$mediaId: Int, \$userId: Int) {
        MediaList(mediaId: \$mediaId, userId: \$userId) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
        }
      }
    ''';
    const mutation = '''
      mutation SaveProgress(
        \$entryId: Int
        \$mediaId: Int
        \$status: MediaListStatus
        \$progress: Int
      ) {
        SaveMediaListEntry(
          id: \$entryId
          mediaId: \$mediaId
          status: \$status
          progress: \$progress
        ) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
        }
      }
    ''';

    final localEntry = _mediaListEntries[mediaId];
    _mutatingMediaIds.add(mediaId);
    _progressErrors.remove(mediaId);
    _safeNotifyListeners();

    try {
      final remoteData = await _performGraphQl(progressQuery, {
        'mediaId': mediaId,
        'userId': _currentUser!.id,
      });
      final rawRemoteEntry = remoteData['MediaList'];
      final remoteEntry = rawRemoteEntry is Map<String, dynamic>
          ? AnilistMediaListEntry.fromJson(rawRemoteEntry)
          : null;
      final remoteProgress = remoteEntry?.progress ?? 0;
      final safeProgress = progress > remoteProgress
          ? progress
          : remoteProgress;
      final savedData = await _performGraphQl(mutation, {
        if (remoteEntry != null) 'entryId': remoteEntry.id,
        'mediaId': mediaId,
        'status':
            (remoteEntry?.status ?? AnilistMediaListStatus.current).apiValue,
        'progress': safeProgress,
      });
      var saved = _readMediaListEntry(savedData, 'SaveMediaListEntry');
      final knownMedia = remoteEntry?.media ?? localEntry?.media;
      if (knownMedia != null) saved = saved.copyWith(media: knownMedia);
      _mediaListEntries[mediaId] = saved;
      _progressErrors.remove(mediaId);
      await _persistMediaListCache();
      return true;
    } catch (error) {
      if (error is AnilistException && error.statusCode == 401) {
        await _handleSessionRevoked();
        return false;
      }
      if (_syncQueueService != null && _isRetryableError(error)) {
        await _syncQueueService.enqueueUpdateProgress(
          mediaId: mediaId,
          progress: progress,
          manga: localEntry?.media,
        );
        await _refreshSyncQueueSummary();
        _lastDeferredSyncMessage =
            'Progression enregistrée hors ligne (${AnilistSyncQueueService.deferredErrorCode}).';
        _progressErrors[mediaId] = _lastDeferredSyncMessage!;
        return false;
      }
      _progressErrors[mediaId] = error is AnilistException
          ? error.message
          : 'Impossible de synchroniser la progression avec AniList.';
      debugPrint('AniList progress update failed: $error');
      return false;
    } finally {
      _mutatingMediaIds.remove(mediaId);
      _safeNotifyListeners();
    }
  }

  Future<SyncDrainResult?> drainPendingMutations({
    bool ignoreBackoff = false,
  }) async {
    final queue = _syncQueueService;
    if (queue == null ||
        _isDrainingQueue ||
        !isAuthenticated ||
        _currentUser == null) {
      return null;
    }
    _isDrainingQueue = true;
    try {
      final result = await queue.drainQueue(
        _executeQueuedMutation,
        ignoreBackoff: ignoreBackoff,
      );
      if (result.sessionRevoked) {
        await _handleSessionRevoked();
      } else {
        await _refreshSyncQueueSummary();
        if (result.succeeded > 0 && _syncQueueSummary.totalCount == 0) {
          _lastDeferredSyncMessage = null;
        }
      }
      return result;
    } finally {
      _isDrainingQueue = false;
      _safeNotifyListeners();
    }
  }

  Future<void> retryFailedSyncMutations() async {
    final queue = _syncQueueService;
    if (queue == null) return;
    await queue.resetFailedPermanentToPending();
    await _refreshSyncQueueSummary();
    await drainPendingMutations(ignoreBackoff: true);
  }

  Future<SyncMutationOutcome> _executeQueuedMutation(
    PendingSyncMutationRecord mutation,
  ) async {
    try {
      switch (mutation.type) {
        case SyncMutationType.updateProgress:
          final progress = mutation.progress;
          if (progress == null || progress <= 0) {
            return const SyncMutationOutcome.success();
          }
          await _executeProgressGraphQl(mutation.mediaId, progress);
          return const SyncMutationOutcome.success();
        case SyncMutationType.setStatus:
          final status = mutation.status;
          if (status == null) return const SyncMutationOutcome.success();
          await _executeSetStatusGraphQl(mutation.mediaId, status);
          return const SyncMutationOutcome.success();
        case SyncMutationType.unfollow:
          final entryId = mutation.entryId;
          if (entryId == null || entryId <= 0) {
            return const SyncMutationOutcome.success();
          }
          await _executeUnfollowGraphQl(mutation.mediaId, entryId);
          return const SyncMutationOutcome.success();
      }
    } on AnilistException catch (error) {
      if (error.statusCode == 401) {
        return SyncMutationOutcome.unauthorized(errorMessage: error.message);
      }
      return SyncMutationOutcome.retryableFailure(
        errorMessage: error.message,
        retryAfterSeconds: error.retryAfterSeconds,
      );
    } catch (error) {
      return SyncMutationOutcome.retryableFailure(
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> _executeProgressGraphQl(int mediaId, int progress) async {
    const progressQuery = '''
      query CurrentProgress(\$mediaId: Int, \$userId: Int) {
        MediaList(mediaId: \$mediaId, userId: \$userId) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
        }
      }
    ''';
    const mutation = '''
      mutation SaveProgress(
        \$entryId: Int
        \$mediaId: Int
        \$status: MediaListStatus
        \$progress: Int
      ) {
        SaveMediaListEntry(
          id: \$entryId
          mediaId: \$mediaId
          status: \$status
          progress: \$progress
        ) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
        }
      }
    ''';
    final localEntry = _mediaListEntries[mediaId];
    final remoteData = await _performGraphQl(progressQuery, {
      'mediaId': mediaId,
      'userId': _currentUser!.id,
    });
    final rawRemoteEntry = remoteData['MediaList'];
    final remoteEntry = rawRemoteEntry is Map<String, dynamic>
        ? AnilistMediaListEntry.fromJson(rawRemoteEntry)
        : null;
    final remoteProgress = remoteEntry?.progress ?? 0;
    final safeProgress = progress > remoteProgress ? progress : remoteProgress;
    final savedData = await _performGraphQl(mutation, {
      if (remoteEntry != null) 'entryId': remoteEntry.id,
      'mediaId': mediaId,
      'status':
          (remoteEntry?.status ?? AnilistMediaListStatus.current).apiValue,
      'progress': safeProgress,
    });
    var saved = _readMediaListEntry(savedData, 'SaveMediaListEntry');
    final knownMedia = remoteEntry?.media ?? localEntry?.media;
    if (knownMedia != null) saved = saved.copyWith(media: knownMedia);
    _mediaListEntries[mediaId] = saved;
    _progressErrors.remove(mediaId);
    await _persistMediaListCache();
  }

  Future<void> _executeSetStatusGraphQl(
    int mediaId,
    AnilistMediaListStatus status,
  ) async {
    const mutation = '''
      mutation SaveMangaFollow(
        \$entryId: Int
        \$mediaId: Int
        \$status: MediaListStatus
      ) {
        SaveMediaListEntry(
          id: \$entryId
          mediaId: \$mediaId
          status: \$status
        ) {
          id
          mediaId
          status
          progress
          repeat
          updatedAt
        }
      }
    ''';
    final previous = _mediaListEntries[mediaId];
    final data = await _performGraphQl(mutation, {
      if (previous != null) 'entryId': previous.id,
      'mediaId': mediaId,
      'status': status.apiValue,
    });
    var saved = _readMediaListEntry(data, 'SaveMediaListEntry');
    if (saved.media == null && previous?.media != null) {
      saved = saved.copyWith(media: previous!.media);
    }
    _mediaListEntries[mediaId] = saved;
    _followErrors.remove(mediaId);
    await _persistMediaListCache();
  }

  Future<void> _executeUnfollowGraphQl(int mediaId, int entryId) async {
    const mutation = '''
      mutation RemoveMangaFollow(\$entryId: Int) {
        DeleteMediaListEntry(id: \$entryId) { deleted }
      }
    ''';
    final data = await _performGraphQl(mutation, {'entryId': entryId});
    final deleted = data['DeleteMediaListEntry'];
    if (deleted is! Map<String, dynamic> || deleted['deleted'] != true) {
      throw const AnilistException('AniList n’a pas confirmé le retrait.');
    }
    _mediaListEntries.remove(mediaId);
    _followErrors.remove(mediaId);
    await _persistMediaListCache();
  }

  void _onConnectivityChanged(NetworkStatus status) {
    if (status.isOnline &&
        isAuthenticated &&
        _currentUser != null &&
        _syncQueueSummary.pendingCount > 0) {
      unawaited(drainPendingMutations());
    }
  }

  bool _isRetryableError(Object error) {
    if (error is TimeoutException || error is http.ClientException) return true;
    if (error is AnilistException) {
      if (error.isNetworkError) return true;
      final code = error.statusCode;
      if (code == null) return true;
      return code == 429 || code >= 500;
    }
    return false;
  }

  Future<void> _handleSessionRevoked() async {
    _accessToken = null;
    _currentUser = null;
    _cachedUserId = null;
    _mediaListEntries.clear();
    _followErrors.clear();
    _progressErrors.clear();
    _lastDeferredSyncMessage = null;
    await _tokenStorage.delete();
    await _clearMediaListCache();
    await _libraryRepository?.clearAnilistSessionData();
    await _syncQueueService?.clearAll();
    await _refreshSyncQueueSummary();
    _safeNotifyListeners();
  }

  Future<void> _refreshSyncQueueSummary() async {
    final queue = _syncQueueService;
    if (queue == null) {
      _syncQueueSummary = SyncQueueSummary.empty;
      return;
    }
    _syncQueueSummary = await queue.getSummary();
  }

  Future<void> _loadMediaListCacheForUser(
    SharedPreferences preferences,
    int userId,
  ) async {
    final repo = _libraryRepository;
    if (repo != null) {
      final cached = await repo.getAnilistMediaListCache(userId);
      if (cached.isNotEmpty) {
        _mediaListEntries
          ..clear()
          ..addAll({for (final e in cached) e.mediaId: e});
        return;
      }
    }
    _loadMediaListCache(preferences, userId);
  }

  void _loadMediaListCache(SharedPreferences preferences, int userId) {
    final rawCache = preferences.getString(_mediaListCacheKey);
    if (rawCache == null) return;
    try {
      final decoded = jsonDecode(rawCache);
      if (decoded is! Map<String, dynamic> || decoded['entries'] is! List) {
        return;
      }
      if (_tryReadInt(decoded['userId']) != userId) {
        _mediaListEntries.clear();
        return;
      }
      final cachedEntries = <int, AnilistMediaListEntry>{};
      for (final rawEntry
          in (decoded['entries'] as List).whereType<Map<String, dynamic>>()) {
        final entry = AnilistMediaListEntry.fromCacheJson(rawEntry);
        cachedEntries[entry.mediaId] = entry;
      }
      _mediaListEntries
        ..clear()
        ..addAll(cachedEntries);
    } catch (error) {
      debugPrint('AniList media list cache ignored: $error');
    }
  }

  void _restoreCachedSession(SharedPreferences preferences) {
    final rawCache = preferences.getString(_mediaListCacheKey);
    if (rawCache == null) return;
    try {
      final decoded = jsonDecode(rawCache);
      if (decoded is! Map<String, dynamic>) return;
      final userId = _tryReadInt(decoded['userId']);
      final userName = decoded['userName']?.toString();
      if (userId == null || userName == null || userName.isEmpty) return;
      _currentUser = AnilistUser(
        id: userId,
        name: userName,
        avatarUrl: decoded['avatarUrl']?.toString(),
      );
      _cachedUserId = userId;
      _loadMediaListCache(preferences, userId);
    } catch (error) {
      debugPrint('AniList cached session ignored: $error');
    }
  }

  Future<void> _persistMediaListCache() async {
    final user = _currentUser;
    if (user == null) return;
    try {
      await _libraryRepository?.replaceAnilistMediaListCache(
        userId: user.id,
        entries: _mediaListEntries.values.toList(growable: false),
      );
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _mediaListCacheKey,
        jsonEncode({
          'userId': user.id,
          'userName': user.name,
          if (user.avatarUrl != null) 'avatarUrl': user.avatarUrl,
          'entries': _mediaListEntries.values
              .map((entry) => entry.toCacheJson())
              .toList(growable: false),
        }),
      );
    } catch (error) {
      debugPrint('AniList media list cache write failed: $error');
    }
  }

  Future<void> _clearMediaListCache() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_mediaListCacheKey);
    } catch (error) {
      debugPrint('AniList media list cache cleanup failed: $error');
    }
  }

  PagedMangaResult? _fromCache(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    if (!entry.isValid) {
      _cache.remove(key);
      return null;
    }
    return entry.result;
  }

  Future<PagedMangaResult> _performPagedQuery(
    String query,
    Map<String, dynamic> variables, {
    String? cacheKey,
  }) async {
    if (cacheKey != null) {
      final cached = _fromCache(cacheKey);
      if (cached != null) return cached;
    }

    final data = await _performGraphQl(query, variables);
    final page = data['Page'];
    if (page is! Map<String, dynamic>) {
      throw const AnilistException('Réponse AniList incomplète.');
    }
    final media = page['media'];
    if (media is! List) {
      throw const AnilistException('Liste de mangas AniList invalide.');
    }
    final pageInfo = page['pageInfo'];
    final result = (
      items: media
          .whereType<Map<String, dynamic>>()
          .map(AnilistManga.fromJson)
          .toList(growable: false),
      hasNextPage: pageInfo is Map<String, dynamic>
          ? pageInfo['hasNextPage'] == true
          : false,
    );
    if (cacheKey != null) _cache[cacheKey] = _CacheEntry(result);
    return result;
  }

  Future<Map<String, dynamic>> _performGraphQl(
    String query,
    Map<String, dynamic> variables, {
    String? overrideToken,
  }) async {
    http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: _buildHeaders(overrideToken: overrideToken),
            body: jsonEncode({'query': query, 'variables': variables}),
          )
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const AnilistException(
        'AniList ne répond pas. Réessayez plus tard.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const AnilistException(
        'Connexion à AniList impossible.',
        isNetworkError: true,
      );
    }

    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      payload = decoded;
    } on FormatException {
      throw AnilistException(
        'Réponse AniList invalide.',
        statusCode: response.statusCode,
      );
    }

    final errors = payload['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      final message = first is Map<String, dynamic>
          ? first['message']?.toString()
          : null;
      throw AnilistException(
        message ?? 'AniList a refusé la requête.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final retryAfter = int.tryParse(
        response.headers['retry-after']?.trim() ?? '',
      );
      final message = response.statusCode == 429
          ? 'Limite de requêtes AniList atteinte. Réessayez dans un instant.'
          : 'Erreur AniList (${response.statusCode}).';
      throw AnilistException(
        message,
        statusCode: response.statusCode,
        retryAfterSeconds: retryAfter,
      );
    }
    final data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw const AnilistException('Données AniList absentes.');
    }
    return data;
  }

  Map<String, String> _buildHeaders({String? overrideToken}) {
    final token = overrideToken ?? _accessToken;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token?.isNotEmpty == true) 'Authorization': 'Bearer $token',
    };
  }

  static int _readInt(Object? value, {required String field}) {
    final parsed = _tryReadInt(value);
    if (parsed == null) {
      throw AnilistException('Champ AniList invalide : $field.');
    }
    return parsed;
  }

  static int? _tryReadInt(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectivitySubscription?.cancel();
    if (_ownsClient) _client.close();
    super.dispose();
  }
}

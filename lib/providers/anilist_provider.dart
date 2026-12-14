import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnilistUser {
  const AnilistUser({required this.id, required this.name, this.avatarUrl});

  final int id;
  final String name;
  final String? avatarUrl;
}

class AnilistException implements Exception {
  const AnilistException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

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
    this.requestTimeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _tokenStorage = tokenStorage ?? SecureTokenStorage() {
    initialized = _loadToken();
  }

  static final Uri _endpoint = Uri.parse('https://graphql.anilist.co');
  static const int _defaultPerPage = 20;
  static const _legacyTokenKey = 'anilist_token';
  static const _mediaListCacheKey = 'anilist_media_list_v1';

  final http.Client _client;
  final bool _ownsClient;
  final TokenStorage _tokenStorage;
  final Duration requestTimeout;
  final Map<String, _CacheEntry> _cache = {};
  final Map<int, AnilistMediaListEntry> _mediaListEntries = {};
  final Set<int> _mutatingMediaIds = {};
  final Map<int, String> _followErrors = {};
  final Map<int, String> _progressErrors = {};

  late final Future<void> initialized;

  String? _accessToken;
  AnilistUser? _currentUser;
  String? _authenticationError;
  bool _isLoadingAuthentication = true;
  bool _isSyncingMediaList = false;
  String? _mediaListSyncError;
  bool _disposed = false;

  bool get isAuthenticated => _accessToken?.isNotEmpty == true;
  bool get isLoadingAuthentication => _isLoadingAuthentication;
  String? get authenticationError => _authenticationError;
  AnilistUser? get currentUser => _currentUser;
  bool get isSyncingMediaList => _isSyncingMediaList;
  String? get mediaListSyncError => _mediaListSyncError;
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
        await _fetchCurrentUser();
        if (_currentUser != null) {
          _loadMediaListCache(preferences, _currentUser!.id);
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
    _authenticationError = null;
    _currentUser = null;
    _mediaListEntries.clear();
    _mutatingMediaIds.clear();
    _followErrors.clear();
    _progressErrors.clear();
    _mediaListSyncError = null;
    _isSyncingMediaList = false;
    _accessToken = cleanToken.isEmpty ? null : cleanToken;
    _isLoadingAuthentication = cleanToken.isNotEmpty;
    _safeNotifyListeners();

    if (cleanToken.isEmpty) {
      await _tokenStorage.delete();
      await _clearMediaListCache();
      _isLoadingAuthentication = false;
      _safeNotifyListeners();
      return;
    }

    await _tokenStorage.write(cleanToken);
    await _fetchCurrentUser();
    if (_currentUser != null) {
      final preferences = await SharedPreferences.getInstance();
      _loadMediaListCache(preferences, _currentUser!.id);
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
      _currentUser = AnilistUser(
        id: _readInt(viewer['id'], field: 'Viewer.id'),
        name: viewer['name']?.toString() ?? 'Utilisateur AniList',
        avatarUrl: avatar is Map<String, dynamic>
            ? (avatar['large'] ?? avatar['medium'])?.toString()
            : null,
      );
      _authenticationError = null;
    } on AnilistException catch (error) {
      if (_accessToken != requestedToken) return;
      _authenticationError = error.message;
      if (error.statusCode == 401) {
        _accessToken = null;
        _currentUser = null;
        _mediaListEntries.clear();
        await _tokenStorage.delete();
        await _clearMediaListCache();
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

  Future<PagedMangaResult> searchManga({
    String? search,
    String? genre,
    int page = 1,
  }) {
    const query = '''
      query SearchManga(\$search: String, \$genre: String, \$page: Int, \$perPage: Int) {
        Page(page: \$page, perPage: \$perPage) {
          pageInfo { hasNextPage }
          media(search: \$search, genre: \$genre, type: MANGA, sort: [POPULARITY_DESC]) {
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
    final variables = <String, dynamic>{
      'page': page,
      'perPage': _defaultPerPage,
      if (search?.trim().isNotEmpty == true) 'search': search!.trim(),
      if (genre?.trim().isNotEmpty == true) 'genre': genre!.trim(),
    };
    return _performPagedQuery(query, variables);
  }

  Future<bool> syncMediaList() async {
    final user = _currentUser;
    final requestedToken = _accessToken;
    if (user == null || requestedToken == null || _isSyncingMediaList) {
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
      _loadMediaListCache(preferences, userId);
    } catch (error) {
      debugPrint('AniList cached session ignored: $error');
    }
  }

  Future<void> _persistMediaListCache() async {
    final user = _currentUser;
    if (user == null) return;
    try {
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
      );
    } on http.ClientException {
      throw const AnilistException('Connexion à AniList impossible.');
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
      final message = response.statusCode == 429
          ? 'Limite de requêtes AniList atteinte. Réessayez dans un instant.'
          : 'Erreur AniList (${response.statusCode}).';
      throw AnilistException(message, statusCode: response.statusCode);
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
    if (_ownsClient) _client.close();
    super.dispose();
  }
}

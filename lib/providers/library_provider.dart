import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/reading_progress.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/download_manager_mixin.dart';
import 'package:manga_app/services/download_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:manga_app/domain/models/manual_association.dart';
export 'package:manga_app/domain/models/reading_progress.dart';

class LibraryProvider extends ChangeNotifier with DownloadManagerMixin {
  LibraryProvider({
    http.Client? client,
    DownloadStorage? downloadStorage,
    LibraryRepository? libraryRepository,
    this.downloadTimeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _downloadStorage = downloadStorage ?? const DownloadStorage(),
       // ignore: prefer_initializing_formals
       _libraryRepository = libraryRepository {
    initialized = _init();
  }

  static const _historyKey = 'reading_history_v3';
  static const _lastReadKey = 'last_read_chapter_v3';
  static const _lastReadDataKey = 'last_read_data_v5';
  static const _favoriteAddedAtKey = 'favorites_added_at_v1';

  final http.Client _client;
  final bool _ownsClient;
  final DownloadStorage _downloadStorage;
  final LibraryRepository? _libraryRepository;
  @override
  final Duration downloadTimeout;

  @override
  DownloadStorage get downloadStorage => _downloadStorage;
  @override
  http.Client get client => _client;
  @override
  SharedPreferences? get preferences => _preferences;

  late final Future<void> initialized;
  SharedPreferences? _preferences;
  bool _isInitialized = false;
  String? _initializationError;
  bool _disposed = false;

  final Map<String, AnilistManga> _favorites = {};
  final Map<String, DateTime> _favoriteAddedAt = {};
  final Set<String> _mutedNotificationMangaIds = <String>{};
  Map<int, LibrarySortMetrics> _driftSortMetrics = {};
  Map<int, double> _latestKnownChapterNumbers = {};
  Map<String, Set<String>> _readingHistory = {};
  Map<String, ChapterReadingProgress> _lastReadData = {};
  Map<String, ManualAssociation> _manualLinks = {};
  bool _isWebtoonMode = false;
  List<AnilistManga> _recentlyRead = [];
  String _chapterSortOrder = 'descending';

  bool get isInitialized => _isInitialized;
  String? get initializationError => _initializationError;
  @override
  bool get areDownloadsSupported => _downloadStorage.isSupported;
  bool get isWebtoonMode => _isWebtoonMode;
  String get chapterSortOrder => _chapterSortOrder;
  List<AnilistManga> get recentlyReadMangas => List.unmodifiable(_recentlyRead);
  List<AnilistManga> get favoriteMangas => List.unmodifiable(_favorites.values);
  List<AnilistManga> get downloadedMangas => List.unmodifiable(
    offlineDownloads.values.map((download) => download.manga),
  );

  Future<void> _init() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _preferences = preferences;
      _loadFavorites(preferences);
      _loadHistory(preferences);
      _loadLastRead(preferences);
      _loadManualLinks(preferences);
      await initDownloadManager();
      await validateDownloads(); // Added
      _loadRecentlyRead(preferences);
      _loadFavoriteAddedAt(preferences);
      _mutedNotificationMangaIds
        ..clear()
        ..addAll(
          preferences.getStringList('muted_notification_manga_ids_v1') ??
              const <String>[],
        );
      if (_libraryRepository != null) {
        _driftSortMetrics = await _libraryRepository.getSortMetrics();
        _latestKnownChapterNumbers = await _libraryRepository
            .getLatestKnownChapterNumbers();
      }
      _isWebtoonMode = preferences.getBool('is_webtoon_mode') ?? false;
      _chapterSortOrder =
          preferences.getString('chapter_sort_order') ?? 'descending';
    } catch (error) {
      _initializationError =
          'Certaines données locales n’ont pas pu être chargées.';
      debugPrint('Library initialization failed: $error');
    } finally {
      _isInitialized = true;
      _safeNotifyListeners();
    }
  }

  void _loadFavorites(SharedPreferences preferences) {
    for (final item
        in preferences.getStringList('favorites_v2') ?? const <String>[]) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is! Map<String, dynamic>) continue;
        final manga = AnilistManga.fromLocalJson(decoded);
        _favorites[manga.id.toString()] = manga;
      } catch (error) {
        debugPrint('Favorite ignored because it is invalid: $error');
      }
    }
  }

  void _loadHistory(SharedPreferences preferences) {
    try {
      final current = preferences.getString(_historyKey);
      if (current != null) {
        final decoded = jsonDecode(current);
        if (decoded is Map<String, dynamic>) {
          _readingHistory = decoded.map(
            (key, value) => MapEntry(
              key,
              (value as List? ?? const [])
                  .map((entry) => entry.toString())
                  .toSet(),
            ),
          );
          return;
        }
      }

      final previous =
          preferences.getString('reading_history_v2') ??
          preferences.getString('reading_history');
      if (previous == null) return;
      final decoded = jsonDecode(previous);
      if (decoded is! Map<String, dynamic>) return;
      _readingHistory = decoded.map((key, value) {
        final values = value is List ? value : [value];
        return MapEntry(
          key,
          values.map((entry) => 'legacy_index:$entry').toSet(),
        );
      });
    } catch (error) {
      debugPrint('Reading history ignored because it is invalid: $error');
    }
  }

  void _loadLastRead(SharedPreferences preferences) {
    try {
      final current = preferences.getString(_lastReadDataKey);
      if (current != null) {
        final decoded = jsonDecode(current);
        if (decoded is Map<String, dynamic>) {
          _lastReadData = decoded.map(
            (key, value) => MapEntry(
              key,
              ChapterReadingProgress.fromJson(
                Map<String, dynamic>.from(value as Map),
              ),
            ),
          );
          return;
        }
      }

      final v4 = preferences.getString('last_read_data_v4');
      if (v4 != null) {
        final decoded = jsonDecode(v4);
        if (decoded is Map<String, dynamic>) {
          _lastReadData = decoded.map((key, value) {
            final map = Map<String, dynamic>.from(value as Map);
            map['mangaId'] = key;
            return MapEntry(key, ChapterReadingProgress.fromJson(map));
          });
          return;
        }
      }

      final v3 = preferences.getString(_lastReadKey);
      if (v3 != null) {
        final decoded = jsonDecode(v3);
        if (decoded is Map<String, dynamic>) {
          _lastReadData = decoded.map((key, value) {
            return MapEntry(
              key,
              ChapterReadingProgress(
                mangaId: key,
                chapterId: value.toString(),
                pageIndex: 1,
                updatedAt: DateTime.now(),
              ),
            );
          });
          return;
        }
      }

      final previous = preferences.getString('last_read_chapter');
      if (previous == null) return;
      final decoded = jsonDecode(previous);
      if (decoded is Map<String, dynamic>) {
        _lastReadData = decoded.map((key, value) {
          return MapEntry(
            key,
            ChapterReadingProgress(
              mangaId: key,
              chapterId: 'legacy_index:$value',
              pageIndex: 1,
              updatedAt: DateTime.now(),
            ),
          );
        });
      }
    } catch (error) {
      debugPrint('Last-read data ignored because it is invalid: $error');
    }
  }

  void _loadManualLinks(SharedPreferences preferences) {
    try {
      final raw = preferences.getString('manual_links');
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final links = <String, ManualAssociation>{};
        for (final entry in decoded.entries) {
          final key = entry.key;
          final value = entry.value;
          if (value is String) {
            links[key] = ManualAssociation(title: value);
          } else if (value is Map<String, dynamic>) {
            links[key] = ManualAssociation.fromJson(value);
          }
        }
        _manualLinks = links;
      }
    } catch (error) {
      debugPrint('Manual links ignored because they are invalid: $error');
    }
  }

  void _loadRecentlyRead(SharedPreferences preferences) {
    for (final item
        in preferences.getStringList('recently_read') ?? const <String>[]) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          _recentlyRead.add(AnilistManga.fromLocalJson(decoded));
        }
      } catch (error) {
        debugPrint('Recent item ignored because it is invalid: $error');
      }
    }
  }

  Future<void> saveRecentlyRead(AnilistManga manga) async {
    await initialized;
    _recentlyRead.removeWhere((item) => item.id == manga.id);
    _recentlyRead.insert(0, manga);
    if (_recentlyRead.length > 10) {
      _recentlyRead = _recentlyRead.take(10).toList(growable: false);
    }
    await _preferences?.setStringList(
      'recently_read',
      _recentlyRead.map((item) => jsonEncode(item.toJson())).toList(),
    );
    _safeNotifyListeners();
  }

  void _loadFavoriteAddedAt(SharedPreferences preferences) {
    try {
      final raw = preferences.getString(_favoriteAddedAtKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        for (final entry in decoded.entries) {
          final millis = switch (entry.value) {
            int v => v,
            num v => v.toInt(),
            String v => int.tryParse(v),
            _ => null,
          };
          if (millis != null) {
            _favoriteAddedAt[entry.key] = DateTime.fromMillisecondsSinceEpoch(
              millis,
              isUtc: true,
            );
          }
        }
      }
    } catch (error) {
      debugPrint('Favorite timestamps ignored: $error');
    }
  }

  Future<void> _persistFavoriteAddedAt() async {
    await _preferences?.setString(
      _favoriteAddedAtKey,
      jsonEncode({
        for (final entry in _favoriteAddedAt.entries)
          entry.key: entry.value.toUtc().millisecondsSinceEpoch,
      }),
    );
  }

  DateTime? getLastReadAt(int mangaId) {
    final local = _lastReadData[mangaId.toString()]?.updatedAt;
    final drift = _driftSortMetrics[mangaId]?.lastReadAt;
    if (local == null) return drift;
    if (drift == null) return local;
    return local.isAfter(drift) ? local : drift;
  }

  DateTime? getLastUpdatedAt(int mangaId) {
    final drift = _driftSortMetrics[mangaId]?.lastUpdatedAt;
    final lastRead = getLastReadAt(mangaId);
    final added = getFavoriteAddedAt(mangaId);
    DateTime? latest = drift;
    if (lastRead != null && (latest == null || lastRead.isAfter(latest))) {
      latest = lastRead;
    }
    if (added != null && (latest == null || added.isAfter(latest))) {
      latest = added;
    }
    return latest;
  }

  DateTime? getFavoriteAddedAt(int mangaId) {
    return _favoriteAddedAt[mangaId.toString()] ??
        _driftSortMetrics[mangaId]?.addedAt;
  }

  int getDownloadedBytesForManga(int mangaId) {
    final mem = offlineDownloads[mangaId.toString()]?.totalSize ?? 0;
    final drift = _driftSortMetrics[mangaId]?.downloadedBytes ?? 0;
    return mem > drift ? mem : drift;
  }

  Future<void> deleteAllDownloadsForManga(String mangaId) async {
    await initialized;
    final chapters = List<MangaChapter>.of(downloadedChaptersFor(mangaId));
    for (final chapter in chapters) {
      await deleteDownloadedChapter(mangaId, chapter);
    }
    offlineDownloads.remove(mangaId);
    await persistOfflineDownloads();
    final numericId = int.tryParse(mangaId);
    if (numericId != null && _libraryRepository != null) {
      await _libraryRepository.deleteDownloadedChaptersForManga(numericId);
      _driftSortMetrics = await _libraryRepository.getSortMetrics();
    }
    _safeNotifyListeners();
  }

  bool isFavorite(String mangaId) => _favorites.containsKey(mangaId);

  bool isMangaNotificationsMuted(int mangaId) =>
      _mutedNotificationMangaIds.contains(mangaId.toString());

  Future<void> setMangaNotificationsEnabled(
    AnilistManga manga,
    bool enabled,
  ) async {
    await initialized;
    final key = manga.id.toString();
    if (enabled) {
      _mutedNotificationMangaIds.remove(key);
    } else {
      _mutedNotificationMangaIds.add(key);
    }
    await _preferences?.setStringList(
      'muted_notification_manga_ids_v1',
      _mutedNotificationMangaIds.toList(growable: false),
    );
    if (_libraryRepository != null) {
      await _libraryRepository.setFavoriteNotificationsEnabled(
        manga.id,
        enabled,
      );
    }
    _safeNotifyListeners();
  }

  Future<void> toggleFavorite(AnilistManga manga) async {
    await initialized;
    final mangaId = manga.id.toString();
    final now = DateTime.now().toUtc();
    if (_favorites.containsKey(mangaId)) {
      _favorites.remove(mangaId);
      _favoriteAddedAt.remove(mangaId);
      if (_libraryRepository != null) {
        await _libraryRepository.removeFavorite(manga.id);
      }
    } else {
      _favorites[mangaId] = manga;
      _favoriteAddedAt[mangaId] = now;
      if (_libraryRepository != null) {
        await _libraryRepository.addFavorite(manga, addedAt: now);
      }
    }
    await _preferences?.setStringList(
      'favorites_v2',
      _favorites.values.map((item) => jsonEncode(item.toJson())).toList(),
    );
    await _persistFavoriteAddedAt();
    if (_libraryRepository != null) {
      _driftSortMetrics = await _libraryRepository.getSortMetrics();
    }
    _safeNotifyListeners();
  }

  String? getLastReadChapterLabel(String mangaId) {
    final value = _lastReadData[mangaId]?.chapterId;
    if (value == null) return null;
    return value.startsWith('legacy_index:')
        ? value.substring('legacy_index:'.length)
        : value;
  }

  int getLastReadPage(String mangaId) {
    return _lastReadData[mangaId]?.pageIndex ?? 1;
  }

  /// Dernier numéro de chapitre connu (veille Slice 5), pour `+N nouv.`.
  double? latestKnownChapterNumber(int mangaId) =>
      _latestKnownChapterNumbers[mangaId];

  /// Recharge les numéros connus après une vérification de nouveautés.
  Future<void> refreshLatestKnownChapterNumbers() async {
    final repository = _libraryRepository;
    if (repository == null) return;
    _latestKnownChapterNumbers = await repository
        .getLatestKnownChapterNumbers();
    _safeNotifyListeners();
  }

  ChapterReadingProgress? getReadingProgress(String mangaId) {
    return _lastReadData[mangaId];
  }

  MangaChapter? resolveLastReadChapter(
    String mangaId,
    List<MangaChapter> chapters,
  ) {
    final value = _lastReadData[mangaId]?.chapterId;
    if (value == null) return null;
    if (value.startsWith('legacy_index:')) {
      final index = int.tryParse(value.substring('legacy_index:'.length));
      if (index == null) return null;
      return chapters
          .where((chapter) => chapter.sourceIndex == index)
          .firstOrNull;
    }
    return chapters.where((chapter) => chapter.id == value).firstOrNull;
  }

  bool hasReadChapter(String mangaId, MangaChapter chapter) {
    final entries = _readingHistory[mangaId];
    return entries?.contains(chapter.id) == true ||
        entries?.contains('legacy_index:${chapter.sourceIndex}') == true;
  }

  Timer? _progressDebounce;

  Future<void> markChapterOpened(String mangaId, MangaChapter chapter) async {
    await initialized;
    final existing = _lastReadData[mangaId];
    if (existing == null || existing.chapterId != chapter.id) {
      _lastReadData[mangaId] = ChapterReadingProgress(
        mangaId: mangaId,
        chapterId: chapter.id,
        pageIndex: 1,
        completed: hasReadChapter(mangaId, chapter),
        updatedAt: DateTime.now(),
      );
      await _persistLastRead();
      _safeNotifyListeners();
    }
  }

  void updateReadingProgress(
    String mangaId,
    MangaChapter chapter,
    int pageIndex, {
    double pageOffsetFraction = 0.0,
    double chapterProgress = 0.0,
    bool forcePersist = false,
  }) {
    final existing = _lastReadData[mangaId];
    final isCompleted = existing?.completed ?? hasReadChapter(mangaId, chapter);
    _lastReadData[mangaId] = ChapterReadingProgress(
      mangaId: mangaId,
      chapterId: chapter.id,
      pageIndex: pageIndex,
      pageOffsetFraction: pageOffsetFraction,
      chapterProgress: chapterProgress,
      completed: isCompleted,
      updatedAt: DateTime.now(),
    );

    _progressDebounce?.cancel();
    if (forcePersist) {
      _persistLastRead();
      _safeNotifyListeners();
    } else {
      _progressDebounce = Timer(const Duration(milliseconds: 500), () {
        _persistLastRead();
        _safeNotifyListeners();
      });
    }
  }

  void forcePersistLastRead() {
    _progressDebounce?.cancel();
    _persistLastRead();
  }

  Future<void> resetChapterProgress(
    String mangaId,
    MangaChapter chapter,
  ) async {
    await initialized;
    _readingHistory[mangaId]?.remove(chapter.id);
    _readingHistory[mangaId]?.remove('legacy_index:${chapter.sourceIndex}');
    if (_lastReadData[mangaId]?.chapterId == chapter.id) {
      _lastReadData[mangaId] = ChapterReadingProgress(
        mangaId: mangaId,
        chapterId: chapter.id,
        pageIndex: 1,
        pageOffsetFraction: 0.0,
        chapterProgress: 0.0,
        completed: false,
        updatedAt: DateTime.now(),
      );
    }
    await Future.wait([_persistHistory(), _persistLastRead()]);
    _safeNotifyListeners();
  }

  Future<void> markChapterRead(String mangaId, MangaChapter chapter) async {
    await initialized;
    _readingHistory.putIfAbsent(mangaId, () => <String>{}).add(chapter.id);

    _lastReadData[mangaId] = ChapterReadingProgress(
      mangaId: mangaId,
      chapterId: chapter.id,
      pageIndex: chapter.pageUrls.isNotEmpty ? chapter.pageUrls.length : 1,
      pageOffsetFraction: 0.0,
      chapterProgress: 1.0,
      completed: true,
      updatedAt: DateTime.now(),
    );
    await Future.wait([_persistHistory(), _persistLastRead()]);
    _safeNotifyListeners();

    final autoCleanupMode = _preferences?.getInt('auto_cleanup_mode') ?? 0;
    if (autoCleanupMode == 1 && isChapterDownloaded(mangaId, chapter)) {
      await deleteDownloadedChapter(mangaId, chapter);
    }
  }

  Future<void> _persistHistory() =>
      _preferences?.setString(
        _historyKey,
        jsonEncode(
          _readingHistory.map(
            (key, value) => MapEntry(key, value.toList(growable: false)),
          ),
        ),
      ) ??
      Future.value();

  Future<void> _persistLastRead() =>
      _preferences?.setString(
        _lastReadDataKey,
        jsonEncode(_lastReadData.map((k, v) => MapEntry(k, v.toJson()))),
      ) ??
      Future.value();

  ManualAssociation? getManualLink(String mangaId) => _manualLinks[mangaId];

  Future<void> saveManualLink(String mangaId, String sourceTitle) async {
    await initialized;
    _manualLinks[mangaId] = ManualAssociation(title: sourceTitle.trim());
    await _preferences?.setString(
      'manual_links',
      jsonEncode(_manualLinks.map((k, v) => MapEntry(k, v.toJson()))),
    );
    _safeNotifyListeners();
  }

  Future<void> saveDetailedManualLink(
    String mangaId,
    ManualAssociation association,
  ) async {
    await initialized;
    _manualLinks[mangaId] = association;
    await _preferences?.setString(
      'manual_links',
      jsonEncode(_manualLinks.map((k, v) => MapEntry(k, v.toJson()))),
    );
    _safeNotifyListeners();
  }

  Future<void> deleteManualLink(String mangaId) async {
    await initialized;
    _manualLinks.remove(mangaId);
    await _preferences?.setString(
      'manual_links',
      jsonEncode(_manualLinks.map((k, v) => MapEntry(k, v.toJson()))),
    );
    _safeNotifyListeners();
  }

  Future<void> toggleWebtoonMode() async {
    await initialized;
    _isWebtoonMode = !_isWebtoonMode;
    if (_preferences != null) {
      await _preferences!.setBool('is_webtoon_mode', _isWebtoonMode);
    }
    _safeNotifyListeners();
  }

  Future<void> setChapterSortOrder(String order) async {
    await initialized;
    _chapterSortOrder = order;
    if (_preferences != null) {
      await _preferences!.setString('chapter_sort_order', _chapterSortOrder);
    }
    _safeNotifyListeners();
  }

  void _safeNotifyListeners() {
    if (_disposed) return;
    Future.microtask(() {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    if (_ownsClient) _client.close();
    super.dispose();
  }
}

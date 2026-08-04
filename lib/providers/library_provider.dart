import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/download_manager_mixin.dart';
import 'package:manga_app/services/download_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManualAssociation {
  const ManualAssociation({
    required this.title,
    this.fichePath,
    this.readerPath,
    this.language,
  });

  final String title;
  final String? fichePath;
  final String? readerPath;
  final String? language;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (fichePath != null) 'fichePath': fichePath,
        if (readerPath != null) 'readerPath': readerPath,
        if (language != null) 'language': language,
      };

  factory ManualAssociation.fromJson(Map<String, dynamic> json) {
    return ManualAssociation(
      title: json['title']?.toString() ?? '',
      fichePath: json['fichePath']?.toString(),
      readerPath: json['readerPath']?.toString(),
      language: json['language']?.toString(),
    );
  }
}

class ChapterReadingProgress {
  const ChapterReadingProgress({
    required this.mangaId,
    required this.chapterId,
    required this.pageIndex,
    this.pageOffsetFraction = 0.0,
    this.chapterProgress = 0.0,
    this.completed = false,
    required this.updatedAt,
  });

  final String mangaId;
  final String chapterId;
  final int pageIndex;
  final double pageOffsetFraction;
  final double chapterProgress;
  final bool completed;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'mangaId': mangaId,
        'chapterId': chapterId,
        'pageIndex': pageIndex,
        'pageOffsetFraction': pageOffsetFraction,
        'chapterProgress': chapterProgress,
        'completed': completed,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChapterReadingProgress.fromJson(Map<String, dynamic> json) {
    return ChapterReadingProgress(
      mangaId: json['mangaId']?.toString() ?? '',
      chapterId: json['chapterId']?.toString() ?? '',
      pageIndex: json['pageIndex'] as int? ?? (json['page'] as int? ?? 1),
      pageOffsetFraction: (json['pageOffsetFraction'] as num?)?.toDouble() ?? 0.0,
      chapterProgress: (json['chapterProgress'] as num?)?.toDouble() ?? 0.0,
      completed: json['completed'] as bool? ?? false,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class LibraryProvider extends ChangeNotifier with DownloadManagerMixin {
  LibraryProvider({
    http.Client? client,
    DownloadStorage? downloadStorage,
    this.downloadTimeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _downloadStorage = downloadStorage ?? const DownloadStorage() {
    initialized = _init();
  }

  static const _historyKey = 'reading_history_v3';
  static const _lastReadKey = 'last_read_chapter_v3';
  static const _lastReadDataKey = 'last_read_data_v5';

  final http.Client _client;
  final bool _ownsClient;
  final DownloadStorage _downloadStorage;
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
    for (final item in preferences.getStringList('favorites_v2') ?? const []) {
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
              ChapterReadingProgress.fromJson(Map<String, dynamic>.from(value as Map)),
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
    for (final item in preferences.getStringList('recently_read') ?? const []) {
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

  bool isFavorite(String mangaId) => _favorites.containsKey(mangaId);

  Future<void> toggleFavorite(AnilistManga manga) async {
    await initialized;
    final mangaId = manga.id.toString();
    if (_favorites.containsKey(mangaId)) {
      _favorites.remove(mangaId);
    } else {
      _favorites[mangaId] = manga;
    }
    await _preferences?.setStringList(
      'favorites_v2',
      _favorites.values.map((item) => jsonEncode(item.toJson())).toList(),
    );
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
  
  Future<void> resetChapterProgress(String mangaId, MangaChapter chapter) async {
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
        jsonEncode(
          _lastReadData.map((k, v) => MapEntry(k, v.toJson())),
        ),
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

  Future<void> saveDetailedManualLink(String mangaId, ManualAssociation association) async {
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

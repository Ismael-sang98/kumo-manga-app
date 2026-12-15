import 'package:flutter/material.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/domain/services/reading_direction_resolver.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:manga_app/domain/models/reader_settings.dart'
    show ImageFitMode, ReadingDirection;

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({this.repository}) {
    initialized = _load();
  }

  /// Miroir Drift `app_settings` des surcharges par œuvre (optionnel).
  final SettingsRepository? repository;
  final Map<int, ReadingDirection> _mangaDirectionOverrides = {};

  late final Future<void> initialized;
  SharedPreferences? _preferences;
  bool _disposed = false;

  ThemeMode _themeMode = ThemeMode.dark;
  bool _changedByUser = false;

  // Download settings
  int _autoCleanupMode = 0; // 0: disabled, 1: after_read, 2: delayed
  int _keepLastChapters = 0; // 0: keep all
  bool _downloadWifiOnly = false;
  int _maxStorageLimitGB = 0; // 0: unlimited

  // Reader settings
  ReadingDirection _readingDirection = ReadingDirection.rtl;
  ImageFitMode _imageFit = ImageFitMode.contain;
  double _webtoonSpacing = 0.0;
  bool _immersiveMode = true;

  // Chapter update notifications (opt-in)
  bool _chapterNotificationsEnabled = false;
  int _chapterCheckIntervalHours = 12; // 0: disabled, 6, 12, 24

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  int get autoCleanupMode => _autoCleanupMode;
  int get keepLastChapters => _keepLastChapters;
  bool get downloadWifiOnly => _downloadWifiOnly;
  int get maxStorageLimitGB => _maxStorageLimitGB;

  ReadingDirection get readingDirection => _readingDirection;
  ImageFitMode get imageFit => _imageFit;
  double get webtoonSpacing => _webtoonSpacing;
  bool get immersiveMode => _immersiveMode;

  bool get chapterNotificationsEnabled => _chapterNotificationsEnabled;
  int get chapterCheckIntervalHours => _chapterCheckIntervalHours;

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    _preferences = preferences;

    _autoCleanupMode = preferences.getInt('auto_cleanup_mode') ?? 0;
    _keepLastChapters = preferences.getInt('keep_last_chapters') ?? 0;
    _downloadWifiOnly = preferences.getBool('download_wifi_only') ?? false;
    _maxStorageLimitGB = preferences.getInt('max_storage_limit_gb') ?? 0;

    _readingDirection =
        ReadingDirection.values[preferences.getInt('reading_direction') ??
            ReadingDirection.rtl.index];
    _imageFit = ImageFitMode
        .values[preferences.getInt('image_fit') ?? ImageFitMode.contain.index];
    _webtoonSpacing = preferences.getDouble('webtoon_spacing') ?? 0.0;
    _immersiveMode = preferences.getBool('immersive_mode') ?? true;
    _chapterNotificationsEnabled =
        preferences.getBool('chapter_notifications_enabled') ?? false;
    _chapterCheckIntervalHours =
        preferences.getInt('chapter_check_interval_hours') ?? 12;

    for (final key in preferences.getKeys()) {
      if (!key.startsWith(readerDirectionMangaKeyPrefix)) continue;
      final mangaId = int.tryParse(
        key.substring(readerDirectionMangaKeyPrefix.length),
      );
      final stored = preferences.getString(key);
      if (mangaId != null && stored != null) {
        _mangaDirectionOverrides[mangaId] = ReadingDirection.fromStorage(
          stored,
        );
      }
    }

    if (_changedByUser) return;
    final isDark = preferences.getBool('is_dark_mode') ?? true;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _safeNotifyListeners();
  }

  Future<void> toggleTheme() async {
    _changedByUser = true;
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    _safeNotifyListeners();
    await _preferences?.setBool('is_dark_mode', isDark);
  }

  Future<void> setAutoCleanupMode(int mode) async {
    _autoCleanupMode = mode;
    _safeNotifyListeners();
    await _preferences?.setInt('auto_cleanup_mode', mode);
  }

  Future<void> setKeepLastChapters(int count) async {
    _keepLastChapters = count;
    _safeNotifyListeners();
    await _preferences?.setInt('keep_last_chapters', count);
  }

  Future<void> setDownloadWifiOnly(bool wifiOnly) async {
    _downloadWifiOnly = wifiOnly;
    _safeNotifyListeners();
    await _preferences?.setBool('download_wifi_only', wifiOnly);
  }

  Future<void> setMaxStorageLimitGB(int limit) async {
    _maxStorageLimitGB = limit;
    _safeNotifyListeners();
    await _preferences?.setInt('max_storage_limit_gb', limit);
  }

  Future<void> setReadingDirection(ReadingDirection direction) async {
    _readingDirection = direction;
    _safeNotifyListeners();
    await _preferences?.setInt('reading_direction', direction.index);
  }

  /// Sens de lecture effectif d'une œuvre (surcharge > format > global).
  ReadingDirection directionFor(AnilistManga manga) => resolveReadingDirection(
    globalDefault: _readingDirection,
    override: _mangaDirectionOverrides[manga.id],
    countryOfOrigin: manga.countryOfOrigin,
    format: manga.format,
  );

  bool hasDirectionOverride(int mangaId) =>
      _mangaDirectionOverrides.containsKey(mangaId);

  /// Mémorise un choix manuel du lecteur pour ce manga uniquement.
  Future<void> setMangaReadingDirection(
    int mangaId,
    ReadingDirection direction,
  ) async {
    _mangaDirectionOverrides[mangaId] = direction;
    _safeNotifyListeners();
    final key = readerDirectionMangaKey(mangaId);
    await _preferences?.setString(key, direction.storageValue);
    await repository?.setString(key, direction.storageValue);
  }

  /// Revient à la détection automatique du format pour ce manga.
  Future<void> clearMangaReadingDirection(int mangaId) async {
    if (_mangaDirectionOverrides.remove(mangaId) == null) return;
    _safeNotifyListeners();
    final key = readerDirectionMangaKey(mangaId);
    await _preferences?.remove(key);
    await repository?.remove(key);
  }

  Future<void> setImageFit(ImageFitMode fit) async {
    _imageFit = fit;
    _safeNotifyListeners();
    await _preferences?.setInt('image_fit', fit.index);
  }

  Future<void> setWebtoonSpacing(double spacing) async {
    _webtoonSpacing = spacing;
    _safeNotifyListeners();
    await _preferences?.setDouble('webtoon_spacing', spacing);
  }

  Future<void> setImmersiveMode(bool immersive) async {
    _immersiveMode = immersive;
    _safeNotifyListeners();
    await _preferences?.setBool('immersive_mode', immersive);
  }

  Future<void> setChapterNotificationsEnabled(bool enabled) async {
    _chapterNotificationsEnabled = enabled;
    _safeNotifyListeners();
    await _preferences?.setBool('chapter_notifications_enabled', enabled);
  }

  Future<void> setChapterCheckIntervalHours(int hours) async {
    _chapterCheckIntervalHours = hours;
    _safeNotifyListeners();
    await _preferences?.setInt('chapter_check_interval_hours', hours);
  }

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

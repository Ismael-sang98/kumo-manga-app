import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/manga_sama_provider.dart';

class SettingsRepository {
  const SettingsRepository(this._database);

  static const keyThemeMode = 'theme_mode';
  static const keyReadingDirection = 'reading_direction';
  static const keyImageFit = 'image_fit';
  static const keyWebtoonSpacing = 'webtoon_spacing';
  static const keyImmersiveMode = 'immersive_mode';
  static const keyAutoCleanupMode = 'auto_cleanup_mode';
  static const keyKeepLastChapters = 'keep_last_chapters';
  static const keyDownloadWifiOnly = 'download_wifi_only';
  static const keyMaxStorageLimitGb = 'max_storage_limit_gb';
  static const keyChapterSortOrder = 'chapter_sort_order';
  static const keyUpdateCheckIntervalHours = 'update_check_interval_hours';
  static const keyPreferredGlobalLanguage = 'preferred_global_language';
  static const keyAnilistUserProfileJson = 'anilist_user_profile_json';
  static const keyLegacyMigrationV1Done = 'legacy_migration_v1_done';

  final KumoDatabase _database;

  Future<String?> getString(String key) async {
    final row = await (_database.select(
      _database.appSettings,
    )..where((table) => table.settingKey.equals(key))).getSingleOrNull();
    return row?.settingValue;
  }

  Future<void> setString(String key, String value) async {
    await _database
        .into(_database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            settingKey: key,
            settingValue: value,
            updatedAt: _database.nowUtcMillis(),
          ),
        );
  }

  Future<bool?> getBool(String key) async {
    final value = await getString(key);
    if (value == null) return null;
    if (value == 'true' || value == '1') return true;
    if (value == 'false' || value == '0') return false;
    return null;
  }

  Future<void> setBool(String key, bool value) =>
      setString(key, value ? 'true' : 'false');

  Future<int?> getInt(String key) async {
    final value = await getString(key);
    return value == null ? null : int.tryParse(value);
  }

  Future<void> setInt(String key, int value) =>
      setString(key, value.toString());

  Future<double?> getDouble(String key) async {
    final value = await getString(key);
    return value == null ? null : double.tryParse(value);
  }

  Future<void> setDouble(String key, double value) =>
      setString(key, value.toString());

  Future<void> remove(String key) async {
    await (_database.delete(
      _database.appSettings,
    )..where((table) => table.settingKey.equals(key))).go();
  }

  Future<Map<String, String>> getAll() async {
    final rows = await _database.select(_database.appSettings).get();
    return Map<String, String>.unmodifiable({
      for (final row in rows) row.settingKey: row.settingValue,
    });
  }

  Future<bool> isDarkMode() async => (await getString(keyThemeMode)) != 'light';

  Future<void> setDarkMode(bool isDark) =>
      setString(keyThemeMode, isDark ? 'dark' : 'light');

  Future<ReadingDirection> getReadingDirection() async =>
      ReadingDirection.fromStorage(await getString(keyReadingDirection));

  Future<void> setReadingDirection(ReadingDirection direction) =>
      setString(keyReadingDirection, direction.storageValue);

  Future<ImageFitMode> getImageFit() async =>
      ImageFitMode.fromStorage(await getString(keyImageFit));

  Future<void> setImageFit(ImageFitMode fit) =>
      setString(keyImageFit, fit.storageValue);

  Future<double> getWebtoonSpacing() async =>
      (await getDouble(keyWebtoonSpacing)) ?? 0.0;

  Future<void> setWebtoonSpacing(double spacing) =>
      setDouble(keyWebtoonSpacing, spacing < 0 ? 0.0 : spacing);

  Future<bool> isImmersiveMode() async =>
      (await getBool(keyImmersiveMode)) ?? true;

  Future<void> setImmersiveMode(bool enabled) =>
      setBool(keyImmersiveMode, enabled);

  Future<AutoCleanupMode> getAutoCleanupMode() async =>
      AutoCleanupMode.fromCode(await getInt(keyAutoCleanupMode));

  Future<void> setAutoCleanupMode(AutoCleanupMode mode) =>
      setInt(keyAutoCleanupMode, mode.code);

  Future<int> getKeepLastChapters() async =>
      (await getInt(keyKeepLastChapters)) ?? 0;

  Future<void> setKeepLastChapters(int count) =>
      setInt(keyKeepLastChapters, count < 0 ? 0 : count);

  Future<bool> isDownloadWifiOnly() async =>
      (await getBool(keyDownloadWifiOnly)) ?? false;

  Future<void> setDownloadWifiOnly(bool wifiOnly) =>
      setBool(keyDownloadWifiOnly, wifiOnly);

  Future<int> getMaxStorageLimitGB() async =>
      (await getInt(keyMaxStorageLimitGb)) ?? 0;

  Future<void> setMaxStorageLimitGB(int limitGb) =>
      setInt(keyMaxStorageLimitGb, limitGb < 0 ? 0 : limitGb);

  Future<ChapterSortOrder> getChapterSortOrder() async =>
      ChapterSortOrder.fromStorage(await getString(keyChapterSortOrder));

  Future<void> setChapterSortOrder(ChapterSortOrder order) =>
      setString(keyChapterSortOrder, order.storageValue);

  Future<int> getUpdateCheckIntervalHours() async =>
      (await getInt(keyUpdateCheckIntervalHours)) ?? 12;

  Future<void> setUpdateCheckIntervalHours(int hours) =>
      setInt(keyUpdateCheckIntervalHours, hours < 0 ? 0 : hours);

  Future<MangaLanguage> getPreferredGlobalLanguage() async {
    final value = await getString(keyPreferredGlobalLanguage);
    return value == 'va' ? MangaLanguage.va : MangaLanguage.vf;
  }

  Future<void> setPreferredGlobalLanguage(MangaLanguage language) =>
      setString(keyPreferredGlobalLanguage, language.name);

  Future<bool> isLegacyMigrationV1Done() async =>
      (await getBool(keyLegacyMigrationV1Done)) ?? false;
}

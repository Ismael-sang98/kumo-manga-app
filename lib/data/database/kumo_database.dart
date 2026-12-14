import 'package:drift/drift.dart';
import 'package:manga_app/data/database/database_connection.dart';

part 'kumo_database.g.dart';

@DataClassName('MangaRow')
class Mangas extends Table {
  @override
  String get tableName => 'mangas';

  IntColumn get anilistMangaId => integer()();
  TextColumn get titleRomaji => text()();
  TextColumn get titleEnglish => text().nullable()();
  TextColumn get titleNative => text().nullable()();
  TextColumn get synonymsJson => text().withDefault(const Constant('[]'))();
  TextColumn get coverUrl => text().withDefault(const Constant(''))();
  TextColumn get bannerUrl => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get genresJson => text().withDefault(const Constant('[]'))();
  IntColumn get averageScore => integer().nullable()();
  TextColumn get status => text().nullable()();
  IntColumn get chaptersCount => integer().nullable()();
  IntColumn get startYear => integer().nullable()();
  TextColumn get format => text().nullable()();
  TextColumn get countryOfOrigin => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};

  @override
  List<String> get customConstraints => const [
    'CHECK (anilist_manga_id > 0)',
    'CHECK (average_score IS NULL OR (average_score >= 0 AND average_score <= 100))',
    'CHECK (chapters_count IS NULL OR chapters_count >= 0)',
  ];
}

@DataClassName('FavoriteRow')
class Favorites extends Table {
  @override
  String get tableName => 'favorites';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get addedAt => integer()();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};
}

@DataClassName('RecentlyReadRow')
class RecentlyRead extends Table {
  @override
  String get tableName => 'recently_read';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get lastOpenedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};
}

@DataClassName('ReadingProgressRow')
class ReadingProgressEntries extends Table {
  @override
  String get tableName => 'reading_progress';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get chapterId => text()();
  IntColumn get pageIndex => integer().withDefault(const Constant(1))();
  RealColumn get pageOffsetFraction =>
      real().withDefault(const Constant(0.0))();
  RealColumn get chapterProgress => real().withDefault(const Constant(0.0))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};

  @override
  List<String> get customConstraints => const [
    'CHECK (page_index >= 1)',
    'CHECK (page_offset_fraction >= 0.0 AND page_offset_fraction <= 1.0)',
    'CHECK (chapter_progress >= 0.0 AND chapter_progress <= 1.0)',
  ];
}

@DataClassName('ReadChapterRow')
class ReadChapters extends Table {
  @override
  String get tableName => 'read_chapters';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get chapterId => text()();
  IntColumn get legacySourceIndex => integer().nullable()();
  IntColumn get readAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId, chapterId};
}

@DataClassName('SourceConfigurationRow')
class SourceConfigurations extends Table {
  @override
  String get tableName => 'source_configurations';

  TextColumn get sourceId => text()();
  TextColumn get baseUrl => text()();
  TextColumn get preferredLanguage =>
      text().withDefault(const Constant('vf'))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get priorityOrder => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId};

  @override
  List<String> get customConstraints => const [
    "CHECK (preferred_language IN ('vf', 'va'))",
  ];
}

@DataClassName('SourceAssociationRow')
class SourceAssociations extends Table {
  @override
  String get tableName => 'source_associations';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get sourceId => text().references(
    SourceConfigurations,
    #sourceId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get sourceTitle => text()();
  TextColumn get cataloguePath => text().nullable()();
  TextColumn get readerPath => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('vf'))();
  BoolColumn get isUserConfirmed =>
      boolean().withDefault(const Constant(false))();
  RealColumn get matchScore => real().withDefault(const Constant(1.0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId, sourceId};

  @override
  List<String> get customConstraints => const [
    "CHECK (language IN ('vf', 'va'))",
    'CHECK (match_score >= 0.0 AND match_score <= 1.0)',
  ];
}

@DataClassName('DownloadTaskRow')
class DownloadTasks extends Table {
  @override
  String get tableName => 'download_tasks';

  TextColumn get taskId => text()();
  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get sourceId => text().references(
    SourceConfigurations,
    #sourceId,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get chapterId => text()();
  TextColumn get chapterTitle => text()();
  IntColumn get sourceIndex => integer().withDefault(const Constant(0))();
  TextColumn get chapterPayloadJson => text()();
  TextColumn get status => text()();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  IntColumn get downloadedPages => integer().withDefault(const Constant(0))();
  IntColumn get totalPages => integer().withDefault(const Constant(0))();
  TextColumn get errorCode => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  BoolColumn get isProtected => boolean().withDefault(const Constant(false))();
  IntColumn get queuedAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {taskId};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {anilistMangaId, chapterId},
  ];

  @override
  List<String> get customConstraints => const [
    "CHECK (status IN ('pending','preparing','downloading','paused','completed','incomplete','failed','canceled'))",
    'CHECK (progress >= 0.0 AND progress <= 1.0)',
    'CHECK (downloaded_pages >= 0)',
    'CHECK (total_pages >= 0)',
  ];
}

@DataClassName('DownloadedChapterRow')
class DownloadedChapters extends Table {
  @override
  String get tableName => 'downloaded_chapters';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get chapterId => text()();
  TextColumn get sourceId => text().references(
    SourceConfigurations,
    #sourceId,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get chapterTitle => text()();
  IntColumn get sourceIndex => integer().withDefault(const Constant(0))();
  TextColumn get pageUrlsJson => text()();
  TextColumn get headersJson => text().withDefault(const Constant('{}'))();
  IntColumn get expectedPages => integer()();
  IntColumn get presentPages => integer()();
  IntColumn get totalSizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get manifestStatus => text()();
  BoolColumn get isProtected => boolean().withDefault(const Constant(false))();
  IntColumn get downloadedAt => integer()();
  IntColumn get lastAccessedAt => integer()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId, chapterId};

  @override
  List<String> get customConstraints => const [
    'CHECK (expected_pages > 0)',
    'CHECK (present_pages >= 0)',
    'CHECK (total_size_bytes >= 0)',
    "CHECK (manifest_status IN ('completed','incomplete','failed'))",
  ];
}

@DataClassName('AnilistMediaListCacheRow')
class AnilistMediaListCache extends Table {
  @override
  String get tableName => 'anilist_media_list_cache';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get anilistUserId => integer()();
  IntColumn get entryId => integer()();
  TextColumn get status => text()();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  IntColumn get repeatCount => integer().withDefault(const Constant(0))();
  IntColumn get remoteUpdatedAt => integer().withDefault(const Constant(0))();
  IntColumn get syncedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};

  @override
  List<String> get customConstraints => const [
    'CHECK (anilist_user_id > 0)',
    'CHECK (entry_id > 0)',
    "CHECK (status IN ('CURRENT','REPEATING','PLANNING','PAUSED','COMPLETED','DROPPED'))",
    'CHECK (progress >= 0)',
    'CHECK (repeat_count >= 0)',
  ];
}

@DataClassName('PendingSyncMutationRow')
class PendingSyncMutations extends Table {
  @override
  String get tableName => 'pending_sync_mutations';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get mutationType => text()();
  TextColumn get payloadJson => text()();
  TextColumn get queueStatus => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  IntColumn get nextRetryAt => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId, mutationType};

  @override
  List<String> get customConstraints => const [
    "CHECK (mutation_type IN ('updateProgress','setStatus','unfollow'))",
    "CHECK (queue_status IN ('pending','inFlight','failedPermanent'))",
    'CHECK (retry_count >= 0)',
  ];
}

@DataClassName('ChapterUpdateStateRow')
class ChapterUpdateStates extends Table {
  @override
  String get tableName => 'chapter_update_state';

  IntColumn get anilistMangaId => integer().references(
    Mangas,
    #anilistMangaId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get sourceId => text()();
  TextColumn get lastKnownChapterId => text()();
  RealColumn get lastKnownNumericNumber => real().nullable()();
  TextColumn get knownChapterIdsJson =>
      text().withDefault(const Constant('[]'))();
  IntColumn get lastCheckedAt => integer()();
  IntColumn get lastNotifiedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {anilistMangaId};
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {settingKey};
}

@DriftDatabase(
  tables: [
    Mangas,
    Favorites,
    RecentlyRead,
    ReadingProgressEntries,
    ReadChapters,
    SourceConfigurations,
    SourceAssociations,
    DownloadTasks,
    DownloadedChapters,
    AnilistMediaListCache,
    PendingSyncMutations,
    ChapterUpdateStates,
    AppSettings,
  ],
)
class KumoDatabase extends _$KumoDatabase {
  KumoDatabase([QueryExecutor? executor, DateTime Function()? clock])
    : _clock = clock ?? _defaultUtcClock,
      super(executor ?? openKumoDatabaseConnection());

  static const String animeSamaSourceId = 'anime_sama';
  static const String mangadexSourceId = 'mangadex';
  static const String defaultAnimeSamaBaseUrl = 'https://anime-sama.to/';
  static const String defaultMangadexBaseUrl = 'https://api.mangadex.org/';

  static const Map<String, String> defaultSettings = {
    'theme_mode': 'dark',
    'reading_direction': 'rtl',
    'image_fit': 'contain',
    'webtoon_spacing': '0.0',
    'immersive_mode': 'true',
    'auto_cleanup_mode': '0',
    'keep_last_chapters': '0',
    'download_wifi_only': 'false',
    'max_storage_limit_gb': '0',
    'chapter_sort_order': 'descending',
    'update_check_interval_hours': '12',
    'preferred_global_language': 'vf',
  };

  static const List<String> _indexStatements = [
    'CREATE INDEX IF NOT EXISTS idx_favorites_added_at '
        'ON favorites(added_at DESC)',
    'CREATE INDEX IF NOT EXISTS idx_recently_read_opened_at '
        'ON recently_read(last_opened_at DESC)',
    'CREATE INDEX IF NOT EXISTS idx_reading_progress_updated_at '
        'ON reading_progress(updated_at DESC)',
    'CREATE INDEX IF NOT EXISTS idx_read_chapters_read_at '
        'ON read_chapters(read_at ASC)',
    'CREATE INDEX IF NOT EXISTS idx_download_tasks_status_queued '
        'ON download_tasks(status, queued_at ASC)',
    'CREATE INDEX IF NOT EXISTS idx_downloaded_chapters_eviction '
        'ON downloaded_chapters(manifest_status, is_protected, '
        'last_accessed_at ASC, downloaded_at ASC)',
    'CREATE INDEX IF NOT EXISTS idx_downloaded_chapters_manga_size '
        'ON downloaded_chapters(anilist_manga_id, total_size_bytes)',
    'CREATE INDEX IF NOT EXISTS idx_anilist_cache_user_status '
        'ON anilist_media_list_cache(anilist_user_id, status, '
        'remote_updated_at DESC)',
    'CREATE INDEX IF NOT EXISTS idx_pending_sync_ready '
        'ON pending_sync_mutations(queue_status, next_retry_at ASC)',
  ];

  final DateTime Function() _clock;

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  int nowUtcMillis() => _clock().toUtc().millisecondsSinceEpoch;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createIndexes();
      await seedDefaults();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  Future<void> _createIndexes() async {
    for (final statement in _indexStatements) {
      await customStatement(statement);
    }
  }

  /// Idempotent bootstrap seed (`INSERT OR IGNORE`) for default connectors
  /// and baseline application settings.
  Future<void> seedDefaults() async {
    final now = nowUtcMillis();
    await batch((batch) {
      batch.insertAll(sourceConfigurations, [
        SourceConfigurationsCompanion.insert(
          sourceId: animeSamaSourceId,
          baseUrl: defaultAnimeSamaBaseUrl,
          preferredLanguage: const Value('vf'),
          isEnabled: const Value(true),
          priorityOrder: const Value(0),
          updatedAt: now,
        ),
        SourceConfigurationsCompanion.insert(
          sourceId: mangadexSourceId,
          baseUrl: defaultMangadexBaseUrl,
          preferredLanguage: const Value('vf'),
          isEnabled: const Value(true),
          priorityOrder: const Value(1),
          updatedAt: now,
        ),
      ], mode: InsertMode.insertOrIgnore);

      batch.insertAll(
        appSettings,
        defaultSettings.entries
            .map(
              (entry) => AppSettingsCompanion.insert(
                settingKey: entry.key,
                settingValue: entry.value,
                updatedAt: now,
              ),
            )
            .toList(growable: false),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }
}

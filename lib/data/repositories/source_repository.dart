import 'package:drift/drift.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/manga_row_mapper.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class SourceConfigurationRecord {
  const SourceConfigurationRecord({
    required this.sourceId,
    required this.configuration,
    required this.preferredLanguage,
    required this.isEnabled,
    required this.priorityOrder,
    required this.updatedAt,
  });

  final String sourceId;
  final MangaSourceConfiguration configuration;
  final MangaLanguage preferredLanguage;
  final bool isEnabled;
  final int priorityOrder;
  final DateTime updatedAt;
}

class SourceRepository {
  const SourceRepository(this._database);

  final KumoDatabase _database;

  Future<List<SourceConfigurationRecord>> getAllConfigurations() async {
    final rows =
        await (_database.select(_database.sourceConfigurations)..orderBy([
              (table) => OrderingTerm.asc(table.priorityOrder),
              (table) => OrderingTerm.asc(table.sourceId),
            ]))
            .get();
    return rows.map(_mapConfiguration).toList(growable: false);
  }

  Future<List<SourceConfigurationRecord>> getEnabledConfigurations() async {
    final rows =
        await (_database.select(_database.sourceConfigurations)
              ..where((table) => table.isEnabled.equals(true))
              ..orderBy([
                (table) => OrderingTerm.asc(table.priorityOrder),
                (table) => OrderingTerm.asc(table.sourceId),
              ]))
            .get();
    return rows.map(_mapConfiguration).toList(growable: false);
  }

  Future<SourceConfigurationRecord?> getConfiguration(String sourceId) async {
    final row = await (_database.select(
      _database.sourceConfigurations,
    )..where((table) => table.sourceId.equals(sourceId))).getSingleOrNull();
    return row == null ? null : _mapConfiguration(row);
  }

  Future<SourceConfigurationRecord> upsertConfiguration({
    required String sourceId,
    required String baseUrlInput,
    MangaLanguage preferredLanguage = MangaLanguage.vf,
    bool isEnabled = true,
    int priorityOrder = 0,
  }) async {
    final validated = MangaSourceConfiguration.fromInput(baseUrlInput);
    final now = _database.nowUtcMillis();
    await _database
        .into(_database.sourceConfigurations)
        .insertOnConflictUpdate(
          SourceConfigurationsCompanion.insert(
            sourceId: sourceId,
            baseUrl: validated.baseUri.toString(),
            preferredLanguage: Value(preferredLanguage.name),
            isEnabled: Value(isEnabled),
            priorityOrder: Value(priorityOrder),
            updatedAt: now,
          ),
        );
    return SourceConfigurationRecord(
      sourceId: sourceId,
      configuration: validated,
      preferredLanguage: preferredLanguage,
      isEnabled: isEnabled,
      priorityOrder: priorityOrder,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
    );
  }

  Future<SourceConfigurationRecord> updateBaseUrl(
    String sourceId,
    String baseUrlInput,
  ) async {
    final existing = await getConfiguration(sourceId);
    return upsertConfiguration(
      sourceId: sourceId,
      baseUrlInput: baseUrlInput,
      preferredLanguage: existing?.preferredLanguage ?? MangaLanguage.vf,
      isEnabled: existing?.isEnabled ?? true,
      priorityOrder: existing?.priorityOrder ?? 0,
    );
  }

  Future<void> setSourceEnabled(String sourceId, bool enabled) async {
    await (_database.update(
      _database.sourceConfigurations,
    )..where((table) => table.sourceId.equals(sourceId))).write(
      SourceConfigurationsCompanion(
        isEnabled: Value(enabled),
        updatedAt: Value(_database.nowUtcMillis()),
      ),
    );
  }

  Future<void> setPreferredLanguage(
    String sourceId,
    MangaLanguage language,
  ) async {
    await (_database.update(
      _database.sourceConfigurations,
    )..where((table) => table.sourceId.equals(sourceId))).write(
      SourceConfigurationsCompanion(
        preferredLanguage: Value(language.name),
        updatedAt: Value(_database.nowUtcMillis()),
      ),
    );
  }

  Future<void> updatePriorityOrder(List<String> orderedSourceIds) async {
    final now = _database.nowUtcMillis();
    await _database.transaction(() async {
      for (var index = 0; index < orderedSourceIds.length; index++) {
        await (_database.update(
              _database.sourceConfigurations,
            )..where((table) => table.sourceId.equals(orderedSourceIds[index])))
            .write(
              SourceConfigurationsCompanion(
                priorityOrder: Value(index),
                updatedAt: Value(now),
              ),
            );
      }
    });
  }

  Future<ManualAssociation?> getAssociation(
    int mangaId,
    String sourceId,
  ) async {
    final row =
        await (_database.select(_database.sourceAssociations)..where(
              (table) =>
                  table.anilistMangaId.equals(mangaId) &
                  table.sourceId.equals(sourceId),
            ))
            .getSingleOrNull();
    return row == null ? null : _mapAssociation(row);
  }

  Future<List<ManualAssociation>> getAssociationsForManga(int mangaId) async {
    final rows =
        await (_database.select(_database.sourceAssociations)
              ..where((table) => table.anilistMangaId.equals(mangaId))
              ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)]))
            .get();
    return rows.map(_mapAssociation).toList(growable: false);
  }

  Future<void> upsertAssociation({
    required int mangaId,
    required ManualAssociation association,
    AnilistManga? manga,
  }) async {
    final now = _database.nowUtcMillis();
    final language = _normalizeLanguage(association.language);
    final score = association.matchScore.clamp(0.0, 1.0);
    await _database.transaction(() async {
      if (manga != null) {
        await _database
            .into(_database.mangas)
            .insertOnConflictUpdate(mangaToCompanion(manga, updatedAt: now));
      } else {
        await ensureMangaPlaceholder(_database, mangaId, updatedAt: now);
      }

      await _database
          .into(_database.sourceAssociations)
          .insertOnConflictUpdate(
            SourceAssociationsCompanion.insert(
              anilistMangaId: mangaId,
              sourceId: association.sourceId,
              sourceTitle: association.title.trim(),
              cataloguePath: Value(association.cataloguePath),
              readerPath: Value(association.readerPath),
              language: Value(language),
              isUserConfirmed: Value(association.isUserConfirmed),
              matchScore: Value(score),
              updatedAt: now,
            ),
          );
    });
  }

  Future<void> deleteAssociation(int mangaId, String sourceId) async {
    await (_database.delete(_database.sourceAssociations)..where(
          (table) =>
              table.anilistMangaId.equals(mangaId) &
              table.sourceId.equals(sourceId),
        ))
        .go();
  }

  Future<void> deleteAllAssociationsForManga(int mangaId) async {
    await (_database.delete(
      _database.sourceAssociations,
    )..where((table) => table.anilistMangaId.equals(mangaId))).go();
  }

  SourceConfigurationRecord _mapConfiguration(SourceConfigurationRow row) {
    final config = MangaSourceConfiguration.fromInput(row.baseUrl);
    return SourceConfigurationRecord(
      sourceId: row.sourceId,
      configuration: config,
      preferredLanguage: row.preferredLanguage == 'va'
          ? MangaLanguage.va
          : MangaLanguage.vf,
      isEnabled: row.isEnabled,
      priorityOrder: row.priorityOrder,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  ManualAssociation _mapAssociation(SourceAssociationRow row) {
    return ManualAssociation(
      title: row.sourceTitle,
      cataloguePath: row.cataloguePath,
      readerPath: row.readerPath,
      language: row.language,
      sourceId: row.sourceId,
      isUserConfirmed: row.isUserConfirmed,
      matchScore: row.matchScore,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  String _normalizeLanguage(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    return normalized == 'va' ? 'va' : 'vf';
  }
}

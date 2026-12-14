import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/models/anilist_manga.dart';

MangasCompanion mangaToCompanion(
  AnilistManga manga, {
  required int updatedAt,
  List<String>? synonyms,
  String? countryOfOrigin,
}) {
  if (manga.id <= 0) {
    throw ArgumentError.value(
      manga.id,
      'manga.id',
      'anilistMangaId must be strictly positive.',
    );
  }
  final normalizedScore = manga.averageScore?.clamp(0, 100);
  final normalizedChapters = manga.chapters == null || manga.chapters! < 0
      ? null
      : manga.chapters;
  final resolvedSynonyms = synonyms ?? manga.synonyms;
  final resolvedCountry = countryOfOrigin ?? manga.countryOfOrigin;
  return MangasCompanion.insert(
    anilistMangaId: Value(manga.id),
    titleRomaji: manga.titleRomaji.isNotEmpty
        ? manga.titleRomaji
        : 'Titre inconnu',
    titleEnglish: Value(manga.titleEnglish),
    titleNative: Value(manga.titleNative),
    synonymsJson: Value(jsonEncode(resolvedSynonyms)),
    coverUrl: Value(manga.coverUrl),
    bannerUrl: Value(manga.bannerUrl),
    description: Value(manga.description),
    genresJson: Value(jsonEncode(manga.genres)),
    averageScore: Value(normalizedScore),
    status: Value(manga.status),
    chaptersCount: Value(normalizedChapters),
    startYear: Value(manga.startYear),
    format: Value(manga.format),
    countryOfOrigin: Value(resolvedCountry),
    updatedAt: updatedAt,
  );
}

AnilistManga mangaFromRow(MangaRow row) {
  return AnilistManga(
    id: row.anilistMangaId,
    titleRomaji: row.titleRomaji,
    titleEnglish: row.titleEnglish,
    titleNative: row.titleNative,
    coverUrl: row.coverUrl,
    bannerUrl: row.bannerUrl,
    description: row.description,
    genres: decodeStringListJson(row.genresJson),
    averageScore: row.averageScore,
    status: row.status,
    chapters: row.chaptersCount,
    startYear: row.startYear,
    format: row.format,
    synonyms: decodeStringListJson(row.synonymsJson),
    countryOfOrigin: row.countryOfOrigin,
  );
}

List<String> decodeStringListJson(String raw) {
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is List<Object?>) {
      return decoded
          .where((item) => item != null)
          .map((item) => item.toString())
          .toList(growable: false);
    }
  } catch (_) {
    // Corrupted JSON falls back cleanly to empty list.
  }
  return const <String>[];
}

Map<String, String> decodeStringMapJson(String raw) {
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is Map<Object?, Object?>) {
      return Map<String, String>.unmodifiable({
        for (final entry in decoded.entries)
          if (entry.key != null && entry.value != null)
            entry.key.toString(): entry.value.toString(),
      });
    }
  } catch (_) {
    // Corrupted JSON falls back cleanly to empty map.
  }
  return const <String, String>{};
}

/// Inserts a minimal placeholder manga row only if absent so FK-bound tables
/// can reference an `anilistMangaId` without overwriting full AniList metadata.
Future<void> ensureMangaPlaceholder(
  KumoDatabase database,
  int mangaId, {
  String fallbackTitle = 'Titre inconnu',
  int? updatedAt,
}) async {
  if (mangaId <= 0) {
    throw ArgumentError.value(
      mangaId,
      'mangaId',
      'anilistMangaId must be strictly positive.',
    );
  }
  await database
      .into(database.mangas)
      .insert(
        MangasCompanion.insert(
          anilistMangaId: Value(mangaId),
          titleRomaji: fallbackTitle,
          updatedAt: updatedAt ?? database.nowUtcMillis(),
        ),
        mode: InsertMode.insertOrIgnore,
      );
}

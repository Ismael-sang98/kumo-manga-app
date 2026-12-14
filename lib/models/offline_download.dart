import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class OfflineMangaDownload {
  const OfflineMangaDownload({
    required this.manga,
    required this.chapters,
    this.totalSize = 0,
    this.lastRead,
  });

  final AnilistManga manga;
  final List<MangaChapter> chapters;
  final int totalSize;
  final DateTime? lastRead;

  Map<String, dynamic> toJson() => {
    'manga': manga.toJson(),
    'chapters': chapters
        .map((chapter) => chapter.toLocalJson())
        .toList(growable: false),
    'totalSize': totalSize,
    'lastRead': lastRead?.toIso8601String(),
  };

  factory OfflineMangaDownload.fromJson(Map<String, dynamic> json) {
    final rawManga = json['manga'];
    final rawChapters = json['chapters'];
    if (rawManga is! Map) {
      throw const FormatException('Métadonnées du manga absentes.');
    }
    final chapters = (rawChapters is List ? rawChapters : const <Object?>[])
        .whereType<Map<Object?, Object?>>()
        .map(
          (chapter) =>
              MangaChapter.fromLocalJson(Map<String, dynamic>.from(chapter)),
        )
        .where(
          (chapter) => chapter.id.isNotEmpty && chapter.pageUrls.isNotEmpty,
        )
        .toList(growable: false);
    final rawLastRead = json['lastRead'];
    return OfflineMangaDownload(
      manga: AnilistManga.fromLocalJson(Map<String, dynamic>.from(rawManga)),
      chapters: List.unmodifiable(chapters),
      totalSize: json['totalSize'] as int? ?? 0,
      lastRead: rawLastRead is String ? DateTime.tryParse(rawLastRead) : null,
    );
  }
}

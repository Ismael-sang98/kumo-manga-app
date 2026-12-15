import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/reading_progress.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/models/offline_download.dart';

AnilistManga buildTestManga({
  int id = 1,
  String titleRomaji = 'Shingeki no Kyojin',
  String? titleEnglish = 'Attack on Titan',
  String? titleNative = '進撃の巨人',
  String coverUrl = 'https://images.example/cover.jpg',
  String bannerUrl = 'https://images.example/banner.jpg',
  String description = 'Synopsis de test.',
  List<String> genres = const <String>['Action', 'Drama'],
  int? averageScore = 85,
  String? status = 'FINISHED',
  int? chapters = 139,
  int? startYear = 2009,
  String? format = 'MANGA',
  String? countryOfOrigin,
}) {
  return AnilistManga(
    id: id,
    titleRomaji: titleRomaji,
    titleEnglish: titleEnglish,
    titleNative: titleNative,
    coverUrl: coverUrl,
    bannerUrl: bannerUrl,
    description: description,
    genres: genres,
    averageScore: averageScore,
    status: status,
    chapters: chapters,
    startYear: startYear,
    format: format,
    countryOfOrigin: countryOfOrigin,
  );
}

MangaChapter buildTestChapter({
  String id = '1',
  String? title,
  int sourceIndex = 0,
  int pageCount = 3,
  String baseUrl = 'https://anime-sama.to/s2/scans/test',
  Map<String, String> headers = const <String, String>{
    'Referer': 'https://anime-sama.to/catalogue/test/scan/vf/',
  },
}) {
  return MangaChapter(
    id: id,
    title: title ?? 'Chapitre $id',
    sourceIndex: sourceIndex,
    pageUrls: List<Uri>.unmodifiable(
      List<Uri>.generate(
        pageCount,
        (index) => Uri.parse('$baseUrl/$id/${index + 1}.jpg'),
      ),
    ),
    headers: headers,
  );
}

AnilistMediaListEntry buildTestMediaListEntry({
  int id = 100,
  int mediaId = 1,
  AnilistMediaListStatus status = AnilistMediaListStatus.current,
  int progress = 12,
  int repeat = 0,
  int updatedAt = 1700000000,
  AnilistManga? media,
}) {
  return AnilistMediaListEntry(
    id: id,
    mediaId: mediaId,
    status: status,
    progress: progress,
    repeat: repeat,
    updatedAt: updatedAt,
    media: media ?? buildTestManga(id: mediaId),
  );
}

OfflineMangaDownload buildTestOfflineDownload({
  AnilistManga? manga,
  List<MangaChapter>? chapters,
  int totalSize = 1024 * 1024,
  DateTime? lastRead,
}) {
  return OfflineMangaDownload(
    manga: manga ?? buildTestManga(),
    chapters: chapters ?? <MangaChapter>[buildTestChapter()],
    totalSize: totalSize,
    lastRead: lastRead ?? DateTime.utc(2026, 12, 1, 10),
  );
}

ChapterReadingProgress buildTestReadingProgress({
  String mangaId = '1',
  String chapterId = '1',
  int pageIndex = 1,
  double pageOffsetFraction = 0.0,
  double chapterProgress = 0.25,
  bool completed = false,
  DateTime? updatedAt,
}) {
  return ChapterReadingProgress(
    mangaId: mangaId,
    chapterId: chapterId,
    pageIndex: pageIndex,
    pageOffsetFraction: pageOffsetFraction,
    chapterProgress: chapterProgress,
    completed: completed,
    updatedAt: updatedAt ?? DateTime.utc(2026, 12, 1, 12),
  );
}

ManualAssociation buildTestManualAssociation({
  String title = 'Attack on Titan',
  String? cataloguePath = '/catalogue/attack-on-titan/',
  String? readerPath = '/catalogue/attack-on-titan/scan/vf/',
  String? language = 'vf',
  String sourceId = 'anime_sama',
  bool isUserConfirmed = true,
  double matchScore = 1.0,
}) {
  return ManualAssociation(
    title: title,
    cataloguePath: cataloguePath,
    readerPath: readerPath,
    language: language,
    sourceId: sourceId,
    isUserConfirmed: isUserConfirmed,
    matchScore: matchScore,
  );
}

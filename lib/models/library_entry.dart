import 'package:manga_app/models/anilist_manga.dart';

class LibraryEntry {
  final AnilistManga manga;
  final bool isLocalFavorite;
  final bool isAnilistFollowed;
  final bool hasDownloads;
  final String? anilistStatus;
  final int? anilistProgress;
  final String? localProgressLabel;

  const LibraryEntry({
    required this.manga,
    required this.isLocalFavorite,
    required this.isAnilistFollowed,
    required this.hasDownloads,
    this.anilistStatus,
    this.anilistProgress,
    this.localProgressLabel,
  });

  bool get isInLibrary => isLocalFavorite || isAnilistFollowed || hasDownloads;

  bool matchesSearch(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    final titleRomaji = manga.titleRomaji.toLowerCase();
    final titleEnglish = manga.titleEnglish?.toLowerCase() ?? '';
    final titleNative = manga.titleNative?.toLowerCase() ?? '';
    return titleRomaji.contains(q) ||
        titleEnglish.contains(q) ||
        titleNative.contains(q);
  }

  bool matchesStatus(String? filterStatus) {
    if (filterStatus == null || filterStatus.isEmpty) return true;
    return anilistStatus == filterStatus;
  }
}

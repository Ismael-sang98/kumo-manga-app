import 'package:manga_app/models/anilist_manga.dart';

class LibraryEntry {
  final AnilistManga manga;
  final bool isLocalFavorite;
  final bool isAnilistFollowed;
  final bool hasDownloads;
  final String? anilistStatus;
  final int? anilistProgress;
  final String? localProgressLabel;
  final DateTime? lastReadAt;
  final DateTime? lastUpdatedAt;
  final DateTime? addedAt;
  final int downloadedBytes;

  /// Chapitres sortis au-delà du dernier lu (`0` si inconnu).
  final int unreadChapterCount;

  const LibraryEntry({
    required this.manga,
    required this.isLocalFavorite,
    required this.isAnilistFollowed,
    required this.hasDownloads,
    this.anilistStatus,
    this.anilistProgress,
    this.localProgressLabel,
    this.lastReadAt,
    this.lastUpdatedAt,
    this.addedAt,
    this.downloadedBytes = 0,
    this.unreadChapterCount = 0,
  });

  bool get isInLibrary => isLocalFavorite || isAnilistFollowed || hasDownloads;

  LibraryEntry copyWith({
    AnilistManga? manga,
    bool? isLocalFavorite,
    bool? isAnilistFollowed,
    bool? hasDownloads,
    String? anilistStatus,
    int? anilistProgress,
    String? localProgressLabel,
    DateTime? lastReadAt,
    DateTime? lastUpdatedAt,
    DateTime? addedAt,
    int? downloadedBytes,
    int? unreadChapterCount,
  }) {
    return LibraryEntry(
      manga: manga ?? this.manga,
      isLocalFavorite: isLocalFavorite ?? this.isLocalFavorite,
      isAnilistFollowed: isAnilistFollowed ?? this.isAnilistFollowed,
      hasDownloads: hasDownloads ?? this.hasDownloads,
      anilistStatus: anilistStatus ?? this.anilistStatus,
      anilistProgress: anilistProgress ?? this.anilistProgress,
      localProgressLabel: localProgressLabel ?? this.localProgressLabel,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      addedAt: addedAt ?? this.addedAt,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      unreadChapterCount: unreadChapterCount ?? this.unreadChapterCount,
    );
  }

  bool matchesSearch(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    final titleRomaji = manga.titleRomaji.toLowerCase();
    final titleEnglish = manga.titleEnglish?.toLowerCase() ?? '';
    final titleNative = manga.titleNative?.toLowerCase() ?? '';
    if (titleRomaji.contains(q) ||
        titleEnglish.contains(q) ||
        titleNative.contains(q)) {
      return true;
    }
    return manga.synonyms.any((synonym) => synonym.toLowerCase().contains(q));
  }

  bool matchesStatus(String? filterStatus) {
    if (filterStatus == null || filterStatus.isEmpty) return true;
    return anilistStatus == filterStatus;
  }
}

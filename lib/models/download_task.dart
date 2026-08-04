import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';

enum DownloadTaskStatus {
  pending,
  preparing,
  downloading,
  paused,
  completed,
  incomplete,
  failed,
  canceled,
}

class DownloadTask {
  final AnilistManga manga;
  final MangaChapter chapter;

  DownloadTaskStatus status;
  double progress;
  String? error;
  DateTime queuedAt;
  bool isProtected;

  DownloadTask({
    required this.manga,
    required this.chapter,
    this.status = DownloadTaskStatus.pending,
    this.progress = 0.0,
    this.error,
    DateTime? queuedAt,
    this.isProtected = false,
  }) : queuedAt = queuedAt ?? DateTime.now();

  String get id => '${manga.id}_${chapter.id}';

  Map<String, dynamic> toJson() => {
    'manga': manga.toJson(),
    'chapter': chapter.toLocalJson(),
    'status': status.index,
    'progress': progress,
    'error': error,
    'queuedAt': queuedAt.toIso8601String(),
    'isProtected': isProtected,
  };

  factory DownloadTask.fromJson(Map<String, dynamic> json) {
    return DownloadTask(
      manga: AnilistManga.fromLocalJson(
        Map<String, dynamic>.from(json['manga']),
      ),
      chapter: MangaChapter.fromLocalJson(
        Map<String, dynamic>.from(json['chapter']),
      ),
      status: DownloadTaskStatus.values[json['status'] as int? ?? 0],
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      error: json['error'] as String?,
      queuedAt: json['queuedAt'] != null
          ? DateTime.parse(json['queuedAt'])
          : DateTime.now(),
      isProtected: json['isProtected'] as bool? ?? false,
    );
  }
}

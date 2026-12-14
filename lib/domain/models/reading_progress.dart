class ChapterReadingProgress {
  const ChapterReadingProgress({
    required this.mangaId,
    required this.chapterId,
    required this.pageIndex,
    this.pageOffsetFraction = 0.0,
    this.chapterProgress = 0.0,
    this.completed = false,
    required this.updatedAt,
  });

  final String mangaId;
  final String chapterId;
  final int pageIndex;
  final double pageOffsetFraction;
  final double chapterProgress;
  final bool completed;
  final DateTime updatedAt;

  ChapterReadingProgress copyWith({
    String? mangaId,
    String? chapterId,
    int? pageIndex,
    double? pageOffsetFraction,
    double? chapterProgress,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return ChapterReadingProgress(
      mangaId: mangaId ?? this.mangaId,
      chapterId: chapterId ?? this.chapterId,
      pageIndex: pageIndex ?? this.pageIndex,
      pageOffsetFraction: pageOffsetFraction ?? this.pageOffsetFraction,
      chapterProgress: chapterProgress ?? this.chapterProgress,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'chapterId': chapterId,
    'pageIndex': pageIndex,
    'pageOffsetFraction': pageOffsetFraction,
    'chapterProgress': chapterProgress,
    'completed': completed,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ChapterReadingProgress.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['updatedAt'];
    return ChapterReadingProgress(
      mangaId: json['mangaId']?.toString() ?? '',
      chapterId: json['chapterId']?.toString() ?? '',
      pageIndex: json['pageIndex'] as int? ?? (json['page'] as int? ?? 1),
      pageOffsetFraction:
          (json['pageOffsetFraction'] as num?)?.toDouble() ?? 0.0,
      chapterProgress: (json['chapterProgress'] as num?)?.toDouble() ?? 0.0,
      completed: json['completed'] as bool? ?? false,
      updatedAt: rawUpdatedAt is String
          ? DateTime.tryParse(rawUpdatedAt) ?? DateTime.now().toUtc()
          : DateTime.now().toUtc(),
    );
  }
}

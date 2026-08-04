import 'package:manga_app/models/anilist_manga.dart';

enum AnilistMediaListStatus {
  current('CURRENT', 'En cours de lecture', 0),
  repeating('REPEATING', 'Relu', 1),
  planning('PLANNING', 'À lire', 2),
  paused('PAUSED', 'En pause', 3),
  completed('COMPLETED', 'Terminé', 4),
  dropped('DROPPED', 'Abandonné', 4);

  const AnilistMediaListStatus(this.apiValue, this.label, this.priority);

  final String apiValue;
  final String label;

  /// Completed and dropped entries share the non-priority group.
  final int priority;

  static AnilistMediaListStatus? fromApiValue(Object? value) {
    final apiValue = value?.toString();
    for (final status in values) {
      if (status.apiValue == apiValue) return status;
    }
    return null;
  }
}

class AnilistMediaListEntry {
  const AnilistMediaListEntry({
    required this.id,
    required this.mediaId,
    required this.status,
    required this.progress,
    required this.repeat,
    required this.updatedAt,
    this.media,
  });

  final int id;
  final int mediaId;
  final AnilistMediaListStatus status;
  final int progress;
  final int repeat;
  final int updatedAt;
  final AnilistManga? media;

  AnilistMediaListEntry copyWith({
    AnilistMediaListStatus? status,
    int? progress,
    int? repeat,
    int? updatedAt,
    AnilistManga? media,
  }) {
    return AnilistMediaListEntry(
      id: id,
      mediaId: mediaId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      repeat: repeat ?? this.repeat,
      updatedAt: updatedAt ?? this.updatedAt,
      media: media ?? this.media,
    );
  }

  factory AnilistMediaListEntry.fromJson(Map<String, dynamic> json) {
    final id = _readInt(json['id']);
    final mediaId = _readInt(json['mediaId']);
    final status = AnilistMediaListStatus.fromApiValue(json['status']);
    if (id == null || mediaId == null || status == null) {
      throw const FormatException('Entrée de liste AniList invalide.');
    }
    final mediaJson = json['media'];
    return AnilistMediaListEntry(
      id: id,
      mediaId: mediaId,
      status: status,
      progress: _readInt(json['progress']) ?? 0,
      repeat: _readInt(json['repeat']) ?? 0,
      updatedAt: _readInt(json['updatedAt']) ?? 0,
      media: mediaJson is Map<String, dynamic>
          ? AnilistManga.fromJson(mediaJson)
          : null,
    );
  }

  factory AnilistMediaListEntry.fromCacheJson(Map<String, dynamic> json) {
    final id = _readInt(json['id']);
    final mediaId = _readInt(json['mediaId']);
    final status = AnilistMediaListStatus.fromApiValue(json['status']);
    if (id == null || mediaId == null || status == null) {
      throw const FormatException('Entrée de cache AniList invalide.');
    }
    final mediaJson = json['media'];
    return AnilistMediaListEntry(
      id: id,
      mediaId: mediaId,
      status: status,
      progress: _readInt(json['progress']) ?? 0,
      repeat: _readInt(json['repeat']) ?? 0,
      updatedAt: _readInt(json['updatedAt']) ?? 0,
      media: mediaJson is Map<String, dynamic>
          ? AnilistManga.fromLocalJson(mediaJson)
          : null,
    );
  }

  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'mediaId': mediaId,
      'status': status.apiValue,
      'progress': progress,
      'repeat': repeat,
      'updatedAt': updatedAt,
      if (media != null) 'media': media!.toJson(),
    };
  }

  static int? _readInt(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };
}

List<AnilistManga> prioritizeMangaByAnilistStatus(
  Iterable<AnilistManga> source,
  Map<int, AnilistMediaListEntry> entriesByMediaId,
) {
  final decorated = source.indexed.toList(growable: false);
  decorated.sort((left, right) {
    final leftPriority = entriesByMediaId[left.$2.id]?.status.priority ?? 4;
    final rightPriority = entriesByMediaId[right.$2.id]?.status.priority ?? 4;
    final priorityComparison = leftPriority.compareTo(rightPriority);
    return priorityComparison != 0
        ? priorityComparison
        : left.$1.compareTo(right.$1);
  });
  return decorated.map((item) => item.$2).toList(growable: false);
}

List<AnilistManga> mergeMangaByAnilistId(
  Iterable<AnilistManga> primary,
  Iterable<AnilistManga> additions,
) {
  final result = <AnilistManga>[];
  final reliableIds = <int>{};

  for (final manga in [...primary, ...additions]) {
    if (manga.id <= 0 || reliableIds.add(manga.id)) {
      result.add(manga);
    }
  }
  return List.unmodifiable(result);
}

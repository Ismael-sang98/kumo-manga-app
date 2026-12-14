import 'package:manga_app/manga_sama_provider.dart';

enum MatchConfidenceTier { exact, high, ambiguous, none }

class SourceMangaCandidate {
  const SourceMangaCandidate({
    required this.id,
    required this.sourceId,
    required this.title,
    required this.catalogueUrl,
    required this.readerUrl,
    required this.language,
    this.altTitles = const <String>[],
    this.coverUrl,
    this.droppedWords = 0,
  });

  final String id;
  final String sourceId;
  final String title;
  final Uri catalogueUrl;
  final Uri readerUrl;
  final MangaLanguage language;
  final List<String> altTitles;
  final String? coverUrl;
  final int droppedWords;

  List<String> get allTitles {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in [title, ...altTitles]) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      if (seen.add(trimmed.toLowerCase())) {
        result.add(trimmed);
      }
    }
    return List<String>.unmodifiable(result);
  }

  SourceMangaCandidate copyWith({
    String? id,
    String? sourceId,
    String? title,
    Uri? catalogueUrl,
    Uri? readerUrl,
    MangaLanguage? language,
    List<String>? altTitles,
    String? coverUrl,
    int? droppedWords,
  }) {
    return SourceMangaCandidate(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      title: title ?? this.title,
      catalogueUrl: catalogueUrl ?? this.catalogueUrl,
      readerUrl: readerUrl ?? this.readerUrl,
      language: language ?? this.language,
      altTitles: altTitles ?? this.altTitles,
      coverUrl: coverUrl ?? this.coverUrl,
      droppedWords: droppedWords ?? this.droppedWords,
    );
  }
}

class ScoredMangaCandidate {
  const ScoredMangaCandidate({
    required this.candidate,
    required this.score,
    required this.matchedVariant,
    this.isExactNormalizedMatch = false,
  });

  final SourceMangaCandidate candidate;
  final double score;
  final String matchedVariant;
  final bool isExactNormalizedMatch;

  int get scorePercent => (score * 100).round().clamp(0, 100);
}

class SourceMatchResult {
  const SourceMatchResult({
    required this.confidence,
    required this.candidates,
    this.selectedCandidate,
    this.chapters = const <MangaChapter>[],
    this.matchedViaManualAssociation = false,
    this.activeSourceId,
  });

  final MatchConfidenceTier confidence;
  final SourceMangaCandidate? selectedCandidate;
  final List<ScoredMangaCandidate> candidates;
  final List<MangaChapter> chapters;
  final bool matchedViaManualAssociation;
  final String? activeSourceId;

  bool get isAutoResolved =>
      (confidence == MatchConfidenceTier.exact ||
          confidence == MatchConfidenceTier.high) &&
      selectedCandidate != null;
}

class ChapterPageBundle {
  const ChapterPageBundle({
    required this.urls,
    required this.headers,
    this.expiresAt,
  });

  final List<Uri> urls;
  final Map<String, String> headers;
  final DateTime? expiresAt;

  bool isExpiredAt(DateTime nowUtc) =>
      expiresAt != null && !nowUtc.isBefore(expiresAt!);
}

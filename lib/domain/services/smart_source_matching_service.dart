import 'dart:math' as math;

import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class SmartSourceMatchingService {
  const SmartSourceMatchingService();

  static const double highConfidenceThreshold = 0.80;
  static const double ambiguousThreshold = 0.50;
  static const double minTopTwoMargin = 0.08;
  static const double singleWordCap = 0.79;
  static const double droppedWordPenaltyBase = 0.85;
  static const int maxCandidatesReturned = 5;

  static const Set<String> _stopWords = {
    'the',
    'a',
    'an',
    'of',
    'no',
    'le',
    'la',
    'les',
    'de',
    'du',
    'des',
    'l',
    'd',
  };

  static const Map<String, String> _diacriticMap = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'œ': 'oe',
    'æ': 'ae',
    'ß': 'ss',
  };

  static final RegExp _editorialBracketTag = RegExp(
    r'[\(\[]\s*(?:manga|webtoon|manhwa|manhua|colored|color|official|vf|va|fr|en|scans?)\s*[\)\]]',
    caseSensitive: false,
  );
  static final RegExp _trailingEditorialWord = RegExp(
    r'(?:\s+(?:vf|va|scans?))+$',
    caseSensitive: false,
  );
  static final RegExp _punctuationRegex = RegExp(
    r"[:\-'’!?./,_()\[\]«»&*+~`^=|\\;@#]+",
  );
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  /// Normalizes a title according to PRD Formula 1 Step 2:
  /// lowercase, diacritics/ligatures folded, editorial tags stripped,
  /// common romaji phonetic variants folded, punctuation collapsed.
  static String normalizeTitle(String raw) {
    var text = raw.trim().toLowerCase();
    if (text.isEmpty) return '';

    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      buffer.write(_diacriticMap[char] ?? char);
    }
    text = buffer.toString();

    text = text.replaceAll(_editorialBracketTag, ' ');
    text = text.replaceAll(_punctuationRegex, ' ');
    text = text.replaceAll(_whitespaceRegex, ' ').trim();
    text = text.replaceAll(_trailingEditorialWord, '').trim();

    // Common romaji phonetic equivalences.
    text = text
        .replaceAll('ou', 'o')
        .replaceAll('uu', 'u')
        .replaceAll('oo', 'o')
        .replaceAll(RegExp(r'\bwo\b'), 'o');

    return text.replaceAll(_whitespaceRegex, ' ').trim();
  }

  /// Extracts significant tokens `T(x)`, dropping short stop-words when
  /// more than 1 token is present.
  static Set<String> significantTokens(String normalized) {
    final words = normalized
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return const <String>{};
    if (words.length <= 1) return words.toSet();
    final filtered = words.where((word) => !_stopWords.contains(word)).toSet();
    return filtered.isNotEmpty ? filtered : words.toSet();
  }

  /// Computes exact Formula 1 pair score `S_raw(c, v)` for two normalized titles.
  static ({double score, bool isExact}) scoreNormalizedPair(
    String candidateNorm,
    String variantNorm,
  ) {
    if (candidateNorm.isEmpty || variantNorm.isEmpty) {
      return (score: 0.0, isExact: false);
    }
    if (candidateNorm == variantNorm) {
      return (score: 1.0, isExact: true);
    }

    final candTokens = significantTokens(candidateNorm);
    final varTokens = significantTokens(variantNorm);
    final intersection = candTokens.intersection(varTokens).length;
    final union = candTokens.union(varTokens).length;
    final jaccard = union == 0 ? 0.0 : intersection / union;

    final maxLen = math.max(candidateNorm.length, variantNorm.length);
    final minLen = math.min(candidateNorm.length, variantNorm.length);
    final lev = levenshteinDistance(candidateNorm, variantNorm);
    final levenshteinSim = maxLen == 0 ? 0.0 : 1.0 - (lev / maxLen);

    final lengthRatio = maxLen == 0 ? 0.0 : minLen / maxLen;
    final containsOnBoundary =
        _containsWordBoundary(candidateNorm, variantNorm) ||
        _containsWordBoundary(variantNorm, candidateNorm);
    final coverage = containsOnBoundary
        ? lengthRatio
        : 0.5 * lengthRatio * jaccard;

    final rawScore =
        (0.45 * jaccard) + (0.30 * levenshteinSim) + (0.25 * coverage);
    return (score: rawScore.clamp(0.0, 1.0), isExact: false);
  }

  /// Scores a [SourceMangaCandidate] against all variants of [manga] using
  /// Formula 1 (`0.85^d` penalty + single-word cap `<= 0.79`).
  static ScoredMangaCandidate scoreCandidate({
    required AnilistManga manga,
    required SourceMangaCandidate candidate,
  }) {
    final variants = manga.titleVariants
        .map((raw) => (raw: raw, norm: normalizeTitle(raw)))
        .where((entry) => entry.norm.isNotEmpty)
        .toList(growable: false);

    if (variants.isEmpty) {
      return ScoredMangaCandidate(
        candidate: candidate,
        score: 0.0,
        matchedVariant: manga.bestTitle,
      );
    }

    var bestScore = -1.0;
    var bestVariantRaw = variants.first.raw;
    var bestVariantNorm = variants.first.norm;
    var bestCandidateNorm = '';
    var bestExact = false;

    for (final candidateTitle in candidate.allTitles) {
      final candidateNorm = normalizeTitle(candidateTitle);
      if (candidateNorm.isEmpty) continue;
      for (final variant in variants) {
        final pair = scoreNormalizedPair(candidateNorm, variant.norm);
        if (pair.score > bestScore) {
          bestScore = pair.score;
          bestVariantRaw = variant.raw;
          bestVariantNorm = variant.norm;
          bestCandidateNorm = candidateNorm;
          bestExact = pair.isExact;
        }
      }
    }

    if (bestScore < 0) bestScore = 0.0;

    final dropped = candidate.droppedWords < 0 ? 0 : candidate.droppedWords;
    var finalScore = bestScore * math.pow(droppedWordPenaltyBase, dropped);

    // Single-word guard: prevents `"Kingdom"` from auto-matching `"Kingdom of Ruin"`.
    final bestVariantTokens = significantTokens(bestVariantNorm);
    if (bestVariantTokens.length == 1 &&
        bestCandidateNorm != bestVariantNorm &&
        finalScore > singleWordCap) {
      finalScore = singleWordCap;
    }

    return ScoredMangaCandidate(
      candidate: candidate,
      score: finalScore.clamp(0.0, 1.0),
      matchedVariant: bestVariantRaw,
      isExactNormalizedMatch: bestExact && dropped == 0,
    );
  }

  /// Evaluates a list of already-scored candidates (sorted descending) into a
  /// deterministic [MatchConfidenceTier] decision.
  static SourceMatchResult evaluateScoredCandidates(
    List<ScoredMangaCandidate> scored, {
    String? activeSourceId,
  }) {
    if (scored.isEmpty) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: const <ScoredMangaCandidate>[],
        activeSourceId: activeSourceId,
      );
    }

    final sorted = List<ScoredMangaCandidate>.of(scored)
      ..sort((a, b) => b.score.compareTo(a.score));
    final top = sorted.take(maxCandidatesReturned).toList(growable: false);
    final best = top.first;

    if (best.score < ambiguousThreshold) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: top,
        activeSourceId: activeSourceId,
      );
    }

    if (best.isExactNormalizedMatch && best.candidate.droppedWords == 0) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.exact,
        selectedCandidate: best.candidate,
        candidates: top,
        activeSourceId: best.candidate.sourceId,
      );
    }

    final secondScore = top.length > 1 ? top[1].score : null;
    if (best.score >= highConfidenceThreshold &&
        (secondScore == null ||
            (best.score - secondScore) >= minTopTwoMargin)) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.high,
        selectedCandidate: best.candidate,
        candidates: top,
        activeSourceId: best.candidate.sourceId,
      );
    }

    return SourceMatchResult(
      confidence: MatchConfidenceTier.ambiguous,
      candidates: top,
      activeSourceId: best.candidate.sourceId,
    );
  }

  /// Builds bounded fallback queries for a title variant: never drops a
  /// multi-word title below 2 significant words.
  static List<({String query, int droppedWords})> buildBoundedFallbackQueries(
    String rawVariant,
  ) {
    final trimmed = rawVariant.trim();
    if (trimmed.isEmpty) return const [];
    final words = trimmed.split(_whitespaceRegex);
    final queries = <({String query, int droppedWords})>[
      (query: trimmed, droppedWords: 0),
    ];

    if (words.length <= 2) {
      return queries;
    }

    for (var length = words.length - 1; length >= 2; length--) {
      final candidateQuery = words.sublist(0, length).join(' ');
      if (significantTokens(normalizeTitle(candidateQuery)).length < 2) {
        break;
      }
      queries.add((query: candidateQuery, droppedWords: words.length - length));
    }
    return queries;
  }

  /// Resolves a manga across one or more ordered [connectors]:
  /// 1. Confirmed [ManualAssociation] (fast-path or title search)
  /// 2. Primary enabled connector (bounded search + Formula 1 + `findChapters >= 1`)
  /// 3. Automatic fallback to secondary enabled connectors if `none`
  /// 4. Aggregated top 5 ambiguous candidates (never silently opens `< 0.80`).
  Future<SourceMatchResult> resolve({
    required AnilistManga manga,
    required List<MangaSourceConnector> connectors,
    required MangaLanguage language,
    ManualAssociation? savedAssociation,
  }) async {
    if (connectors.isEmpty) {
      return const SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: <ScoredMangaCandidate>[],
      );
    }

    // 1. Confirmed manual association takes absolute priority.
    if (savedAssociation != null && savedAssociation.isUserConfirmed) {
      final manualResult = await _resolveManualAssociation(
        manga: manga,
        connectors: connectors,
        fallbackLanguage: language,
        association: savedAssociation,
      );
      if (manualResult != null) return manualResult;
    }

    final aggregatedCandidates = <String, ScoredMangaCandidate>{};
    final emptyCandidateKeys = <String>{};
    Object? lastError;

    for (final connector in connectors) {
      try {
        final connectorCandidates = await _searchConnectorCandidates(
          manga: manga,
          connector: connector,
          language: language,
        );
        final scored = connectorCandidates
            .map(
              (candidate) => scoreCandidate(manga: manga, candidate: candidate),
            )
            .toList(growable: false);

        for (final item in scored) {
          final key = '${item.candidate.sourceId}::${item.candidate.readerUrl}';
          final existing = aggregatedCandidates[key];
          if (existing == null || item.score > existing.score) {
            aggregatedCandidates[key] = item;
          }
        }

        final decision = evaluateScoredCandidates(
          scored,
          activeSourceId: connector.sourceId,
        );

        if (decision.isAutoResolved && decision.selectedCandidate != null) {
          final verified = await _verifyChaptersForAutoMatch(
            manga: manga,
            connector: connector,
            decision: decision,
            emptyCandidateKeys: emptyCandidateKeys,
          );
          if (verified != null) return verified;
        }
      } catch (error) {
        lastError = error;
        continue;
      }
    }

    aggregatedCandidates.removeWhere(
      (key, _) => emptyCandidateKeys.contains(key),
    );

    if (aggregatedCandidates.isEmpty && lastError != null) {
      throw lastError;
    }

    final allScored = aggregatedCandidates.values.toList(growable: false)
      ..sort((a, b) => b.score.compareTo(a.score));
    final top = allScored.take(maxCandidatesReturned).toList(growable: false);
    if (top.isEmpty || top.first.score < ambiguousThreshold) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: top,
        activeSourceId: connectors.first.sourceId,
      );
    }

    return SourceMatchResult(
      confidence: MatchConfidenceTier.ambiguous,
      candidates: top,
      activeSourceId: top.first.candidate.sourceId,
    );
  }

  Future<SourceMatchResult?> _resolveManualAssociation({
    required AnilistManga manga,
    required List<MangaSourceConnector> connectors,
    required MangaLanguage fallbackLanguage,
    required ManualAssociation association,
  }) async {
    final connector =
        connectors
            .where((item) => item.sourceId == association.sourceId)
            .firstOrNull ??
        connectors.first;

    final resolvedLang = association.language == 'va'
        ? MangaLanguage.va
        : association.language == 'vf'
        ? MangaLanguage.vf
        : fallbackLanguage;

    if (association.cataloguePath != null && association.readerPath != null) {
      final baseUri = connector.configuration.baseUri;
      final candidate = SourceMangaCandidate(
        id: association.cataloguePath!,
        sourceId: connector.sourceId,
        title: association.title,
        catalogueUrl: baseUri.resolve(association.cataloguePath!),
        readerUrl: baseUri.resolve(association.readerPath!),
        language: resolvedLang,
      );
      final chapters = await connector.findChapters(candidate);
      if (chapters.isNotEmpty) {
        return SourceMatchResult(
          confidence: MatchConfidenceTier.exact,
          selectedCandidate: candidate,
          candidates: [
            ScoredMangaCandidate(
              candidate: candidate,
              score: 1.0,
              matchedVariant: association.title,
              isExactNormalizedMatch: true,
            ),
          ],
          chapters: chapters,
          matchedViaManualAssociation: true,
          activeSourceId: connector.sourceId,
        );
      }
    }

    final results = await connector.search(
      query: association.title,
      language: resolvedLang,
    );
    if (results.isEmpty) return null;
    final targetNorm = normalizeTitle(association.title);
    final chosen = results.firstWhere(
      (item) => normalizeTitle(item.title) == targetNorm,
      orElse: () => results.first,
    );
    final chapters = await connector.findChapters(chosen);
    if (chapters.isEmpty) return null;
    return SourceMatchResult(
      confidence: MatchConfidenceTier.exact,
      selectedCandidate: chosen,
      candidates: [
        ScoredMangaCandidate(
          candidate: chosen,
          score: 1.0,
          matchedVariant: association.title,
          isExactNormalizedMatch: true,
        ),
      ],
      chapters: chapters,
      matchedViaManualAssociation: true,
      activeSourceId: connector.sourceId,
    );
  }

  Future<List<SourceMangaCandidate>> _searchConnectorCandidates({
    required AnilistManga manga,
    required MangaSourceConnector connector,
    required MangaLanguage language,
  }) async {
    final primaryVariants = _selectQueryVariants(manga);
    final collected = <String, SourceMangaCandidate>{};

    for (final variant in primaryVariants) {
      final fallbackQueries = buildBoundedFallbackQueries(variant);
      for (final attempt in fallbackQueries) {
        final hits = await connector.search(
          query: attempt.query,
          language: language,
        );
        if (hits.isEmpty) continue;
        for (final hit in hits) {
          final tagged = hit.copyWith(droppedWords: attempt.droppedWords);
          final key = tagged.readerUrl.toString();
          final existing = collected[key];
          if (existing == null || tagged.droppedWords < existing.droppedWords) {
            collected[key] = tagged;
          }
        }
        // Stop degrading this variant once candidates are found.
        break;
      }

      // Fast exit if we already have an exact normalized hit at d == 0.
      final hasExact = collected.values.any(
        (c) =>
            scoreCandidate(manga: manga, candidate: c).isExactNormalizedMatch,
      );
      if (hasExact) break;
    }

    return collected.values.toList(growable: false);
  }

  Future<SourceMatchResult?> _verifyChaptersForAutoMatch({
    required AnilistManga manga,
    required MangaSourceConnector connector,
    required SourceMatchResult decision,
    required Set<String> emptyCandidateKeys,
  }) async {
    final primary = decision.selectedCandidate!;
    final primaryChapters = await connector.findChapters(primary);
    if (primaryChapters.isNotEmpty &&
        _workTitleMatchesManga(manga, primary, primaryChapters)) {
      return SourceMatchResult(
        confidence: decision.confidence,
        selectedCandidate: primary,
        candidates: decision.candidates,
        chapters: primaryChapters,
        activeSourceId: connector.sourceId,
      );
    }
    emptyCandidateKeys.add('${primary.sourceId}::${primary.readerUrl}');

    // Post-match verification: if the auto-selected candidate has 0 chapters
    // or its reader work title (`#titreOeuvre`) points to a different work
    // (e.g. Boruto under `/catalogue/naruto/`), discard it and try the next
    // eligible candidate (>= 0.80), otherwise fall back without auto-opening.
    for (final alt in decision.candidates.skip(1)) {
      if (alt.score < highConfidenceThreshold) break;
      final chapters = await connector.findChapters(alt.candidate);
      if (chapters.isNotEmpty &&
          _workTitleMatchesManga(manga, alt.candidate, chapters)) {
        return SourceMatchResult(
          confidence: MatchConfidenceTier.high,
          selectedCandidate: alt.candidate,
          candidates: decision.candidates,
          chapters: chapters,
          activeSourceId: connector.sourceId,
        );
      }
      emptyCandidateKeys.add(
        '${alt.candidate.sourceId}::${alt.candidate.readerUrl}',
      );
    }
    return null;
  }

  /// Verifies that the work title reported by the reader page itself
  /// (`MangaChapter.sourceWorkTitle`, e.g. `#titreOeuvre` on Anime-Sama)
  /// still matches [manga] above [highConfidenceThreshold].
  bool _workTitleMatchesManga(
    AnilistManga manga,
    SourceMangaCandidate candidate,
    List<MangaChapter> chapters,
  ) {
    final workTitle = chapters.first.sourceWorkTitle?.trim();
    if (workTitle == null || workTitle.isEmpty) return true;
    final probe = SourceMangaCandidate(
      id: candidate.id,
      sourceId: candidate.sourceId,
      title: workTitle,
      catalogueUrl: candidate.catalogueUrl,
      readerUrl: candidate.readerUrl,
      language: candidate.language,
      droppedWords: 0,
    );
    final scored = scoreCandidate(manga: manga, candidate: probe);
    return scored.score >= highConfidenceThreshold;
  }

  List<String> _selectQueryVariants(AnilistManga manga) {
    final variants = <String>[];
    final seenNormalized = <String>{};
    for (final raw in manga.titleVariants) {
      final norm = normalizeTitle(raw);
      if (norm.isEmpty) continue;
      if (seenNormalized.add(norm)) {
        variants.add(raw.trim());
      }
      if (variants.length >= 3) break;
    }
    return variants;
  }

  static bool _containsWordBoundary(String haystack, String needle) {
    if (needle.isEmpty || needle.length > haystack.length) return false;
    final pattern = RegExp('(?:^|\\s)${RegExp.escape(needle)}(?:\$|\\s)');
    return pattern.hasMatch(haystack);
  }

  static int levenshteinDistance(String left, String right) {
    if (left == right) return 0;
    if (left.isEmpty) return right.length;
    if (right.isEmpty) return left.length;

    var previous = List<int>.generate(right.length + 1, (i) => i);
    var current = List<int>.filled(right.length + 1, 0);

    for (var i = 1; i <= left.length; i++) {
      current[0] = i;
      final leftCode = left.codeUnitAt(i - 1);
      for (var j = 1; j <= right.length; j++) {
        final cost = leftCode == right.codeUnitAt(j - 1) ? 0 : 1;
        final deletion = previous[j] + 1;
        final insertion = current[j - 1] + 1;
        final substitution = previous[j - 1] + cost;
        current[j] = math.min(math.min(deletion, insertion), substitution);
      }
      final swap = previous;
      previous = current;
      current = swap;
    }
    return previous[right.length];
  }
}

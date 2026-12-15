import 'dart:math' as math;

import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

class SmartSourceMatchingService {
  const SmartSourceMatchingService();

  static const double highConfidenceThreshold = 0.92;
  static const double ambiguousThreshold = 0.50;
  static const double minTopTwoMargin = 0.08;
  static const double singleWordCap = 0.79;
  static const double spinOffConflictCap = 0.75;
  static const double droppedWordPenaltyBase = 0.85;
  static const int maxCandidatesReturned = 5;
  static const int maxLatinVariantsQueried = 8;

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

  static const List<String> _spinOffPhraseMarkers = <String>[
    'spin off',
    'spinoff',
    'side story',
    'sidestory',
    'blue vortex',
    'next generations',
    'four knights',
    'saison 2',
    'saison 3',
    'season 2',
    'season 3',
    'part 2',
    'part 3',
    'partie 2',
    'partie 3',
  ];

  static const Set<String> _spinOffTokenMarkers = <String>{
    'boruto',
    'ragnarok',
    'shippuden',
    'shippuuden',
    'gaiden',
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
  static final RegExp _latinOrDigitRegex = RegExp(r'[a-zA-Z0-9]');

  /// Normalizes a title according to PRD Formula 1:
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

  /// Extracts sequel / spin-off markers from a normalized title so that a main
  /// series (e.g. `"Solo Leveling"`) never auto-matches its sequel/spin-off
  /// (`"Solo Leveling Ragnarok"`) or vice-versa.
  static Set<String> extractSpinOffMarkers(String normalized) {
    if (normalized.isEmpty) return const <String>{};
    final markers = <String>{};
    for (final phrase in _spinOffPhraseMarkers) {
      final normalizedPhrase = normalizeTitle(phrase);
      if (normalizedPhrase.isNotEmpty &&
          _containsWordBoundary(normalized, normalizedPhrase)) {
        markers.add(normalizedPhrase);
      }
    }
    final words = normalized
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    for (final word in words) {
      if (_spinOffTokenMarkers.contains(word)) {
        markers.add(word);
      }
    }
    // Trailing `:re` (e.g. `Tokyo Ghoul:re` -> `tokyo ghoul re`), without
    // flagging leading `Re:Zero` (`re zero`).
    if (words.length >= 2 && words.last == 're') {
      markers.add('trailing_re');
    }
    return markers;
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
  /// the 4-Lock engine:
  /// - Lock 1: Exact AniList ID bridge (`linkedAnilistId == manga.id` -> `1.0`)
  /// - Lock 2: All variants + discovered French titles (`extraKnownVariants`)
  /// - Lock 3: `0.85^d` penalty, single-word cap (`<= 0.79`), and symmetric
  ///   sequel/spin-off conflict guard (`<= 0.75`).
  static ScoredMangaCandidate scoreCandidate({
    required AnilistManga manga,
    required SourceMangaCandidate candidate,
    List<String> extraKnownVariants = const <String>[],
  }) {
    if (candidate.isVerifiedForAnilist(manga.id)) {
      return ScoredMangaCandidate(
        candidate: candidate,
        score: 1.0,
        matchedVariant: manga.bestTitle,
        isExactNormalizedMatch: true,
        isVerifiedAnilistId: true,
      );
    }

    final rawVariantList = <String>[
      ...extraKnownVariants,
      ...manga.titleVariants,
    ];
    final seenNorms = <String>{};
    final variants = <({String raw, String norm})>[];
    for (final raw in rawVariantList) {
      final norm = normalizeTitle(raw);
      if (norm.isEmpty) continue;
      if (seenNorms.add(norm)) {
        variants.add((raw: raw.trim(), norm: norm));
      }
    }

    if (variants.isEmpty) {
      return ScoredMangaCandidate(
        candidate: candidate,
        score: 0.0,
        matchedVariant: manga.bestTitle,
      );
    }

    final mangaMarkers = <String>{
      for (final v in variants) ...extractSpinOffMarkers(v.norm),
    };

    var bestScore = -1.0;
    var bestVariantRaw = variants.first.raw;
    var bestVariantNorm = variants.first.norm;
    var bestCandidateNorm = '';
    var bestExact = false;
    var bestHasSpinOffConflict = false;

    for (final candidateTitle in candidate.allTitles) {
      final candidateNorm = normalizeTitle(candidateTitle);
      if (candidateNorm.isEmpty) continue;
      final candMarkers = extractSpinOffMarkers(candidateNorm);
      final extraCandMarkers = candMarkers.difference(mangaMarkers);

      for (final variant in variants) {
        final variantMarkers = extractSpinOffMarkers(variant.norm);
        final missingVariantMarkers = variantMarkers.difference(candMarkers);
        final hasConflict =
            extraCandMarkers.isNotEmpty || missingVariantMarkers.isNotEmpty;

        final pair = scoreNormalizedPair(candidateNorm, variant.norm);
        var adjustedPairScore = pair.score;
        var adjustedExact = pair.isExact;
        if (hasConflict) {
          adjustedExact = false;
          if (adjustedPairScore > spinOffConflictCap) {
            adjustedPairScore = spinOffConflictCap;
          }
        }

        if (adjustedPairScore > bestScore ||
            (adjustedPairScore == bestScore &&
                !hasConflict &&
                bestHasSpinOffConflict)) {
          bestScore = adjustedPairScore;
          bestVariantRaw = variant.raw;
          bestVariantNorm = variant.norm;
          bestCandidateNorm = candidateNorm;
          bestExact = adjustedExact;
          bestHasSpinOffConflict = hasConflict;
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

    if (bestHasSpinOffConflict && finalScore > spinOffConflictCap) {
      finalScore = spinOffConflictCap;
    }

    return ScoredMangaCandidate(
      candidate: candidate,
      score: finalScore.clamp(0.0, 1.0),
      matchedVariant: bestVariantRaw,
      isExactNormalizedMatch:
          bestExact && dropped == 0 && !bestHasSpinOffConflict,
      hasSpinOffConflict: bestHasSpinOffConflict,
    );
  }

  /// Evaluates a list of already-scored candidates into a deterministic
  /// [MatchConfidenceTier] decision (`exact`, `high >= 0.92`, `ambiguous`, `none`).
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

    final sorted = List<ScoredMangaCandidate>.of(scored)..sort(_compareScored);
    final top = sorted.take(maxCandidatesReturned).toList(growable: false);
    final best = top.first;

    if (best.score < ambiguousThreshold) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: top,
        activeSourceId: activeSourceId,
      );
    }

    if (best.isVerifiedAnilistId ||
        (best.isExactNormalizedMatch &&
            best.candidate.droppedWords == 0 &&
            !best.hasSpinOffConflict)) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.exact,
        selectedCandidate: best.candidate,
        candidates: top,
        activeSourceId: best.candidate.sourceId,
      );
    }

    final secondScore = top.length > 1 ? top[1].score : null;
    if (!best.hasSpinOffConflict &&
        best.score >= highConfidenceThreshold &&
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

  static int _compareScored(ScoredMangaCandidate a, ScoredMangaCandidate b) {
    if (a.isVerifiedAnilistId != b.isVerifiedAnilistId) {
      return a.isVerifiedAnilistId ? -1 : 1;
    }
    return b.score.compareTo(a.score);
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

  /// Resolves a manga across ordered [connectors] using the 4-Lock protocol:
  /// 1. Confirmed [ManualAssociation] takes absolute priority.
  /// 2. Pre-queries MangaDex (when enabled) to extract exact `links.al == manga.id`
  ///    and official `frenchAltTitles`, injecting them into Anime-Sama search.
  /// 3. Evaluates all enabled connectors; when [preferFirstConnectorStrictly]
  ///    is `false` (default auto-open), arbitrates between certified matches in
  ///    [language] by picking the source with the highest latest chapter number
  ///    (breaking ties by connector priority order).
  /// 4. If [language] is `VF` and 0 VF chapters exist on any certified source,
  ///    automatically falls back to certified `VA` chapters with
  ///    `isLanguageFallback = true`.
  /// 5. Never silently opens `< 0.92` / spin-off conflicts / incoherent counts.
  Future<SourceMatchResult> resolve({
    required AnilistManga manga,
    required List<MangaSourceConnector> connectors,
    required MangaLanguage language,
    ManualAssociation? savedAssociation,
    bool preferFirstConnectorStrictly = false,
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

    final rawCandidatesByConnector = <String, List<SourceMangaCandidate>>{};
    final discoveredFrenchVariants = <String>[];
    Object? lastError;

    // 2. Lock 1 pre-pass: if MangaDex is enabled, fetch its candidates first so
    // any verified `links.al == manga.id` match enriches `discoveredFrenchVariants`
    // for Anime-Sama before Anime-Sama runs.
    final mangadexConnector = connectors
        .where((c) => c.sourceId == KumoDatabase.mangadexSourceId)
        .firstOrNull;
    if (mangadexConnector != null) {
      try {
        final dexHits = await _searchConnectorCandidates(
          manga: manga,
          connector: mangadexConnector,
          language: language,
          extraPriorityVariants: const <String>[],
        );
        rawCandidatesByConnector[mangadexConnector.sourceId] = dexHits;
        for (final hit in dexHits) {
          if (hit.isVerifiedForAnilist(manga.id)) {
            discoveredFrenchVariants.addAll(hit.frenchAltTitles);
          }
        }
      } catch (error) {
        lastError = error;
      }
    }

    // Search remaining connectors using all variants + discovered French titles.
    for (final connector in connectors) {
      if (rawCandidatesByConnector.containsKey(connector.sourceId)) continue;
      try {
        final hits = await _searchConnectorCandidates(
          manga: manga,
          connector: connector,
          language: language,
          extraPriorityVariants: discoveredFrenchVariants,
        );
        rawCandidatesByConnector[connector.sourceId] = hits;
      } catch (error) {
        lastError = error;
      }
    }

    final aggregatedCandidates = <String, ScoredMangaCandidate>{};
    final emptyCandidateKeys = <String>{};
    final verifiedMatches = <_VerifiedConnectorMatch>[];
    final certifiedCandidatesForVaFallback =
        <({MangaSourceConnector connector, ScoredMangaCandidate scored})>[];

    for (
      var priorityIndex = 0;
      priorityIndex < connectors.length;
      priorityIndex++
    ) {
      final connector = connectors[priorityIndex];
      final connectorCandidates = rawCandidatesByConnector[connector.sourceId];
      if (connectorCandidates == null) continue;

      final scored = connectorCandidates
          .map(
            (candidate) => scoreCandidate(
              manga: manga,
              candidate: candidate,
              extraKnownVariants: discoveredFrenchVariants,
            ),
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
        // Remember certified candidates in case VF has 0 chapters and VA fallback is needed.
        for (final cand in decision.candidates) {
          if (cand.isVerifiedAnilistId ||
              cand.isExactNormalizedMatch ||
              cand.score >= highConfidenceThreshold) {
            certifiedCandidatesForVaFallback.add((
              connector: connector,
              scored: cand,
            ));
          }
        }

        try {
          final verified = await _verifyChaptersForAutoMatch(
            manga: manga,
            connector: connector,
            decision: decision,
            emptyCandidateKeys: emptyCandidateKeys,
            extraKnownVariants: discoveredFrenchVariants,
            resolvedLanguage: language,
            isLanguageFallback: false,
          );
          if (verified != null) {
            verifiedMatches.add(
              _VerifiedConnectorMatch(
                result: verified,
                priorityIndex: priorityIndex,
                maxChapterNumber: _maxChapterNumeric(verified.chapters),
              ),
            );
            if (preferFirstConnectorStrictly && priorityIndex == 0) {
              break;
            }
          }
        } catch (error) {
          lastError = error;
        }
      }
    }

    if (verifiedMatches.isNotEmpty) {
      final certifiedIds = verifiedMatches
          .map((m) => m.result.activeSourceId)
          .whereType<String>()
          .toSet()
          .toList(growable: false);
      if (!preferFirstConnectorStrictly && verifiedMatches.length > 1) {
        verifiedMatches.sort((a, b) {
          final chapterComparison = b.maxChapterNumber.compareTo(
            a.maxChapterNumber,
          );
          if (chapterComparison != 0) return chapterComparison;
          return a.priorityIndex.compareTo(b.priorityIndex);
        });
      }
      final winner = verifiedMatches.first.result;
      return SourceMatchResult(
        confidence: winner.confidence,
        selectedCandidate: winner.selectedCandidate,
        candidates: winner.candidates,
        chapters: winner.chapters,
        matchedViaManualAssociation: winner.matchedViaManualAssociation,
        activeSourceId: winner.activeSourceId,
        resolvedLanguage: language,
        isLanguageFallback: false,
        certifiedSourceIds: certifiedIds,
      );
    }

    // 4. Automatic Verified VA Fallback when VF has 0 chapters everywhere.
    if (language == MangaLanguage.vf) {
      final vaFallback = await _tryVerifiedVaFallback(
        manga: manga,
        connectors: connectors,
        existingCertified: certifiedCandidatesForVaFallback,
        extraKnownVariants: discoveredFrenchVariants,
      );
      if (vaFallback != null) return vaFallback;
    }

    aggregatedCandidates.removeWhere(
      (key, _) => emptyCandidateKeys.contains(key),
    );

    if (aggregatedCandidates.isEmpty && lastError != null) {
      throw lastError;
    }

    final allScored = aggregatedCandidates.values.toList(growable: false)
      ..sort(_compareScored);
    final top = allScored.take(maxCandidatesReturned).toList(growable: false);
    if (top.isEmpty || top.first.score < ambiguousThreshold) {
      return SourceMatchResult(
        confidence: MatchConfidenceTier.none,
        candidates: top,
        activeSourceId: connectors.first.sourceId,
        resolvedLanguage: language,
      );
    }

    return SourceMatchResult(
      confidence: MatchConfidenceTier.ambiguous,
      candidates: top,
      activeSourceId: top.first.candidate.sourceId,
      resolvedLanguage: language,
    );
  }

  Future<SourceMatchResult?> _tryVerifiedVaFallback({
    required AnilistManga manga,
    required List<MangaSourceConnector> connectors,
    required List<
      ({MangaSourceConnector connector, ScoredMangaCandidate scored})
    >
    existingCertified,
    required List<String> extraKnownVariants,
  }) async {
    final vaMatches = <_VerifiedConnectorMatch>[];

    // 1. Check already-certified candidates (e.g. MangaDex `links.al == manga.id`) in VA.
    for (final entry in existingCertified) {
      if (!entry.connector.supportedLanguages.contains(MangaLanguage.va)) {
        continue;
      }
      final vaCandidate = entry.scored.candidate.copyWith(
        language: MangaLanguage.va,
      );
      try {
        final chapters = await entry.connector.findChapters(vaCandidate);
        if (chapters.isNotEmpty &&
            _workTitleMatchesManga(
              manga,
              vaCandidate,
              chapters,
              isVerifiedId: entry.scored.isVerifiedAnilistId,
              extraKnownVariants: extraKnownVariants,
            ) &&
            _isChapterCountCoherent(
              manga,
              chapters,
              isVerifiedId: entry.scored.isVerifiedAnilistId,
            )) {
          final priorityIndex = connectors.indexOf(entry.connector);
          vaMatches.add(
            _VerifiedConnectorMatch(
              result: SourceMatchResult(
                confidence:
                    entry.scored.isVerifiedAnilistId ||
                        entry.scored.isExactNormalizedMatch
                    ? MatchConfidenceTier.exact
                    : MatchConfidenceTier.high,
                selectedCandidate: vaCandidate,
                candidates: <ScoredMangaCandidate>[
                  ScoredMangaCandidate(
                    candidate: vaCandidate,
                    score: entry.scored.score,
                    matchedVariant: entry.scored.matchedVariant,
                    isExactNormalizedMatch: entry.scored.isExactNormalizedMatch,
                    isVerifiedAnilistId: entry.scored.isVerifiedAnilistId,
                  ),
                ],
                chapters: chapters,
                activeSourceId: entry.connector.sourceId,
                resolvedLanguage: MangaLanguage.va,
                isLanguageFallback: true,
              ),
              priorityIndex: priorityIndex < 0 ? 99 : priorityIndex,
              maxChapterNumber: _maxChapterNumeric(chapters),
            ),
          );
        }
      } catch (_) {
        // Ignore VA fallback connector errors safely.
      }
    }

    if (vaMatches.isEmpty) return null;

    vaMatches.sort((a, b) {
      final chapterComparison = b.maxChapterNumber.compareTo(
        a.maxChapterNumber,
      );
      if (chapterComparison != 0) return chapterComparison;
      return a.priorityIndex.compareTo(b.priorityIndex);
    });
    final winner = vaMatches.first.result;
    final certifiedIds = vaMatches
        .map((m) => m.result.activeSourceId)
        .whereType<String>()
        .toSet()
        .toList(growable: false);
    return SourceMatchResult(
      confidence: winner.confidence,
      selectedCandidate: winner.selectedCandidate,
      candidates: winner.candidates,
      chapters: winner.chapters,
      activeSourceId: winner.activeSourceId,
      resolvedLanguage: MangaLanguage.va,
      isLanguageFallback: true,
      certifiedSourceIds: certifiedIds,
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
          resolvedLanguage: resolvedLang,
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
      resolvedLanguage: resolvedLang,
    );
  }

  Future<List<SourceMangaCandidate>> _searchConnectorCandidates({
    required AnilistManga manga,
    required MangaSourceConnector connector,
    required MangaLanguage language,
    required List<String> extraPriorityVariants,
  }) async {
    final primaryVariants = _selectQueryVariants(
      manga,
      extraPriorityVariants: extraPriorityVariants,
    );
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

      // Fast exit if we already have a verified AniList ID or exact normalized hit at d == 0.
      final hasExact = collected.values.any((c) {
        final scored = scoreCandidate(
          manga: manga,
          candidate: c,
          extraKnownVariants: extraPriorityVariants,
        );
        return scored.isVerifiedAnilistId || scored.isExactNormalizedMatch;
      });
      if (hasExact) break;
    }

    return collected.values.toList(growable: false);
  }

  Future<SourceMatchResult?> _verifyChaptersForAutoMatch({
    required AnilistManga manga,
    required MangaSourceConnector connector,
    required SourceMatchResult decision,
    required Set<String> emptyCandidateKeys,
    required List<String> extraKnownVariants,
    required MangaLanguage resolvedLanguage,
    required bool isLanguageFallback,
  }) async {
    final primary = decision.selectedCandidate!;
    final primaryScored = decision.candidates.firstWhere(
      (c) => c.candidate.readerUrl == primary.readerUrl,
      orElse: () => scoreCandidate(
        manga: manga,
        candidate: primary,
        extraKnownVariants: extraKnownVariants,
      ),
    );
    final primaryChapters = await connector.findChapters(primary);
    if (primaryChapters.isNotEmpty &&
        _workTitleMatchesManga(
          manga,
          primary,
          primaryChapters,
          isVerifiedId: primaryScored.isVerifiedAnilistId,
          extraKnownVariants: extraKnownVariants,
        ) &&
        _isChapterCountCoherent(
          manga,
          primaryChapters,
          isVerifiedId: primaryScored.isVerifiedAnilistId,
        )) {
      return SourceMatchResult(
        confidence: decision.confidence,
        selectedCandidate: primary,
        candidates: decision.candidates,
        chapters: primaryChapters,
        activeSourceId: connector.sourceId,
        resolvedLanguage: resolvedLanguage,
        isLanguageFallback: isLanguageFallback,
      );
    }
    emptyCandidateKeys.add('${primary.sourceId}::${primary.readerUrl}');

    // Post-match verification: try next eligible candidate (>= 0.92 or verified ID).
    for (final alt in decision.candidates.skip(1)) {
      if (!alt.isVerifiedAnilistId && alt.score < highConfidenceThreshold) {
        break;
      }
      if (alt.hasSpinOffConflict) continue;
      final chapters = await connector.findChapters(alt.candidate);
      if (chapters.isNotEmpty &&
          _workTitleMatchesManga(
            manga,
            alt.candidate,
            chapters,
            isVerifiedId: alt.isVerifiedAnilistId,
            extraKnownVariants: extraKnownVariants,
          ) &&
          _isChapterCountCoherent(
            manga,
            chapters,
            isVerifiedId: alt.isVerifiedAnilistId,
          )) {
        return SourceMatchResult(
          confidence: alt.isVerifiedAnilistId
              ? MatchConfidenceTier.exact
              : MatchConfidenceTier.high,
          selectedCandidate: alt.candidate,
          candidates: decision.candidates,
          chapters: chapters,
          activeSourceId: connector.sourceId,
          resolvedLanguage: resolvedLanguage,
          isLanguageFallback: isLanguageFallback,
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
  /// still matches [manga] above [highConfidenceThreshold] and without
  /// spin-off conflict.
  bool _workTitleMatchesManga(
    AnilistManga manga,
    SourceMangaCandidate candidate,
    List<MangaChapter> chapters, {
    required bool isVerifiedId,
    required List<String> extraKnownVariants,
  }) {
    if (isVerifiedId) return true;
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
    final scored = scoreCandidate(
      manga: manga,
      candidate: probe,
      extraKnownVariants: extraKnownVariants,
    );
    return !scored.hasSpinOffConflict &&
        (scored.isExactNormalizedMatch ||
            scored.score >= highConfidenceThreshold);
  }

  /// Rejects non-ID-verified auto-matches when AniList knows the manga is
  /// `FINISHED` with `>= 20` chapters, yet the source exposes `< 25%` of that
  /// chapter count (e.g. a tiny spin-off, anthology, or one-shot homonym).
  static bool _isChapterCountCoherent(
    AnilistManga manga,
    List<MangaChapter> chapters, {
    required bool isVerifiedId,
  }) {
    if (isVerifiedId) return true;
    final expectedTotal = manga.chapters;
    if (manga.status != 'FINISHED' ||
        expectedTotal == null ||
        expectedTotal < 20) {
      return true;
    }
    final maxChapter = math.max(
      chapters.length.toDouble(),
      _maxChapterNumeric(chapters),
    );
    return maxChapter >= expectedTotal * 0.25;
  }

  static double _maxChapterNumeric(List<MangaChapter> chapters) {
    var maxNumber = 0.0;
    for (final chapter in chapters) {
      final numValue = chapter.numericNumber;
      if (numValue != null && numValue > maxNumber) {
        maxNumber = numValue;
      }
    }
    if (maxNumber > 0) return maxNumber;
    return chapters.length.toDouble();
  }

  List<String> _selectQueryVariants(
    AnilistManga manga, {
    List<String> extraPriorityVariants = const <String>[],
  }) {
    final variants = <String>[];
    final seenNormalized = <String>{};
    final allRaw = <String>[...extraPriorityVariants, ...manga.titleVariants];

    for (final raw in allRaw) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || !_latinOrDigitRegex.hasMatch(trimmed)) continue;
      final norm = normalizeTitle(trimmed);
      if (norm.isEmpty) continue;
      if (seenNormalized.add(norm)) {
        variants.add(trimmed);
      }
      if (variants.length >= maxLatinVariantsQueried) break;
    }

    // Fallback if a manga only had non-Latin native titles.
    if (variants.isEmpty) {
      for (final raw in allRaw) {
        final norm = normalizeTitle(raw);
        if (norm.isNotEmpty && seenNormalized.add(norm)) {
          variants.add(raw.trim());
        }
      }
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

class _VerifiedConnectorMatch {
  const _VerifiedConnectorMatch({
    required this.result,
    required this.priorityIndex,
    required this.maxChapterNumber,
  });

  final SourceMatchResult result;
  final int priorityIndex;
  final double maxChapterNumber;
}

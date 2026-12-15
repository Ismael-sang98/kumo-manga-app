import 'dart:async';
import 'dart:convert';

import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/config/source_url_guard.dart';

enum MangaLanguage { vf, va }

class MangaSearchResult {
  const MangaSearchResult({
    required this.id,
    required this.title,
    required this.catalogueUrl,
    required this.readerUrl,
    required this.language,
    this.altTitles = const <String>[],
    this.coverUrl,
  });

  final String id;
  final String title;
  final Uri catalogueUrl;
  final Uri readerUrl;
  final MangaLanguage language;
  final List<String> altTitles;
  final String? coverUrl;
}

class MangaChapter {
  const MangaChapter({
    required this.id,
    required this.title,
    required this.sourceIndex,
    required this.pageUrls,
    required this.headers,
    this.sourceId = 'anime_sama',
    this.externalChapterId,
    this.sourceWorkTitle,
  });

  final String id;
  final String title;

  /// Position d'origine fournie par la source, uniquement utilisée pour
  /// retrouver les anciens téléchargements créés avant la version 2.
  final int sourceIndex;
  final List<Uri> pageUrls;

  /// À transmettre au composant qui télécharge les images.
  final Map<String, String> headers;

  /// Identifiant canonique du connecteur source (`anime_sama`, `mangadex`).
  final String sourceId;

  /// Identifiant distant optionnel (ex. UUID chapitre MangaDex pour `/at-home/server/{id}`).
  final String? externalChapterId;

  /// Titre réel de l'œuvre annoncé par le lecteur source (ex. `#titreOeuvre` sur Anime-Sama),
  /// utilisé pour détecter les redirections de franchise (ex. Naruto -> Boruto).
  final String? sourceWorkTitle;

  Map<String, dynamic> toLocalJson() => {
    'id': id,
    'title': title,
    'sourceIndex': sourceIndex,
    'pageUrls': pageUrls.map((url) => url.toString()).toList(growable: false),
    'headers': headers,
    'sourceId': sourceId,
    if (externalChapterId != null) 'externalChapterId': externalChapterId,
    if (sourceWorkTitle != null) 'sourceWorkTitle': sourceWorkTitle,
  };

  factory MangaChapter.fromLocalJson(Map<String, dynamic> json) {
    final rawUrls = json['pageUrls'];
    final rawHeaders = json['headers'];
    return MangaChapter(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Chapitre',
      sourceIndex: switch (json['sourceIndex']) {
        int value => value,
        num value => value.toInt(),
        String value => int.tryParse(value) ?? 0,
        _ => 0,
      },
      pageUrls: List<Uri>.unmodifiable(
        (rawUrls is List ? rawUrls : const <Object?>[])
            .map((value) => Uri.tryParse(value.toString()))
            .whereType<Uri>(),
      ),
      headers: Map<String, String>.unmodifiable(
        rawHeaders is Map
            ? rawHeaders.map(
                (key, value) => MapEntry(key.toString(), value.toString()),
              )
            : const <String, String>{},
      ),
      sourceId: json['sourceId']?.toString() ?? 'anime_sama',
      externalChapterId: json['externalChapterId']?.toString(),
      sourceWorkTitle: json['sourceWorkTitle']?.toString(),
    );
  }

  double? get numericNumber => double.tryParse(
    id.replaceFirst(',', '.').replaceAll(RegExp(r'[^0-9.]'), ''),
  );

  int? get anilistProgress {
    final number = numericNumber;
    if (number == null || number < 1) return null;
    return number.floor();
  }
}

enum MangaProviderFailure {
  unreachable,
  timeout,
  invalidCertificate,
  unexpectedStatus,
  unrecognizedStructure,
  invalidSourceUrl,
}

class MangaProviderException implements Exception {
  const MangaProviderException(this.message, {this.statusCode, this.failure});

  final String message;
  final int? statusCode;
  final MangaProviderFailure? failure;

  @override
  String toString() {
    final suffix = statusCode == null ? '' : ' (HTTP $statusCode)';
    return 'MangaProviderException: $message$suffix';
  }
}

enum MangaSourceTestStatus {
  success,
  unreachable,
  timeout,
  invalidCertificate,
  unexpectedStatus,
  unrecognizedStructure,
}

class MangaSourceTestResult {
  const MangaSourceTestResult({
    required this.status,
    required this.message,
    required this.normalizedUri,
  });

  final MangaSourceTestStatus status;
  final String message;
  final Uri normalizedUri;

  bool get isSuccess => status == MangaSourceTestStatus.success;
}

/// Provider de mangas exécuté entièrement sur l'appareil.
class MangaSamaProvider {
  MangaSamaProvider({
    required this.configuration,
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
    this.userAgent =
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36',
  }) : _client = client ?? http.Client();

  final MangaSourceConfiguration configuration;
  final http.Client _client;
  final Duration requestTimeout;
  final String userAgent;

  Uri get baseUri => configuration.baseUri;
  Uri get searchEndpoint =>
      configuration.resolve('template-php/defaut/fetch.php');

  Uri chapterEndpoint(String workName) => configuration
      .resolve('s2/scans/get_nb_chap_et_img.php')
      .replace(queryParameters: {'oeuvre': workName});

  Uri scanImageUrl({
    required String workName,
    required int chapterDirectory,
    required int pageNumber,
  }) {
    return configuration.replaceWithPathSegments([
      's2',
      'scans',
      workName,
      '$chapterDirectory',
      '$pageNumber.jpg',
    ]);
  }

  void close() => _client.close();

  Future<MangaSourceTestResult> testConnection() async {
    try {
      final response = await _postForm(searchEndpoint, const {
        'query': 'one piece',
      }, referer: baseUri);
      final document = html_parser.parse(response.body);
      if (document.querySelector('.asn-search-result') == null) {
        return MangaSourceTestResult(
          status: MangaSourceTestStatus.unrecognizedStructure,
          message:
              'Connexion établie, mais la structure de recherche du site n’est pas reconnue.',
          normalizedUri: baseUri,
        );
      }
      return MangaSourceTestResult(
        status: MangaSourceTestStatus.success,
        message: 'Connexion réussie et structure du site reconnue.',
        normalizedUri: baseUri,
      );
    } on MangaProviderException catch (error) {
      return MangaSourceTestResult(
        status: switch (error.failure) {
          MangaProviderFailure.timeout => MangaSourceTestStatus.timeout,
          MangaProviderFailure.invalidCertificate =>
            MangaSourceTestStatus.invalidCertificate,
          MangaProviderFailure.unexpectedStatus =>
            MangaSourceTestStatus.unexpectedStatus,
          MangaProviderFailure.unrecognizedStructure =>
            MangaSourceTestStatus.unrecognizedStructure,
          _ => MangaSourceTestStatus.unreachable,
        },
        message: error.message,
        normalizedUri: baseUri,
      );
    }
  }

  Future<List<MangaSearchResult>> search({
    required String query,
    MangaLanguage language = MangaLanguage.vf,
    bool allowProgressiveFallback = true,
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return const [];

    final queries = allowProgressiveFallback
        ? _progressiveQueries(cleanQuery)
        : <String>[cleanQuery];
    for (final attemptedQuery in queries) {
      final searchResponse = await _postForm(searchEndpoint, {
        'query': attemptedQuery,
      }, referer: baseUri);
      final document = html_parser.parse(searchResponse.body);
      final candidates = document
          .querySelectorAll('.asn-search-result')
          .map((element) {
            final href = element.attributes['href'];
            if (href == null || href.trim().isEmpty) return null;
            final title = element.querySelector('h3')?.text.trim();
            final rawCover = element.querySelector('img')?.attributes['src'];
            final coverUrl = SourceUrlGuard.sanitizeHttpsImageUrl(
              rawCover,
              baseUri: baseUri,
            );
            final inlineAlts = <String>[];
            for (final p in element.querySelectorAll('p')) {
              inlineAlts.addAll(_splitAlternateTitles(p.text));
            }
            return _MangaCandidate(
              title: title?.isNotEmpty == true ? title! : attemptedQuery,
              url: baseUri.resolve(href.trim()),
              altTitles: inlineAlts,
              coverUrl: coverUrl,
            );
          })
          .whereType<_MangaCandidate>()
          .toList();

      if (candidates.isEmpty) continue;
      candidates.sort(
        (a, b) => _candidateScore(
          b,
          cleanQuery,
        ).compareTo(_candidateScore(a, cleanQuery)),
      );

      final results = <MangaSearchResult>[];
      final selectedCandidates = candidates.take(15).toList(growable: false);
      const batchSize = 4;
      for (
        var offset = 0;
        offset < selectedCandidates.length;
        offset += batchSize
      ) {
        final end = offset + batchSize < selectedCandidates.length
            ? offset + batchSize
            : selectedCandidates.length;
        final batchResults = await Future.wait(
          selectedCandidates.sublist(offset, end).map((candidate) async {
            try {
              return await _readerResultsForCandidate(candidate, language);
            } on MangaProviderException {
              return const <MangaSearchResult>[];
            }
          }),
        );
        for (final candidateResults in batchResults) {
          results.addAll(candidateResults);
        }
      }

      if (results.isNotEmpty) {
        final unique = <String, MangaSearchResult>{};
        for (final result in results) {
          unique[result.readerUrl.toString()] = result;
        }
        return unique.values.toList();
      }
    }
    return const [];
  }

  Future<List<MangaSearchResult>> _readerResultsForCandidate(
    _MangaCandidate candidate,
    MangaLanguage language,
  ) async {
    final response = await _get(candidate.url, referer: baseUri);
    final pageDoc = html_parser.parse(response.body);
    final pageAltRaw = pageDoc.querySelector('#titreAlter')?.text;
    final pageCoverRaw = pageDoc
        .querySelector('#coverOeuvre')
        ?.attributes['src'];
    final resolvedCover =
        candidate.coverUrl ??
        SourceUrlGuard.sanitizeHttpsImageUrl(
          pageCoverRaw,
          baseUri: candidate.url,
        );
    final mergedCatalogueAlts = <String>{
      ...candidate.altTitles,
      if (pageAltRaw != null) ..._splitAlternateTitles(pageAltRaw),
    }.toList(growable: false);

    // Strip JS block comments and standalone line comments so commented-out
    // `panneauScan(...)` calls on Anime-Sama are never treated as live panels.
    final activeBody = response.body
        .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), ' ')
        .replaceAll(RegExp(r'(^|[\s;])//[^\n]*', multiLine: true), ' ');
    final pattern = RegExp(
      r'''panneauScan\(\s*["']([^"']+)["']\s*,\s*["']([^"']+)["']\s*\)''',
      caseSensitive: false,
    );
    final requestedLanguage = language.name.toLowerCase();
    final results = <MangaSearchResult>[];
    for (final match in pattern.allMatches(activeBody)) {
      final label = match.group(1)!.trim();
      final path = match.group(2)!.trim();
      if (label.toLowerCase() == 'nom' || path.toLowerCase() == 'url') continue;
      final normalizedPath = path.toLowerCase().replaceAll('\\', '/');
      if (!normalizedPath.contains(requestedLanguage)) continue;

      final readerUrl = _resolveFromPage(candidate.url, path);
      _requireSourceUrl(readerUrl);
      final panelResolution = _resolvePanelInfo(candidate.title, label);
      results.add(
        MangaSearchResult(
          id: readerUrl.toString(),
          title: panelResolution.title,
          catalogueUrl: candidate.url,
          readerUrl: readerUrl,
          language: language,
          altTitles: panelResolution.inheritsCatalogueAltTitles
              ? mergedCatalogueAlts
              : const <String>[],
          coverUrl: resolvedCover,
        ),
      );
    }
    return results;
  }

  static List<String> _splitAlternateTitles(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return const <String>[];
    final parts = cleaned.split(RegExp(r'\s*(?:,|/|\||;|•)\s*'));
    final seen = <String>{};
    final result = <String>[];
    for (final part in parts) {
      final item = part.trim();
      if (item.length < 2) continue;
      // Ignore pure format/genre tags often shown in `.asn-search-result p`
      if (RegExp(
        r'^(?:scans?|anime|manga|manhwa|manhua|webtoon|vf|va|vostfr|kai|film)s?$',
        caseSensitive: false,
      ).hasMatch(item)) {
        continue;
      }
      if (seen.add(item.toLowerCase())) {
        result.add(item);
      }
    }
    return result;
  }

  /// Resolves the actual work title for an Anime-Sama `panneauScan(label, path)`
  /// entry so franchise sub-panels (e.g. `"Scans Boruto"` on `/catalogue/naruto/`)
  /// are never mislabeled as the parent work (`"Naruto"`) nor inherit its altTitles,
  /// while edition panels (e.g. `"Version Originale"`, `"Noir & Blanc"`) keep the
  /// parent work title.
  static ({String title, bool inheritsCatalogueAltTitles}) _resolvePanelInfo(
    String catalogueTitle,
    String panelLabel,
  ) {
    final cleaned = panelLabel
        .replaceAll(
          RegExp(
            r'\b(?:scans?|vf|va|vostfr|fr|en|manga|manhwa|manhua|webtoon|lecture|chapitres?|officiel|official|color|colored|couleur)\b',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'[\(\)\[\]\-:–—|•/]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) {
      return (title: catalogueTitle, inheritsCatalogueAltTitles: true);
    }

    final lowerCleaned = cleaned.toLowerCase();
    final lowerCatalogue = catalogueTitle.trim().toLowerCase();
    if (lowerCleaned == lowerCatalogue) {
      return (title: catalogueTitle, inheritsCatalogueAltTitles: true);
    }

    final isEditionQualifier = RegExp(
      r'^(?:version|edition|[ée]dition|noir\s*(?:et|&)\s*blanc|n\s*&\s*b|nb|origine|originale|remake|hd|non\s*censur[ée]e?|uncensored)\b',
      caseSensitive: false,
    ).hasMatch(lowerCleaned);
    if (isEditionQualifier) {
      return (title: catalogueTitle, inheritsCatalogueAltTitles: true);
    }

    final isStructuralQualifier = RegExp(
      r'^(?:saison|partie|part|tome|arc|film|oav|ova|sp[ée]cial|spin\s*off|gaiden|sequel|suite|\d+)\b',
      caseSensitive: false,
    ).hasMatch(lowerCleaned);
    if (isStructuralQualifier) {
      return (
        title: '$catalogueTitle $cleaned',
        inheritsCatalogueAltTitles: false,
      );
    }
    return (title: cleaned, inheritsCatalogueAltTitles: false);
  }

  Future<List<MangaChapter>> findChapters(MangaSearchResult manga) async {
    _requireSourceUrl(manga.readerUrl);
    final readerResponse = await _get(
      manga.readerUrl,
      referer: manga.catalogueUrl,
    );
    final document = html_parser.parse(readerResponse.body);
    final workName = document.querySelector('#titreOeuvre')?.innerHtml;
    if (workName == null || workName.isEmpty) {
      throw const MangaProviderException(
        'Le nom du manga est introuvable dans le lecteur.',
      );
    }

    final chapterApi = chapterEndpoint(workName);
    final chapterResponse = await _get(chapterApi, referer: manga.readerUrl);

    final Object? decoded;
    try {
      decoded = jsonDecode(chapterResponse.body);
    } on FormatException {
      throw const MangaProviderException(
        'La liste des chapitres reçue est invalide.',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const MangaProviderException(
        'Format de liste des chapitres non reconnu.',
      );
    }

    final headers = Map<String, String>.unmodifiable({
      'User-Agent': userAgent,
      'Referer': manga.readerUrl.toString(),
    });
    final chapters = <MangaChapter>[];
    final entries = decoded.entries.toList();
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      final pageCount = switch (entry.value) {
        int value => value,
        num value => value.toInt(),
        String value => int.tryParse(value) ?? 0,
        _ => 0,
      };
      if (pageCount <= 0) continue;

      final directoryChapter = index + 1;
      final pages = List<Uri>.generate(
        pageCount,
        (pageIndex) => scanImageUrl(
          workName: workName,
          chapterDirectory: directoryChapter,
          pageNumber: pageIndex + 1,
        ),
        growable: false,
      );
      chapters.add(
        MangaChapter(
          id: entry.key,
          title: 'Chapitre ${entry.key}',
          sourceIndex: index,
          pageUrls: List.unmodifiable(pages),
          headers: headers,
          sourceWorkTitle: workName.trim(),
        ),
      );
    }
    chapters.sort((left, right) {
      final leftNumber = left.numericNumber;
      final rightNumber = right.numericNumber;
      if (leftNumber != null && rightNumber != null) {
        return rightNumber.compareTo(leftNumber);
      }
      if (leftNumber != null) return -1;
      if (rightNumber != null) return 1;
      return right.sourceIndex.compareTo(left.sourceIndex);
    });
    return chapters;
  }

  Future<http.Response> _get(Uri url, {Uri? referer}) async {
    _requireSourceUrl(url);
    final http.Response response;
    try {
      response = await _client
          .get(
            url,
            headers: {
              'User-Agent': userAgent,
              'Accept': 'text/html,application/json,*/*',
              if (referer != null) 'Referer': referer.toString(),
            },
          )
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const MangaProviderException(
        'Délai de connexion à la source dépassé.',
        failure: MangaProviderFailure.timeout,
      );
    } on http.ClientException catch (error) {
      throw _connectionException(error);
    } catch (error) {
      throw _connectionException(error);
    }
    _ensureSuccess(response, url);
    return response;
  }

  Future<http.Response> _postForm(
    Uri url,
    Map<String, String> fields, {
    Uri? referer,
  }) async {
    _requireSourceUrl(url);
    final http.Response response;
    try {
      response = await _client
          .post(
            url,
            headers: {
              'User-Agent': userAgent,
              'Accept': 'text/html,*/*',
              'Content-Type': 'application/x-www-form-urlencoded',
              if (referer != null) 'Referer': referer.toString(),
            },
            body: fields,
          )
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const MangaProviderException(
        'Délai de connexion à la source dépassé.',
        failure: MangaProviderFailure.timeout,
      );
    } on http.ClientException catch (error) {
      throw _connectionException(error);
    } catch (error) {
      throw _connectionException(error);
    }
    _ensureSuccess(response, url);
    return response;
  }

  void _ensureSuccess(http.Response response, Uri url) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MangaProviderException(
        'Réponse HTTP inattendue de ${url.host} (${response.statusCode}).',
        statusCode: response.statusCode,
        failure: MangaProviderFailure.unexpectedStatus,
      );
    }
  }

  MangaProviderException _connectionException(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('certificate') ||
        message.contains('handshake') ||
        message.contains('tls')) {
      return const MangaProviderException(
        'Le certificat HTTPS de la source est invalide.',
        failure: MangaProviderFailure.invalidCertificate,
      );
    }
    return const MangaProviderException(
      'Le domaine de la source est inaccessible.',
      failure: MangaProviderFailure.unreachable,
    );
  }

  void _requireSourceUrl(Uri uri) {
    final sourceHost = baseUri.host.toLowerCase();
    final requestedHost = uri.host.toLowerCase();
    final trustedHost =
        requestedHost == sourceHost || requestedHost.endsWith('.$sourceHost');
    if (uri.scheme != 'https' || uri.userInfo.isNotEmpty || !trustedHost) {
      throw const MangaProviderException(
        'URL de source non autorisée.',
        failure: MangaProviderFailure.invalidSourceUrl,
      );
    }
  }
}

class _MangaCandidate {
  const _MangaCandidate({
    required this.title,
    required this.url,
    this.altTitles = const <String>[],
    this.coverUrl,
  });

  final String title;
  final Uri url;
  final List<String> altTitles;
  final String? coverUrl;
}

double _candidateScore(_MangaCandidate candidate, String query) {
  var best = _titleScore(candidate.title, query);
  for (final alt in candidate.altTitles) {
    final score = _titleScore(alt, query);
    if (score > best) best = score;
  }
  return best;
}

Iterable<String> _progressiveQueries(String query) sync* {
  final words = query.split(RegExp(r'''[\s:']+'''));
  for (var length = words.length; length > 0; length--) {
    final value = words.take(length).join(' ').trim();
    if (value.isNotEmpty) yield value;
  }
}

double _titleScore(String candidate, String query) {
  final left = _normalize(candidate);
  final right = _normalize(query);
  if (left == right) return 1;
  if (left.isEmpty || right.isEmpty) return 0;

  final leftWords = left.split(' ').where((word) => word.isNotEmpty).toSet();
  final rightWords = right.split(' ').where((word) => word.isNotEmpty).toSet();
  final intersection = leftWords.intersection(rightWords).length;
  final union = leftWords.union(rightWords).length;
  final tokenScore = union == 0 ? 0.0 : intersection / union;
  final distance = _levenshtein(left, right);
  final longest = left.length > right.length ? left.length : right.length;
  final editScore = 1 - distance / longest;
  return tokenScore * 0.7 + editScore * 0.3;
}

String _normalize(String value) {
  const accents = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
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
    'ö': 'o',
    'õ': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
  };
  var result = value.toLowerCase();
  accents.forEach((accent, replacement) {
    result = result.replaceAll(accent, replacement);
  });
  return result
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

int _levenshtein(String left, String right) {
  if (left.isEmpty) return right.length;
  if (right.isEmpty) return left.length;
  var previous = List<int>.generate(right.length + 1, (index) => index);
  for (var i = 0; i < left.length; i++) {
    final current = <int>[i + 1];
    for (var j = 0; j < right.length; j++) {
      final insertion = current[j] + 1;
      final deletion = previous[j + 1] + 1;
      final substitution = previous[j] + (left[i] == right[j] ? 0 : 1);
      current.add(
        [insertion, deletion, substitution].reduce((a, b) => a < b ? a : b),
      );
    }
    previous = current;
  }
  return previous.last;
}

Uri _resolveFromPage(Uri pageUrl, String reference) {
  final parsed = Uri.tryParse(reference);
  if (parsed != null && parsed.hasScheme) return parsed;
  if (reference.startsWith('/')) return pageUrl.resolve(reference);
  final directoryUrl = pageUrl.path.endsWith('/')
      ? pageUrl
      : pageUrl.replace(path: '${pageUrl.path}/');
  return directoryUrl.resolve(reference);
}

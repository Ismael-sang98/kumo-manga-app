import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/config/source_url_guard.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';

class MangaDexConnector implements MangaSourceConnector {
  MangaDexConnector({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
    this.dataSaver = false,
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _clock = clock ?? _defaultUtcClock,
       _configuration = MangaSourceConfiguration.fromInput(
         KumoDatabase.defaultMangadexBaseUrl,
       );

  static const String officialUserAgent =
      'Kumo/2.0 (Android; +https://github.com/Ismael-sang98/kumo-manga-app)';
  static const Duration atHomeCacheTtl = Duration(minutes: 14);

  final http.Client _client;
  final bool _ownsClient;
  final Duration requestTimeout;
  final bool dataSaver;
  final DateTime Function() _clock;
  final MangaSourceConfiguration _configuration;
  final Map<String, ChapterPageBundle> _atHomeCache = {};

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  Map<String, String> get _headers => const {
    'User-Agent': officialUserAgent,
    'Accept': 'application/json',
  };

  @override
  String get sourceId => KumoDatabase.mangadexSourceId;

  @override
  String get displayName => 'MangaDex';

  @override
  Set<MangaLanguage> get supportedLanguages => const {
    MangaLanguage.vf,
    MangaLanguage.va,
  };

  @override
  bool get supportsCustomBaseUrl => false;

  @override
  MangaSourceConfiguration get configuration => _configuration;

  String _langCode(MangaLanguage language) =>
      language == MangaLanguage.vf ? 'fr' : 'en';

  @override
  Future<MangaSourceTestResult> testConnection() async {
    final uri = _configuration.resolve('ping');
    try {
      final response = await _get(uri);
      if (response.body.trim().toLowerCase() == 'pong') {
        return MangaSourceTestResult(
          status: MangaSourceTestStatus.success,
          message: 'Connexion MangaDex réussie.',
          normalizedUri: _configuration.baseUri,
        );
      }
      return MangaSourceTestResult(
        status: MangaSourceTestStatus.unrecognizedStructure,
        message: 'Réponse MangaDex inattendue.',
        normalizedUri: _configuration.baseUri,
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
        normalizedUri: _configuration.baseUri,
      );
    }
  }

  @override
  Future<List<SourceMangaCandidate>> search({
    required String query,
    required MangaLanguage language,
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return const <SourceMangaCandidate>[];

    final lang = _langCode(language);
    final uri = Uri.https(_configuration.baseUri.host, '/manga', {
      'title': cleanQuery,
      'limit': '15',
      'contentRating[]': const ['safe', 'suggestive'],
      'includes[]': const ['cover_art'],
    });
    final response = await _get(uri);
    final Object? decoded = _decodeJson(response.body);
    if (decoded is! Map<Object?, Object?> ||
        decoded['data'] is! List<Object?>) {
      throw const MangaProviderException(
        'Structure de recherche MangaDex non reconnue.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }

    final candidates = <SourceMangaCandidate>[];
    for (final rawItem in decoded['data'] as List<Object?>) {
      if (rawItem is! Map<Object?, Object?>) continue;
      final id = rawItem['id']?.toString().trim() ?? '';
      final attributes = rawItem['attributes'];
      if (id.isEmpty || attributes is! Map<Object?, Object?>) continue;

      final titles = _extractTitles(attributes, preferredLang: lang);
      if (titles.isEmpty) continue;

      final frenchTitles = _extractFrenchTitles(attributes);
      final linkedAnilistId = _extractLinkedAnilistId(attributes);
      final coverUrl = _extractCoverUrl(id, rawItem['relationships']);
      candidates.add(
        SourceMangaCandidate(
          id: id,
          sourceId: sourceId,
          title: titles.first,
          altTitles: titles.skip(1).toList(growable: false),
          frenchAltTitles: frenchTitles,
          linkedAnilistId: linkedAnilistId,
          catalogueUrl: Uri.https('mangadex.org', '/title/$id'),
          readerUrl: _configuration.resolve('manga/$id/feed'),
          language: language,
          coverUrl: coverUrl,
        ),
      );
    }
    return List<SourceMangaCandidate>.unmodifiable(candidates);
  }

  @override
  Future<List<MangaChapter>> findChapters(
    SourceMangaCandidate candidate,
  ) async {
    final mangaUuid = candidate.id.trim();
    if (mangaUuid.isEmpty) return const <MangaChapter>[];

    final lang = _langCode(candidate.language);
    final deduplicated = <String, _RawDexChapter>{};
    var offset = 0;
    const pageLimit = 500;

    while (true) {
      final uri = Uri.https(
        _configuration.baseUri.host,
        '/manga/$mangaUuid/feed',
        {
          'translatedLanguage[]': lang,
          'order[chapter]': 'desc',
          'limit': '$pageLimit',
          'offset': '$offset',
          'contentRating[]': const ['safe', 'suggestive'],
          'includeEmptyPages': '0',
          'includeExternalUrl': '0',
        },
      );
      final response = await _get(uri);
      final Object? decoded = _decodeJson(response.body);
      if (decoded is! Map<Object?, Object?> ||
          decoded['data'] is! List<Object?>) {
        throw const MangaProviderException(
          'Liste de chapitres MangaDex non reconnue.',
          failure: MangaProviderFailure.unrecognizedStructure,
        );
      }

      final items = decoded['data'] as List<Object?>;
      for (final rawItem in items) {
        if (rawItem is! Map<Object?, Object?>) continue;
        final chapterUuid = rawItem['id']?.toString().trim() ?? '';
        final attributes = rawItem['attributes'];
        if (chapterUuid.isEmpty || attributes is! Map<Object?, Object?>) {
          continue;
        }

        // Strictly exclude external-link chapters and empty-page chapters.
        final externalUrl = attributes['externalUrl']?.toString().trim();
        if (externalUrl != null && externalUrl.isNotEmpty) continue;
        final pages = _readInt(attributes['pages']) ?? 0;
        if (pages <= 0) continue;

        final rawChapterNumber = attributes['chapter']?.toString().trim();
        final chapterKey =
            (rawChapterNumber != null && rawChapterNumber.isNotEmpty)
            ? rawChapterNumber
            : chapterUuid;
        final rawTitle = attributes['title']?.toString().trim();
        final displayTitle = (rawTitle != null && rawTitle.isNotEmpty)
            ? 'Chapitre $chapterKey - $rawTitle'
            : 'Chapitre $chapterKey';
        final updatedAt =
            DateTime.tryParse(attributes['updatedAt']?.toString() ?? '') ??
            DateTime.tryParse(attributes['publishAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

        final parsed = _RawDexChapter(
          uuid: chapterUuid,
          chapterKey: chapterKey,
          title: displayTitle,
          pages: pages,
          updatedAt: updatedAt,
        );
        final existing = deduplicated[chapterKey];
        if (existing == null ||
            parsed.pages > existing.pages ||
            (parsed.pages == existing.pages &&
                parsed.updatedAt.isAfter(existing.updatedAt))) {
          deduplicated[chapterKey] = parsed;
        }
      }

      final total = _readInt(decoded['total']) ?? items.length;
      offset += items.length;
      if (items.isEmpty || offset >= total || offset >= 2000) break;
    }

    final list = deduplicated.values.toList(growable: false);
    final chapters = <MangaChapter>[];
    for (var i = 0; i < list.length; i++) {
      final item = list[i];
      chapters.add(
        MangaChapter(
          id: item.chapterKey,
          title: item.title,
          sourceIndex: i,
          pageUrls: const <Uri>[],
          headers: _headers,
          sourceId: sourceId,
          externalChapterId: item.uuid,
        ),
      );
    }
    return List<MangaChapter>.unmodifiable(chapters);
  }

  @override
  Future<ChapterPageBundle> fetchChapterPages(
    MangaChapter chapter, {
    bool forceRefresh = false,
  }) async {
    final chapterUuid = (chapter.externalChapterId ?? chapter.id).trim();
    if (chapterUuid.isEmpty) {
      throw const MangaProviderException(
        'Identifiant de chapitre MangaDex manquant.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }

    final now = _clock().toUtc();
    if (!forceRefresh) {
      final cached = _atHomeCache[chapterUuid];
      if (cached != null && !cached.isExpiredAt(now)) {
        return cached;
      }
    }

    final uri = _configuration.resolve('at-home/server/$chapterUuid');
    final response = await _get(uri);
    final Object? decoded = _decodeJson(response.body);
    if (decoded is! Map<Object?, Object?>) {
      throw const MangaProviderException(
        'Réponse MangaDex@Home invalide.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }

    final rawBaseUrl = decoded['baseUrl']?.toString().trim() ?? '';
    final Uri validatedBaseUrl;
    try {
      validatedBaseUrl = SourceUrlGuard.validateCdnBaseUri(rawBaseUrl);
    } on MangaSourceValidationException catch (error) {
      throw MangaProviderException(
        error.message,
        failure: MangaProviderFailure.invalidSourceUrl,
      );
    }

    final chapterObj = decoded['chapter'];
    if (chapterObj is! Map<Object?, Object?>) {
      throw const MangaProviderException(
        'Métadonnées des pages MangaDex@Home absentes.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }
    final hash = chapterObj['hash']?.toString().trim() ?? '';
    final qualitySegment = dataSaver ? 'data-saver' : 'data';
    final rawFiles = dataSaver ? chapterObj['dataSaver'] : chapterObj['data'];
    if (hash.isEmpty || rawFiles is! List<Object?>) {
      throw const MangaProviderException(
        'Liste des pages MangaDex@Home invalide.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }

    final urls = <Uri>[];
    for (final file in rawFiles) {
      final filename = file?.toString().trim() ?? '';
      if (filename.isEmpty) continue;
      urls.add(
        Uri.parse(
          '${validatedBaseUrl.toString()}/$qualitySegment/$hash/$filename',
        ),
      );
    }

    final bundle = ChapterPageBundle(
      urls: List<Uri>.unmodifiable(urls),
      headers: _headers,
      expiresAt: now.add(atHomeCacheTtl),
    );
    _atHomeCache[chapterUuid] = bundle;
    return bundle;
  }

  Future<http.Response> _get(Uri uri) async {
    if (!SourceUrlGuard.isTrustedForBase(uri, _configuration.baseUri)) {
      throw const MangaProviderException(
        'URL MangaDex non autorisée.',
        failure: MangaProviderFailure.invalidSourceUrl,
      );
    }
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(requestTimeout);
      if (response.statusCode == 429) {
        final retryAfter =
            response.headers['retry-after'] ??
            response.headers['x-ratelimit-retry-after'];
        final suffix = retryAfter != null
            ? ' (réessayez dans ${retryAfter}s)'
            : '';
        throw MangaProviderException(
          'MangaDex limite temporairement les requêtes$suffix.',
          statusCode: 429,
          failure: MangaProviderFailure.unexpectedStatus,
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MangaProviderException(
          'MangaDex a renvoyé le code HTTP ${response.statusCode}.',
          statusCode: response.statusCode,
          failure: MangaProviderFailure.unexpectedStatus,
        );
      }
      return response;
    } on MangaProviderException {
      rethrow;
    } on TimeoutException {
      throw const MangaProviderException(
        'MangaDex met trop de temps à répondre.',
        failure: MangaProviderFailure.timeout,
      );
    } on HandshakeException {
      throw const MangaProviderException(
        'Certificat HTTPS MangaDex invalide.',
        failure: MangaProviderFailure.invalidCertificate,
      );
    } on CertificateException {
      throw const MangaProviderException(
        'Certificat HTTPS MangaDex invalide.',
        failure: MangaProviderFailure.invalidCertificate,
      );
    } on SocketException {
      throw const MangaProviderException(
        'MangaDex est actuellement inaccessible.',
        failure: MangaProviderFailure.unreachable,
      );
    } on http.ClientException {
      throw const MangaProviderException(
        'Impossible de joindre MangaDex.',
        failure: MangaProviderFailure.unreachable,
      );
    }
  }

  Object? _decodeJson(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const MangaProviderException(
        'Réponse JSON MangaDex illisible.',
        failure: MangaProviderFailure.unrecognizedStructure,
      );
    }
  }

  List<String> _extractTitles(
    Map<Object?, Object?> attributes, {
    required String preferredLang,
  }) {
    final seen = <String>{};
    final result = <String>[];
    void addTitle(Object? raw) {
      final text = raw?.toString().trim();
      if (text == null || text.isEmpty) return;
      if (seen.add(text.toLowerCase())) {
        result.add(text);
      }
    }

    final titleMap = attributes['title'];
    if (titleMap is Map<Object?, Object?>) {
      addTitle(titleMap[preferredLang]);
      addTitle(titleMap['en']);
      addTitle(titleMap['fr']);
      addTitle(titleMap['ja-ro']);
      for (final value in titleMap.values) {
        addTitle(value);
      }
    }

    final altTitles = attributes['altTitles'];
    if (altTitles is List<Object?>) {
      for (final alt in altTitles) {
        if (alt is! Map<Object?, Object?>) continue;
        addTitle(alt[preferredLang]);
        addTitle(alt['en']);
        addTitle(alt['fr']);
        addTitle(alt['ja-ro']);
        for (final value in alt.values) {
          addTitle(value);
        }
      }
    }

    return result;
  }

  List<String> _extractFrenchTitles(Map<Object?, Object?> attributes) {
    final seen = <String>{};
    final result = <String>[];
    void addFr(Object? raw) {
      final text = raw?.toString().trim();
      if (text == null || text.isEmpty) return;
      if (seen.add(text.toLowerCase())) {
        result.add(text);
      }
    }

    final titleMap = attributes['title'];
    if (titleMap is Map<Object?, Object?>) {
      addFr(titleMap['fr']);
    }
    final altTitles = attributes['altTitles'];
    if (altTitles is List<Object?>) {
      for (final alt in altTitles) {
        if (alt is! Map<Object?, Object?>) continue;
        addFr(alt['fr']);
      }
    }
    return List<String>.unmodifiable(result);
  }

  int? _extractLinkedAnilistId(Map<Object?, Object?> attributes) {
    final links = attributes['links'];
    if (links is! Map<Object?, Object?>) return null;
    final parsed = _readInt(links['al']?.toString().trim());
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  String? _extractCoverUrl(String mangaUuid, Object? relationships) {
    if (relationships is! List<Object?>) return null;
    for (final rel in relationships) {
      if (rel is! Map<Object?, Object?>) continue;
      if (rel['type']?.toString() != 'cover_art') continue;
      final attrs = rel['attributes'];
      if (attrs is! Map<Object?, Object?>) continue;
      final fileName = attrs['fileName']?.toString().trim();
      if (fileName != null && fileName.isNotEmpty) {
        return 'https://uploads.mangadex.org/covers/$mangaUuid/$fileName.256.jpg';
      }
    }
    return null;
  }

  int? _readInt(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };

  @override
  void close() {
    _atHomeCache.clear();
    if (_ownsClient) _client.close();
  }
}

class _RawDexChapter {
  const _RawDexChapter({
    required this.uuid,
    required this.chapterKey,
    required this.title,
    required this.pages,
    required this.updatedAt,
  });

  final String uuid;
  final String chapterKey;
  final String title;
  final int pages;
  final DateTime updatedAt;
}

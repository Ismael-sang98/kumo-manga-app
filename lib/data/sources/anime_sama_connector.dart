import 'package:http/http.dart' as http;
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';

/// `MangaSourceConnector` implementation backed by `MangaSamaProvider`.
class AnimeSamaConnector implements MangaSourceConnector {
  AnimeSamaConnector({
    MangaSourceConfiguration? configuration,
    http.Client? client,
    Duration requestTimeout = const Duration(seconds: 15),
    MangaSamaProvider? provider,
  }) : _provider =
           provider ??
           MangaSamaProvider(
             configuration:
                 configuration ?? MangaSourceConfiguration.defaults(),
             client: client,
             requestTimeout: requestTimeout,
           );

  final MangaSamaProvider _provider;

  MangaSamaProvider get legacyProvider => _provider;

  @override
  String get sourceId => KumoDatabase.animeSamaSourceId;

  @override
  String get displayName => 'Anime-Sama';

  @override
  Set<MangaLanguage> get supportedLanguages => const {
    MangaLanguage.vf,
    MangaLanguage.va,
  };

  @override
  bool get supportsCustomBaseUrl => true;

  @override
  MangaSourceConfiguration get configuration => _provider.configuration;

  @override
  Future<MangaSourceTestResult> testConnection() => _provider.testConnection();

  @override
  Future<List<SourceMangaCandidate>> search({
    required String query,
    required MangaLanguage language,
  }) async {
    final results = await _provider.search(
      query: query,
      language: language,
      allowProgressiveFallback: false,
    );
    return results
        .map(
          (item) => SourceMangaCandidate(
            id: item.id,
            sourceId: sourceId,
            title: item.title,
            altTitles: item.altTitles,
            coverUrl: item.coverUrl,
            catalogueUrl: item.catalogueUrl,
            readerUrl: item.readerUrl,
            language: item.language,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<MangaChapter>> findChapters(SourceMangaCandidate candidate) {
    final legacyResult = MangaSearchResult(
      id: candidate.id,
      title: candidate.title,
      catalogueUrl: candidate.catalogueUrl,
      readerUrl: candidate.readerUrl,
      language: candidate.language,
    );
    return _provider.findChapters(legacyResult);
  }

  @override
  Future<ChapterPageBundle> fetchChapterPages(
    MangaChapter chapter, {
    bool forceRefresh = false,
  }) async {
    return ChapterPageBundle(
      urls: chapter.pageUrls,
      headers: chapter.headers,
      expiresAt: null,
    );
  }

  @override
  void close() => _provider.close();
}

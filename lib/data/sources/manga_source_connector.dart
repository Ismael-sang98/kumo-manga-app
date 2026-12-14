import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';

/// Standard contract implemented by every on-device scan source connector
/// (`AnimeSamaConnector`, `MangaDexConnector`).
abstract interface class MangaSourceConnector {
  String get sourceId;
  String get displayName;
  Set<MangaLanguage> get supportedLanguages;
  bool get supportsCustomBaseUrl;
  MangaSourceConfiguration get configuration;

  Future<MangaSourceTestResult> testConnection();

  Future<List<SourceMangaCandidate>> search({
    required String query,
    required MangaLanguage language,
  });

  Future<List<MangaChapter>> findChapters(SourceMangaCandidate candidate);

  Future<ChapterPageBundle> fetchChapterPages(
    MangaChapter chapter, {
    bool forceRefresh = false,
  });

  void close();
}

import 'package:manga_app/models/download_manifest.dart';

class DownloadStorage {
  const DownloadStorage();

  bool get isSupported => false;

  Future<void> prepareChapter(String mangaId, String chapterId) {
    throw UnsupportedError(
      'Les téléchargements ne sont pas disponibles sur le Web.',
    );
  }

  Future<void> writePage(
    String mangaId,
    String chapterId,
    int pageIndex,
    List<int> bytes,
  ) {
    throw UnsupportedError(
      'Les téléchargements ne sont pas disponibles sur le Web.',
    );
  }

  Future<String?> findPage(
    String mangaId,
    String chapterId,
    int pageIndex, {
    int? legacyIndex,
  }) async => null;

  Future<void> writeManifest(DownloadManifest manifest) async {}

  Future<DownloadManifest?> readManifest(
    String mangaId,
    String chapterId,
  ) async => null;

  Future<void> deleteChapter(
    String mangaId,
    String chapterId, {
    int? legacyIndex,
  }) async {}

  Future<void> deleteAllForManga(String mangaId) async {}

  Future<void> deleteAllDownloads() async {}

  Future<int> getChapterSize(String mangaId, String chapterId) async => 0;

  Future<int> getMangaSize(String mangaId) async => 0;

  Future<int> getTotalSize() async => 0;

  Future<void> cleanOrphans() async {}
}

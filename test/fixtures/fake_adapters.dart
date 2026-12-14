import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/services/download_storage.dart';

/// In-memory [DownloadStorage] for deterministic widget & unit tests without
/// touching the host filesystem or triggering `path_provider` FFI I/O inside
/// `FakeAsync`.
class MemoryDownloadStorage extends DownloadStorage {
  MemoryDownloadStorage({this.supported = true});

  final bool supported;
  final Map<String, List<int>> _pages = {};
  final Map<String, DownloadManifest> _manifests = {};

  @override
  bool get isSupported => supported;

  String _pageKey(String mangaId, String chapterId, int pageIndex) =>
      '$mangaId::$chapterId::$pageIndex';

  String _manifestKey(String mangaId, String chapterId) =>
      '$mangaId::$chapterId';

  @override
  Future<void> prepareChapter(String mangaId, String chapterId) async {}

  @override
  Future<void> writePage(
    String mangaId,
    String chapterId,
    int pageIndex,
    List<int> bytes,
  ) async {
    _pages[_pageKey(mangaId, chapterId, pageIndex)] = List<int>.of(bytes);
  }

  @override
  Future<String?> findPage(
    String mangaId,
    String chapterId,
    int pageIndex, {
    int? legacyIndex,
  }) async {
    final key = _pageKey(mangaId, chapterId, pageIndex);
    return _pages.containsKey(key) ? '/memory/$key.img' : null;
  }

  @override
  Future<void> writeManifest(DownloadManifest manifest) async {
    _manifests[_manifestKey(manifest.mangaId, manifest.chapterId)] = manifest;
  }

  @override
  Future<DownloadManifest?> readManifest(
    String mangaId,
    String chapterId,
  ) async {
    return _manifests[_manifestKey(mangaId, chapterId)];
  }

  @override
  Future<void> deleteChapter(
    String mangaId,
    String chapterId, {
    int? legacyIndex,
  }) async {
    _pages.removeWhere((key, _) => key.startsWith('$mangaId::$chapterId::'));
    _manifests.remove(_manifestKey(mangaId, chapterId));
  }

  @override
  Future<void> deleteAllForManga(String mangaId) async {
    _pages.removeWhere((key, _) => key.startsWith('$mangaId::'));
    _manifests.removeWhere((key, _) => key.startsWith('$mangaId::'));
  }

  @override
  Future<void> deleteAllDownloads() async {
    _pages.clear();
    _manifests.clear();
  }

  @override
  Future<int> getChapterSize(String mangaId, String chapterId) async {
    var total = 0;
    for (final entry in _pages.entries) {
      if (entry.key.startsWith('$mangaId::$chapterId::')) {
        total += entry.value.length;
      }
    }
    return total;
  }

  @override
  Future<int> getMangaSize(String mangaId) async {
    var total = 0;
    for (final entry in _pages.entries) {
      if (entry.key.startsWith('$mangaId::')) {
        total += entry.value.length;
      }
    }
    return total;
  }

  @override
  Future<int> getTotalSize() async {
    var total = 0;
    for (final bytes in _pages.values) {
      total += bytes.length;
    }
    return total;
  }

  @override
  Future<void> cleanOrphans() async {}
}

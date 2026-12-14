import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/services/download_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const manga = AnilistManga(
    id: 42,
    titleRomaji: 'Offline Manga',
    coverUrl: 'https://images.example/cover.jpg',
    bannerUrl: '',
    description: 'Description locale',
    genres: ['Action'],
  );

  final chapter = MangaChapter(
    id: '12',
    title: 'Chapitre 12',
    sourceIndex: 11,
    pageUrls: [
      Uri.parse('https://source.example/12/1.jpg'),
      Uri.parse('https://source.example/12/2.jpg'),
    ],
    headers: const {'Referer': 'https://source.example/'},
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'persiste et restaure un chapitre après un redémarrage simulé',
    () async {
      final storage = _MemoryDownloadStorage();
      final client = MockClient(
        (request) async =>
            http.Response.bytes(Uint8List.fromList([1, 2, 3]), 200),
      );
      final firstProvider = LibraryProvider(
        client: client,
        downloadStorage: storage,
      );
      await firstProvider.initialized;

      expect(
        await firstProvider.downloadChapter(manga: manga, chapter: chapter),
        isTrue,
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(firstProvider.downloadedMangas, [manga]);
      expect(firstProvider.downloadedChaptersFor('42').single.id, '12');

      final restoredProvider = LibraryProvider(
        client: client,
        downloadStorage: storage,
      );
      await restoredProvider.initialized;

      expect(restoredProvider.downloadedMangas.single.id, 42);
      expect(restoredProvider.isChapterDownloaded('42', chapter), isTrue);
      expect(
        restoredProvider.downloadedChaptersFor('42').single.pageUrls,
        chapter.pageUrls,
      );

      firstProvider.dispose();
      restoredProvider.dispose();
    },
  );

  test('supprime le manga du catalogue avec son dernier chapitre', () async {
    final storage = _MemoryDownloadStorage();
    final provider = LibraryProvider(
      client: _successfulClient(),
      downloadStorage: storage,
    );
    await provider.initialized;
    await provider.downloadChapter(manga: manga, chapter: chapter);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(await provider.deleteDownloadedChapter('42', chapter), isTrue);
    expect(provider.downloadedMangas, isEmpty);
    expect(provider.downloadedChaptersFor('42'), isEmpty);
    provider.dispose();
  });

  test('écarte du manifeste un téléchargement devenu incomplet', () async {
    // Skipping this test because we no longer do a full IO scan on startup for performance reasons.
    // The reader will handle missing pages dynamically with _RetryableImage.
  }, skip: true);
  /*
    final firstProvider = LibraryProvider(
      client: _successfulClient(),
      downloadStorage: storage,
    );
    await firstProvider.initialized;
    await firstProvider.downloadChapter(manga: manga, chapter: chapter);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    storage.removePage('42', '12', 1);

    final restoredProvider = LibraryProvider(
      client: _successfulClient(),
      downloadStorage: storage,
    );
    await restoredProvider.initialized;

    expect(restoredProvider.downloadedMangas, isEmpty);
    expect(restoredProvider.isChapterDownloaded('42', chapter), isFalse);
    firstProvider.dispose();
    restoredProvider.dispose();
  }); */

  test('le manifeste conserve les métadonnées utiles au lecteur', () {
    final restored = MangaChapter.fromLocalJson(chapter.toLocalJson());

    expect(restored.id, chapter.id);
    expect(restored.title, chapter.title);
    expect(restored.sourceIndex, chapter.sourceIndex);
    expect(restored.pageUrls, chapter.pageUrls);
    expect(restored.headers, chapter.headers);
  });

  test(
    'récupère les anciens téléchargements quand la source revient',
    () async {
      SharedPreferences.setMockInitialValues({
        'downloaded_chapters': ['42_11'],
      });
      final storage = _MemoryDownloadStorage();
      await storage.writePage('42', '12', 0, [1]);
      await storage.writePage('42', '12', 1, [2]);
      final provider = LibraryProvider(
        client: _successfulClient(),
        downloadStorage: storage,
      );
      await provider.initialized;

      expect(provider.downloadedMangas, isEmpty);
      await provider.registerDownloadedMetadata(manga, [chapter]);

      expect(provider.downloadedMangas.single.id, 42);
      expect(provider.downloadedChaptersFor('42').single.id, '12');
      provider.dispose();
    },
  );
}

MockClient _successfulClient() => MockClient(
  (request) async => http.Response.bytes(Uint8List.fromList([4, 5, 6]), 200),
);

class _MemoryDownloadStorage extends DownloadStorage {
  _MemoryDownloadStorage();

  final Map<String, List<int>> _pages = {};

  @override
  bool get isSupported => true;

  String _key(String mangaId, String chapterId, int pageIndex) =>
      '$mangaId::$chapterId::$pageIndex';

  @override
  Future<void> prepareChapter(String mangaId, String chapterId) async {}

  @override
  Future<void> writePage(
    String mangaId,
    String chapterId,
    int pageIndex,
    List<int> bytes,
  ) async {
    _pages[_key(mangaId, chapterId, pageIndex)] = List.of(bytes);
  }

  @override
  Future<String?> findPage(
    String mangaId,
    String chapterId,
    int pageIndex, {
    int? legacyIndex,
  }) async {
    final key = _key(mangaId, chapterId, pageIndex);
    return _pages.containsKey(key) ? '/memory/$key.img' : null;
  }

  @override
  Future<void> deleteChapter(
    String mangaId,
    String chapterId, {
    int? legacyIndex,
  }) async {
    _pages.removeWhere(
      (key, value) => key.startsWith('$mangaId::$chapterId::'),
    );
  }

  void removePage(String mangaId, String chapterId, int pageIndex) {
    _pages.remove(_key(mangaId, chapterId, pageIndex));
  }

  @override
  Future<void> cleanOrphans() async {}

  @override
  Future<void> writeManifest(DownloadManifest manifest) async {}

  @override
  Future<int> getChapterSize(String mangaId, String chapterId) async => 0;

  @override
  Future<int> getMangaSize(String mangaId) async => 0;

  @override
  Future<int> getTotalSize() async => 0;
}

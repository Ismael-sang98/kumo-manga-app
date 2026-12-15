import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/domain/services/download_orchestrator_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/download_manifest.dart';
import 'package:manga_app/models/download_task.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_database.dart';

const _manga = AnilistManga(
  id: 50,
  titleRomaji: 'Vinland Saga',
  coverUrl: '',
  bannerUrl: '',
  description: '',
  genres: <String>[],
  format: 'MANGA',
  status: 'RELEASING',
);

MangaChapter _chapter(String id) => MangaChapter(
  id: id,
  title: 'Chapitre $id',
  sourceIndex: 0,
  headers: const <String, String>{},
  pageUrls: <Uri>[
    Uri.parse('https://cdn.example.org/$id/0.jpg'),
    Uri.parse('https://cdn.example.org/$id/1.jpg'),
    Uri.parse('https://cdn.example.org/$id/2.jpg'),
  ],
);

void main() {
  group('DownloadOrchestratorService', () {
    test(
      'persiste la file après recréation du service et reprend de manière incrémentale sans retélécharger les pages existantes',
      () async {
        final db = createInMemoryDatabase();
        final repo = DownloadRepository(db);
        final storage = MemoryDownloadStorage();
        final connectivity = FakeConnectivityAdapter(
          initial: NetworkStatus.onlineWifi,
        );
        addTearDown(connectivity.dispose);

        // Pre-write page 0 to simulate partial download before app restart.
        await storage.writePage('50', '1', 0, <int>[1, 2, 3, 4]);

        final firstOrchestrator = DownloadOrchestratorService(
          repository: repo,
          storage: storage,
          connectivityAdapter: connectivity,
        );
        await firstOrchestrator.enqueue(
          manga: _manga,
          chapter: _chapter('1'),
          autoStart: false,
        );
        firstOrchestrator.dispose();

        // Simulate app restart with a fresh orchestrator instance on the same DB.
        final requestedUrls = <String>[];
        final client = MockClient((request) async {
          requestedUrls.add(request.url.toString());
          return http.Response.bytes(<int>[9, 8, 7, 6], 200);
        });

        final restartedOrchestrator = DownloadOrchestratorService(
          repository: repo,
          storage: storage,
          connectivityAdapter: connectivity,
          client: client,
        );
        addTearDown(restartedOrchestrator.dispose);

        await restartedOrchestrator.reconcileOnStartup();
        await restartedOrchestrator.processQueue();

        // Page 0 was skipped; only pages 1 and 2 were downloaded over HTTP.
        expect(requestedUrls, <String>[
          'https://cdn.example.org/1/1.jpg',
          'https://cdn.example.org/1/2.jpg',
        ]);
        expect(await repo.getAllTasks(), isEmpty);
        final completed = await repo.getDownloadedChaptersForManga(50);
        expect(completed.length, 1);
        expect(completed.single.manifestStatus, ManifestStatus.completed);
        expect(completed.single.presentPages, 3);
      },
    );

    test(
      'Wi-Fi Only met en pause sur cellulaire (waitingForWifi) et reprend automatiquement sur Wi-Fi',
      () async {
        final db = createInMemoryDatabase();
        final repo = DownloadRepository(db);
        final storage = MemoryDownloadStorage();
        final connectivity = FakeConnectivityAdapter(
          initial: NetworkStatus.onlineCellular,
        );
        addTearDown(connectivity.dispose);

        final client = MockClient(
          (request) async => http.Response.bytes(<int>[1, 2, 3], 200),
        );
        final orchestrator = DownloadOrchestratorService(
          repository: repo,
          storage: storage,
          connectivityAdapter: connectivity,
          client: client,
        );
        addTearDown(orchestrator.dispose);
        orchestrator.updateSettings(wifiOnly: true);

        await orchestrator.enqueue(manga: _manga, chapter: _chapter('2'));

        final pausedTasks = await repo.getAllTasks();
        expect(pausedTasks.length, 1);
        expect(pausedTasks.single.status, DownloadTaskStatus.paused);
        expect(
          pausedTasks.single.errorCode,
          DownloadOrchestratorService.waitingForWifiCode,
        );

        // Switch to Wi-Fi -> auto-resumes and finishes chapter 2.
        connectivity.emit(NetworkStatus.onlineWifi);
        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(await repo.getAllTasks(), isEmpty);
        final completed = await repo.getDownloadedChaptersForManga(50);
        expect(completed.single.chapter.id, '2');
      },
    );
  });
}

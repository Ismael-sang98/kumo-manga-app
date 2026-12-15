import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/domain/services/anilist_sync_queue_service.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AnilistSyncQueueService — Coalescing, Backoff & 401', () {
    test(
      'coalescing ch.40 puis ch.45 -> une seule mutation progress=45',
      () async {
        final db = createInMemoryDatabase();
        final queue = AnilistSyncQueueService(db);

        await queue.enqueueUpdateProgress(mediaId: 101, progress: 40);
        await queue.enqueueUpdateProgress(mediaId: 101, progress: 45);
        await queue.enqueueUpdateProgress(mediaId: 101, progress: 42);

        final mutations = await queue.getAllMutations();
        expect(mutations.length, 1);
        expect(mutations.single.type, SyncMutationType.updateProgress);
        expect(mutations.single.progress, 45);
      },
    );

    test(
      'backoff exponentiel (5s..600s), 429 Retry-After et failedPermanent au 10e essai',
      () async {
        var now = DateTime.utc(2026, 5, 1, 12, 0, 0);
        final db = createInMemoryDatabase(clock: () => now);
        final queue = AnilistSyncQueueService(db);

        await queue.enqueueUpdateProgress(mediaId: 202, progress: 12);

        expect(AnilistSyncQueueService.computeBackoffSeconds(1), 5);
        expect(AnilistSyncQueueService.computeBackoffSeconds(2), 10);
        expect(AnilistSyncQueueService.computeBackoffSeconds(3), 20);
        expect(
          AnilistSyncQueueService.computeBackoffSeconds(
            1,
            retryAfterSeconds: 45,
          ),
          45,
        );
        expect(AnilistSyncQueueService.computeBackoffSeconds(10), 600);

        for (var attempt = 1; attempt <= 10; attempt++) {
          final result = await queue.drainQueue(
            (_) async => const SyncMutationOutcome.retryableFailure(
              errorMessage: 'HTTP 429',
              retryAfterSeconds: 15,
            ),
            ignoreBackoff: true,
          );
          if (attempt < 10) {
            expect(result.deferred, 1);
            expect(result.failedPermanent, 0);
          } else {
            expect(result.failedPermanent, 1);
          }
          now = now.add(const Duration(minutes: 15));
        }

        final summary = await queue.getSummary();
        expect(summary.pendingCount, 0);
        expect(summary.failedPermanentCount, 1);

        await queue.resetFailedPermanentToPending();
        final afterReset = await queue.getSummary();
        expect(afterReset.pendingCount, 1);
        expect(afterReset.failedPermanentCount, 0);
      },
    );
  });

  group('AnilistProvider — Sync Hors-Ligne, Formule 2 & Isolation Compte', () {
    test(
      'lecture hors-ligne ch.42 -> file Drift -> reconnexion -> max(42, 38) = 42 et file vidée',
      () async {
        final db = createInMemoryDatabase();
        final repo = LibraryRepository(db);
        final queue = AnilistSyncQueueService(db, libraryRepository: repo);
        final connectivity = FakeConnectivityAdapter(
          initial: NetworkStatus.onlineWifi,
        );
        addTearDown(connectivity.dispose);

        var isOffline = false;
        int? savedProgressSent;

        final client = MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final query = body['query'] as String;
          final vars = (body['variables'] as Map<String, dynamic>?) ?? const {};

          if (query.contains('ViewerQuery')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'Viewer': {'id': 1, 'name': 'UserOne', 'avatar': null},
                },
              }),
              200,
            );
          }
          if (query.contains('MangaListSync')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'Page': {
                    'pageInfo': {'hasNextPage': false},
                    'mediaList': <Object?>[],
                  },
                },
              }),
              200,
            );
          }

          if (isOffline) {
            throw http.ClientException('Offline');
          }

          if (query.contains('CurrentProgress')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'MediaList': {
                    'id': 500,
                    'mediaId': 77,
                    'status': 'CURRENT',
                    'progress': 38,
                    'repeat': 0,
                    'updatedAt': 1700000000,
                  },
                },
              }),
              200,
            );
          }
          if (query.contains('SaveProgress')) {
            savedProgressSent = vars['progress'] as int;
            return http.Response(
              jsonEncode({
                'data': {
                  'SaveMediaListEntry': {
                    'id': 500,
                    'mediaId': 77,
                    'status': 'CURRENT',
                    'progress': savedProgressSent,
                    'repeat': 0,
                    'updatedAt': 1700000100,
                  },
                },
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        });

        final tokenStorage = MemoryTokenStorage('tok-user-1');
        final provider = AnilistProvider(
          client: client,
          tokenStorage: tokenStorage,
          libraryRepository: repo,
          syncQueueService: queue,
          connectivityAdapter: connectivity,
        );
        addTearDown(provider.dispose);
        await provider.initialized;

        // Go offline and read chapter 42 -> queued in Drift with ERR_ANILIST_SYNC_DEFERRED.
        isOffline = true;
        connectivity.emit(NetworkStatus.offline);
        final immediateOk = await provider.updateProgress(77, 42);
        expect(immediateOk, isFalse);
        expect(provider.pendingSyncCount, 1);
        expect(
          provider.lastDeferredSyncMessage,
          contains('ERR_ANILIST_SYNC_DEFERRED'),
        );

        // Reconnect -> automatic drain sends max(42, 38) = 42 and empties queue.
        isOffline = false;
        connectivity.emit(NetworkStatus.onlineWifi);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(savedProgressSent, 42);
        expect(provider.pendingSyncCount, 0);
        expect((await queue.getAllMutations()), isEmpty);
      },
    );

    test(
      'isolation inter-comptes (userId 1 -> userId 2) purge le cache et la queue + révocation 401',
      () async {
        final db = createInMemoryDatabase();
        final repo = LibraryRepository(db);
        final queue = AnilistSyncQueueService(db, libraryRepository: repo);

        var activeUserId = 1;
        var forceUnauthorized = false;

        final client = MockClient((request) async {
          if (forceUnauthorized) {
            return http.Response(
              jsonEncode({
                'errors': [
                  {'message': 'Invalid token'},
                ],
              }),
              401,
            );
          }
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final query = body['query'] as String;
          if (query.contains('ViewerQuery')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'Viewer': {
                    'id': activeUserId,
                    'name': 'User$activeUserId',
                    'avatar': null,
                  },
                },
              }),
              200,
            );
          }
          if (query.contains('MangaListSync')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'Page': {
                    'pageInfo': {'hasNextPage': false},
                    'mediaList': activeUserId == 1
                        ? [
                            {
                              'id': 900,
                              'mediaId': 55,
                              'status': 'CURRENT',
                              'progress': 10,
                              'repeat': 0,
                              'updatedAt': 1700000000,
                              'media': {
                                'id': 55,
                                'title': {'romaji': 'User1 Manga'},
                                'coverImage': {'large': ''},
                                'genres': <String>[],
                              },
                            },
                          ]
                        : <Object?>[],
                  },
                },
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        });

        final tokenStorage = MemoryTokenStorage('tok-1');
        final provider = AnilistProvider(
          client: client,
          tokenStorage: tokenStorage,
          libraryRepository: repo,
          syncQueueService: queue,
        );
        addTearDown(provider.dispose);
        await provider.initialized;

        expect(provider.currentUser?.id, 1);
        expect(await repo.getAnilistMediaListCache(1), hasLength(1));

        // Enqueue a pending mutation under user 1, then switch to user 2.
        await queue.enqueueUpdateProgress(mediaId: 55, progress: 14);
        expect((await queue.getSummary()).pendingCount, 1);

        activeUserId = 2;
        await provider.setToken('tok-2');

        expect(provider.currentUser?.id, 2);
        expect(await repo.getAnilistMediaListCache(1), isEmpty);
        expect((await queue.getSummary()).totalCount, 0);

        // Now enqueue a mutation under user 2 and trigger 401 revocation during drain.
        await queue.enqueueUpdateProgress(mediaId: 66, progress: 3);
        forceUnauthorized = true;
        final drainResult = await provider.drainPendingMutations(
          ignoreBackoff: true,
        );

        expect(drainResult?.sessionRevoked, isTrue);
        expect(provider.isAuthenticated, isFalse);
        expect(provider.currentUser, isNull);
        expect(await tokenStorage.read(), isNull);
        expect((await queue.getSummary()).totalCount, 0);
      },
    );
  });
}

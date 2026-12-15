import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/data/sources/mangadex_connector.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';

void main() {
  group('MangaDexConnector', () {
    test('envoie le User-Agent officiel et valide /ping', () async {
      String? capturedUserAgent;
      final client = MockClient((request) async {
        capturedUserAgent = request.headers['User-Agent'];
        if (request.url.path == '/ping') {
          return http.Response('pong', 200);
        }
        return http.Response('not found', 404);
      });

      final connector = MangaDexConnector(client: client);
      final result = await connector.testConnection();

      expect(result.isSuccess, isTrue);
      expect(capturedUserAgent, contains('Kumo/'));
    });

    test('search parse title, altTitles et cover_art', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/manga');
        expect(request.url.queryParameters['title'], 'Chainsaw Man');
        return http.Response(
          jsonEncode(<String, Object?>{
            'data': <Object?>[
              <String, Object?>{
                'id': 'a77742b1-befd-49a4-bff5-1ad4e6b0ef7b',
                'attributes': <String, Object?>{
                  'title': <String, Object?>{'en': 'Chainsaw Man'},
                  'altTitles': <Object?>[
                    <String, Object?>{'fr': 'Chainsaw Man VF'},
                    <String, Object?>{'ja-ro': 'Chensoman'},
                  ],
                  'links': <String, Object?>{'al': '105778', 'mal': '116778'},
                },
                'relationships': <Object?>[
                  <String, Object?>{
                    'type': 'cover_art',
                    'attributes': <String, Object?>{'fileName': 'cover.jpg'},
                  },
                ],
              },
            ],
          }),
          200,
        );
      });

      final connector = MangaDexConnector(client: client);
      final results = await connector.search(
        query: 'Chainsaw Man',
        language: MangaLanguage.vf,
      );

      expect(results.length, 1);
      final first = results.first;
      expect(first.id, 'a77742b1-befd-49a4-bff5-1ad4e6b0ef7b');
      expect(first.sourceId, 'mangadex');
      expect(first.title, 'Chainsaw Man');
      expect(
        first.altTitles,
        containsAll(<String>['Chainsaw Man VF', 'Chensoman']),
      );
      expect(first.frenchAltTitles, <String>['Chainsaw Man VF']);
      expect(first.linkedAnilistId, 105778);
      expect(first.isVerifiedForAnilist(105778), isTrue);
      expect(first.isVerifiedForAnilist(999), isFalse);
      expect(
        first.coverUrl,
        'https://uploads.mangadex.org/covers/a77742b1-befd-49a4-bff5-1ad4e6b0ef7b/cover.jpg.256.jpg',
      );
    });

    test(
      'findChapters filtre externalUrl != null et pages == 0 et déduplique par numéro',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/manga/manga-uuid-1/feed');
          expect(request.url.queryParameters['translatedLanguage[]'], 'fr');
          return http.Response(
            jsonEncode(<String, Object?>{
              'total': 4,
              'data': <Object?>[
                <String, Object?>{
                  'id': 'ch-ext',
                  'attributes': <String, Object?>{
                    'chapter': '1',
                    'title': 'External only',
                    'pages': 20,
                    'externalUrl': 'https://mangaplus.shueisha.co.jp/viewer/1',
                  },
                },
                <String, Object?>{
                  'id': 'ch-empty',
                  'attributes': <String, Object?>{
                    'chapter': '2',
                    'title': 'Zero pages',
                    'pages': 0,
                    'externalUrl': null,
                  },
                },
                <String, Object?>{
                  'id': 'ch-3-low',
                  'attributes': <String, Object?>{
                    'chapter': '3',
                    'title': 'Short scan',
                    'pages': 10,
                    'externalUrl': null,
                  },
                },
                <String, Object?>{
                  'id': 'ch-3-full',
                  'attributes': <String, Object?>{
                    'chapter': '3',
                    'title': 'Full scan',
                    'pages': 24,
                    'externalUrl': null,
                  },
                },
              ],
            }),
            200,
          );
        });

        final connector = MangaDexConnector(client: client);
        final candidate = SourceMangaCandidate(
          id: 'manga-uuid-1',
          sourceId: 'mangadex',
          title: 'Test Manga',
          catalogueUrl: Uri.parse('https://mangadex.org/title/manga-uuid-1'),
          readerUrl: Uri.parse('https://mangadex.org/title/manga-uuid-1'),
          language: MangaLanguage.vf,
        );

        final chapters = await connector.findChapters(candidate);

        expect(chapters.length, 1);
        expect(chapters.single.id, '3');
        expect(chapters.single.externalChapterId, 'ch-3-full');
        expect(chapters.single.sourceId, 'mangadex');
      },
    );

    test(
      'fetchChapterPages met en cache 14 min, rafraîchit sur forceRefresh et rejette SSRF',
      () async {
        var atHomeCalls = 0;
        var returnSsrfHost = false;
        var now = DateTime(2026, 5, 1, 12, 0, 0);

        final client = MockClient((request) async {
          if (request.url.path == '/at-home/server/ch-uuid-1') {
            atHomeCalls++;
            return http.Response(
              jsonEncode(<String, Object?>{
                'baseUrl': returnSsrfHost
                    ? 'http://127.0.0.1:8080'
                    : 'https://cmdxd98sb0x3yprd.mangadex.network',
                'chapter': <String, Object?>{
                  'hash': 'abc123',
                  'data': <String>['p1.png', 'p2.png'],
                  'dataSaver': <String>['s1.jpg', 's2.jpg'],
                },
              }),
              200,
            );
          }
          return http.Response('not found', 404);
        });

        final connector = MangaDexConnector(client: client, clock: () => now);
        const chapter = MangaChapter(
          id: '1',
          title: 'Chapitre 1',
          sourceId: 'mangadex',
          sourceIndex: 0,
          headers: <String, String>{},
          externalChapterId: 'ch-uuid-1',
          pageUrls: <Uri>[],
        );

        final first = await connector.fetchChapterPages(chapter);
        expect(atHomeCalls, 1);
        expect(first.urls.length, 2);
        expect(
          first.urls.first.toString(),
          'https://cmdxd98sb0x3yprd.mangadex.network/data/abc123/p1.png',
        );

        // Within 14-minute TTL -> served from cache.
        now = now.add(const Duration(minutes: 10));
        final cached = await connector.fetchChapterPages(chapter);
        expect(atHomeCalls, 1);
        expect(cached.urls, first.urls);

        // Explicit forceRefresh bypasses cache.
        await connector.fetchChapterPages(chapter, forceRefresh: true);
        expect(atHomeCalls, 2);

        // SSRF / non-HTTPS baseUrl rejected by SourceUrlGuard.
        returnSsrfHost = true;
        await expectLater(
          () => connector.fetchChapterPages(chapter, forceRefresh: true),
          throwsA(isA<MangaProviderException>()),
        );
      },
    );

    test('gère HTTP 429 avec Retry-After', () async {
      final client = MockClient((request) async {
        return http.Response(
          'Too Many Requests',
          429,
          headers: const <String, String>{'retry-after': '12'},
        );
      });

      final connector = MangaDexConnector(client: client);

      await expectLater(
        () => connector.search(query: 'Naruto', language: MangaLanguage.vf),
        throwsA(
          isA<MangaProviderException>().having(
            (e) => e.message,
            'message',
            contains('12s'),
          ),
        ),
      );
    });
  });
}

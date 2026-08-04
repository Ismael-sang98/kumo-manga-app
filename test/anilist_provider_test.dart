import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le cache conserve aussi hasNextPage', () async {
    SharedPreferences.setMockInitialValues({});
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return http.Response('''
        {
          "data": {
            "Page": {
              "pageInfo": {"hasNextPage": false},
              "media": [{
                "id": 1,
                "title": {"romaji": "Kumo"},
                "coverImage": {"large": ""},
                "genres": []
              }]
            }
          }
        }
      ''', 200);
    });
    final provider = AnilistProvider(
      client: client,
      tokenStorage: MemoryTokenStorage(),
    );

    final first = await provider.getTrendingManga();
    final second = await provider.getTrendingManga();

    expect(first.hasNextPage, isFalse);
    expect(second.hasNextPage, isFalse);
    expect(second.items.single.titleRomaji, 'Kumo');
    expect(requestCount, 1);
    provider.dispose();
  });

  test('suit puis retire un manga avec le client AniList existant', () async {
    SharedPreferences.setMockInitialValues({});
    var saveRequests = 0;
    var deleteRequests = 0;
    Map<String, dynamic>? savedVariables;
    Map<String, dynamic>? deletedVariables;

    final client = MockClient((request) async {
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      final query = payload['query'] as String;
      final variables = Map<String, dynamic>.from(
        payload['variables'] as Map<String, dynamic>,
      );

      if (query.contains('ViewerQuery')) {
        return _jsonResponse({
          'data': {
            'Viewer': {'id': 42, 'name': 'Kumo'},
          },
        });
      }
      if (query.contains('MangaListSync')) {
        return _jsonResponse({
          'data': {
            'Page': {
              'pageInfo': {'hasNextPage': false},
              'mediaList': <Object>[],
            },
          },
        });
      }
      if (query.contains('SaveMangaFollow')) {
        saveRequests++;
        savedVariables = variables;
        return _jsonResponse({
          'data': {
            'SaveMediaListEntry': {
              'id': 900,
              'mediaId': variables['mediaId'],
              'status': variables['status'],
              'progress': 0,
              'repeat': 0,
              'updatedAt': 10,
            },
          },
        });
      }
      if (query.contains('RemoveMangaFollow')) {
        deleteRequests++;
        deletedVariables = variables;
        return _jsonResponse({
          'data': {
            'DeleteMediaListEntry': {'deleted': true},
          },
        });
      }
      return _jsonResponse({'data': <String, dynamic>{}});
    });
    final provider = AnilistProvider(
      client: client,
      tokenStorage: MemoryTokenStorage('token-utilisateur'),
    );
    await provider.initialized;
    const manga = AnilistManga(
      id: 123,
      titleRomaji: 'Kumo',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: [],
    );

    expect(provider.followStateFor(manga.id), AnilistFollowState.notFollowed);
    expect(await provider.followManga(manga), isTrue);
    expect(provider.isMangaFollowed(manga.id), isTrue);
    expect(
      provider.mediaListEntryFor(manga.id)?.status,
      AnilistMediaListStatus.current,
    );
    expect(savedVariables?['status'], 'CURRENT');
    expect(saveRequests, 1);

    expect(await provider.unfollowManga(manga.id), isTrue);
    expect(provider.isMangaFollowed(manga.id), isFalse);
    expect(deletedVariables?['entryId'], 900);
    expect(deleteRequests, 1);
    provider.dispose();
  });

  test('restaure le cache du bon compte si AniList est indisponible', () async {
    SharedPreferences.setMockInitialValues({
      'anilist_media_list_v1': jsonEncode({
        'userId': 42,
        'userName': 'Kumo',
        'entries': [
          {
            'id': 900,
            'mediaId': 123,
            'status': 'CURRENT',
            'progress': 8,
            'repeat': 0,
            'updatedAt': 10,
            'media': {
              'id': 123,
              'titleRomaji': 'Manga hors ligne',
              'coverUrl': '',
              'bannerUrl': '',
              'description': '',
              'genres': <String>[],
            },
          },
        ],
      }),
    });
    final client = MockClient(
      (request) async => _jsonResponse({
        'errors': [
          {'message': 'AniList indisponible'},
        ],
      }, status: 503),
    );
    final provider = AnilistProvider(
      client: client,
      tokenStorage: MemoryTokenStorage('token-utilisateur'),
    );

    await provider.initialized;

    expect(provider.currentUser?.id, 42);
    expect(provider.isMangaFollowed(123), isTrue);
    expect(provider.followedMangas.single.titleRomaji, 'Manga hors ligne');
    provider.dispose();
  });

  test('empêche deux mutations simultanées pour le même manga', () async {
    SharedPreferences.setMockInitialValues({});
    final saveResponse = Completer<http.Response>();
    var saveRequests = 0;
    final client = MockClient((request) async {
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      final query = payload['query'] as String;
      if (query.contains('ViewerQuery')) {
        return _jsonResponse({
          'data': {
            'Viewer': {'id': 42, 'name': 'Kumo'},
          },
        });
      }
      if (query.contains('MangaListSync')) {
        return _jsonResponse({
          'data': {
            'Page': {
              'pageInfo': {'hasNextPage': false},
              'mediaList': <Object>[],
            },
          },
        });
      }
      if (query.contains('SaveMangaFollow')) {
        saveRequests++;
        return saveResponse.future;
      }
      return _jsonResponse({'data': <String, dynamic>{}});
    });
    final provider = AnilistProvider(
      client: client,
      tokenStorage: MemoryTokenStorage('token-utilisateur'),
    );
    await provider.initialized;
    const manga = AnilistManga(
      id: 123,
      titleRomaji: 'Kumo',
      coverUrl: '',
      bannerUrl: '',
      description: '',
      genres: [],
    );

    final firstMutation = provider.followManga(manga);
    final secondResult = await provider.followManga(manga);
    await Future<void>.delayed(Duration.zero);
    expect(secondResult, isFalse);
    expect(saveRequests, 1);

    saveResponse.complete(
      _jsonResponse({
        'data': {
          'SaveMediaListEntry': {
            'id': 900,
            'mediaId': 123,
            'status': 'CURRENT',
            'progress': 0,
            'repeat': 0,
            'updatedAt': 10,
          },
        },
      }),
    );
    expect(await firstMutation, isTrue);
    provider.dispose();
  });
}

http.Response _jsonResponse(Map<String, dynamic> body, {int status = 200}) {
  return http.Response(jsonEncode(body), status);
}

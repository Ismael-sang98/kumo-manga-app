import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/manga_sama_provider.dart';

void main() {
  test('construit correctement l’endpoint de recherche', () {
    final provider = _provider(baseUrl: 'https://mirror.example/source/');

    expect(
      provider.searchEndpoint.toString(),
      'https://mirror.example/source/template-php/defaut/fetch.php',
    );
    provider.close();
  });

  test('construit et encode correctement l’endpoint des chapitres', () {
    final provider = _provider(baseUrl: 'https://mirror.example/source/');

    final endpoint = provider.chapterEndpoint('L’été & la lune');

    expect(endpoint.path, '/source/s2/scans/get_nb_chap_et_img.php');
    expect(endpoint.queryParameters['oeuvre'], 'L’été & la lune');
    provider.close();
  });

  test('construit et encode correctement les URLs des images', () {
    final provider = _provider(baseUrl: 'https://mirror.example/source/');

    final image = provider.scanImageUrl(
      workName: 'L’été / lune',
      chapterDirectory: 12,
      pageNumber: 3,
    );

    expect(image.host, 'mirror.example');
    expect(image.pathSegments, [
      'source',
      's2',
      'scans',
      'L’été / lune',
      '12',
      '3.jpg',
    ]);
    expect(image.toString(), contains('%2F'));
    provider.close();
  });

  test(
    'findChapters trie les chapitres et conserve leur dossier source',
    () async {
      final client = MockClient((request) async {
        if (request.url.path.contains('get_nb_chap_et_img.php')) {
          return http.Response('{"1": 1, "10.5": 2, "2": 1}', 200);
        }
        return http.Response('<div id="titreOeuvre">Kumo Test</div>', 200);
      });
      final provider = MangaSamaProvider(
        configuration: MangaSourceConfiguration.defaults(),
        client: client,
      );
      final manga = MangaSearchResult(
        id: 'test',
        title: 'Kumo Test',
        catalogueUrl: Uri.parse('https://anime-sama.to/catalogue/kumo/'),
        readerUrl: Uri.parse('https://anime-sama.to/catalogue/kumo/scan/vf/'),
        language: MangaLanguage.vf,
      );

      final chapters = await provider.findChapters(manga);

      expect(chapters.map((chapter) => chapter.id), ['10.5', '2', '1']);
      expect(chapters.first.sourceIndex, 1);
      expect(chapters.first.anilistProgress, 10);
      expect(chapters.first.pageUrls.first.path, contains('/2/1.jpg'));
      provider.close();
    },
  );

  test('n’envoie aucun en-tête AniList ou secret à la source', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response('<html></html>', 200);
    });
    final provider = MangaSamaProvider(
      configuration: MangaSourceConfiguration.fromInput(
        'https://mirror.example/',
      ),
      client: client,
    );

    await provider.search(query: 'kumo');

    final headerNames = capturedRequest.headers.keys
        .map((name) => name.toLowerCase())
        .toSet();
    expect(headerNames, isNot(contains('authorization')));
    expect(headerNames, isNot(contains('cookie')));
    expect(capturedRequest.url.host, 'mirror.example');
    provider.close();
  });

  test('le test reconnaît une connexion valide', () async {
    final provider = _provider(
      body:
          '<a class="asn-search-result" href="/catalogue/test/"><h3>Test</h3></a>',
    );

    final result = await provider.testConnection();

    expect(result.status, MangaSourceTestStatus.success);
    provider.close();
  });

  test('le test détecte une structure inconnue', () async {
    final provider = _provider(body: '<html><body>Nouvelle page</body></html>');

    final result = await provider.testConnection();

    expect(result.status, MangaSourceTestStatus.unrecognizedStructure);
    provider.close();
  });

  test(
    'le test distingue HTTP inattendu, certificat et domaine inaccessible',
    () async {
      final httpProvider = _provider(statusCode: 503);
      final certificateProvider = _provider(
        handler: (request) async =>
            throw http.ClientException('CERTIFICATE_VERIFY_FAILED'),
      );
      final unreachableProvider = _provider(
        handler: (request) async => throw http.ClientException('DNS failure'),
      );

      expect(
        (await httpProvider.testConnection()).status,
        MangaSourceTestStatus.unexpectedStatus,
      );
      expect(
        (await certificateProvider.testConnection()).status,
        MangaSourceTestStatus.invalidCertificate,
      );
      expect(
        (await unreachableProvider.testConnection()).status,
        MangaSourceTestStatus.unreachable,
      );
      httpProvider.close();
      certificateProvider.close();
      unreachableProvider.close();
    },
  );

  test('le test distingue un délai dépassé', () async {
    final provider = _provider(
      timeout: const Duration(milliseconds: 1),
      handler: (request) => Completer<http.Response>().future,
    );

    final result = await provider.testConnection();

    expect(result.status, MangaSourceTestStatus.timeout);
    provider.close();
  });

  test(
    'search extrait #titreAlter, coverUrl HTTPS et préserve les éditions sans polluer les spin-offs',
    () async {
      final client = MockClient((request) async {
        if (request.url.path.contains('fetch.php')) {
          return http.Response(
            '<a class="asn-search-result" href="/catalogue/opm/">'
            '<img src="https://cdn.statically.io/img/opm.jpg" />'
            '<h3>One Punch Man</h3>'
            '<p>OPM, Wanpanman</p>'
            '</a>',
            200,
          );
        }
        if (request.url.path == '/catalogue/opm/') {
          return http.Response(
            '<h2 id="titreAlter">One-Punch Man, Coup de Poing</h2>'
            'panneauScan("Scans Version Originale", "scan/vf")'
            'panneauScan("Scans Spin-off", "scan_spinoff/vf")',
            200,
          );
        }
        return http.Response('', 404);
      });
      final provider = MangaSamaProvider(
        configuration: MangaSourceConfiguration.defaults(),
        client: client,
      );

      final results = await provider.search(
        query: 'One Punch Man',
        language: MangaLanguage.vf,
        allowProgressiveFallback: false,
      );

      expect(results.length, 2);
      final mainEdition = results.first;
      expect(mainEdition.title, 'One Punch Man');
      expect(mainEdition.coverUrl, 'https://cdn.statically.io/img/opm.jpg');
      expect(
        mainEdition.altTitles,
        containsAll(<String>['OPM', 'Wanpanman', 'Coup de Poing']),
      );

      final spinOff = results[1];
      expect(spinOff.title, 'One Punch Man Spin off');
      expect(spinOff.altTitles, isEmpty);
      provider.close();
    },
  );
}

MangaSamaProvider _provider({
  String baseUrl = 'https://mirror.example/',
  String body = '',
  int statusCode = 200,
  Duration timeout = const Duration(seconds: 1),
  Future<http.Response> Function(http.Request request)? handler,
}) {
  return MangaSamaProvider(
    configuration: MangaSourceConfiguration.fromInput(baseUrl),
    requestTimeout: timeout,
    client: MockClient(
      handler ?? (request) async => http.Response(body, statusCode),
    ),
  );
}

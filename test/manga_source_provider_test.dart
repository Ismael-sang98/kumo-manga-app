import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('charge la source par défaut sans préférence', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = MangaSourceProvider(serviceFactory: _serviceFactory());

    await provider.initialized;

    expect(provider.activeBaseUri, MangaSourceConfiguration.defaultBaseUri);
    expect(provider.service, isNotNull);
    provider.dispose();
  });

  test('enregistre puis restaure l’URL après un redémarrage simulé', () async {
    SharedPreferences.setMockInitialValues({});
    final firstProvider = MangaSourceProvider(
      serviceFactory: _serviceFactory(),
    );
    await firstProvider.initialized;

    expect(await firstProvider.save('https://mirror.example/base'), isTrue);
    expect(
      firstProvider.activeBaseUri.toString(),
      'https://mirror.example/base/',
    );
    firstProvider.dispose();

    final restartedProvider = MangaSourceProvider(
      serviceFactory: _serviceFactory(),
    );
    await restartedProvider.initialized;

    expect(
      restartedProvider.activeBaseUri.toString(),
      'https://mirror.example/base/',
    );
    restartedProvider.dispose();
  });

  test('restaure l’adresse par défaut et supprime la préférence', () async {
    SharedPreferences.setMockInitialValues({
      MangaSourceProvider.preferencesKey: 'https://mirror.example/',
    });
    final provider = MangaSourceProvider(serviceFactory: _serviceFactory());
    await provider.initialized;

    expect(await provider.restoreDefault(), isTrue);

    final preferences = await SharedPreferences.getInstance();
    expect(provider.activeBaseUri, MangaSourceConfiguration.defaultBaseUri);
    expect(
      preferences.containsKey(MangaSourceProvider.preferencesKey),
      isFalse,
    );
    provider.dispose();
  });

  test('une saisie invalide conserve la dernière valeur valide', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = MangaSourceProvider(serviceFactory: _serviceFactory());
    await provider.initialized;
    await provider.save('https://mirror.example/');
    final previousService = provider.service;
    final previousGeneration = provider.serviceGeneration;

    expect(await provider.save('http://localhost/'), isFalse);

    final preferences = await SharedPreferences.getInstance();
    expect(provider.activeBaseUri.toString(), 'https://mirror.example/');
    expect(
      preferences.getString(MangaSourceProvider.preferencesKey),
      'https://mirror.example/',
    );
    expect(provider.service, same(previousService));
    expect(provider.serviceGeneration, previousGeneration);
    provider.dispose();
  });

  test('recrée immédiatement le service après un changement', () async {
    SharedPreferences.setMockInitialValues({});
    final createdUris = <Uri>[];
    final provider = MangaSourceProvider(
      serviceFactory: (configuration) {
        createdUris.add(configuration.baseUri);
        return MangaSamaProvider(
          configuration: configuration,
          client: MockClient((request) async => http.Response('', 200)),
        );
      },
    );
    await provider.initialized;
    final previousService = provider.service;
    final previousGeneration = provider.serviceGeneration;

    await provider.save('https://mirror.example/');

    expect(provider.service, isNot(same(previousService)));
    expect(provider.serviceGeneration, previousGeneration + 1);
    expect(createdUris.last.toString(), 'https://mirror.example/');
    provider.dispose();
  });

  test('un échec temporaire du test ne bloque pas l’enregistrement', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = MangaSourceProvider(
      serviceFactory: _serviceFactory(statusCode: 503),
    );
    await provider.initialized;

    final result = await provider.testConnection('https://mirror.example/');

    expect(result?.status, MangaSourceTestStatus.unexpectedStatus);
    expect(await provider.save('https://mirror.example/'), isTrue);
    expect(provider.activeBaseUri.toString(), 'https://mirror.example/');
    provider.dispose();
  });
}

MangaSourceServiceFactory _serviceFactory({int statusCode = 200}) {
  return (configuration) => MangaSamaProvider(
    configuration: configuration,
    client: MockClient(
      (request) async => http.Response(
        '<a class="asn-search-result" href="/catalogue/test/"><h3>Test</h3></a>',
        statusCode,
      ),
    ),
  );
}

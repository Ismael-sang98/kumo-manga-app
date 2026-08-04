import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/config/manga_source_configuration.dart';

void main() {
  test('charge l’URL Anime-Sama par défaut', () {
    final configuration = MangaSourceConfiguration.defaults();

    expect(configuration.baseUri.toString(), 'https://anime-sama.to/');
  });

  test('normalise les espaces et le slash final', () {
    final configuration = MangaSourceConfiguration.fromInput(
      '  https://MIRROR.example//source//  ',
    );

    expect(configuration.baseUri.toString(), 'https://mirror.example/source/');
  });

  test('refuse HTTP', () {
    expect(
      () => MangaSourceConfiguration.fromInput('http://example.com'),
      throwsA(isA<MangaSourceValidationException>()),
    );
  });

  test('refuse une URL relative', () {
    expect(
      () => MangaSourceConfiguration.fromInput('/catalogue/'),
      throwsA(isA<MangaSourceValidationException>()),
    );
  });

  test('refuse localhost et les adresses IP privées', () {
    for (final value in [
      'https://localhost/',
      'https://sub.localhost/',
      'https://machine.local/',
      'https://127.0.0.1/',
      'https://10.0.0.2/',
      'https://172.16.5.4/',
      'https://192.168.1.2/',
      'https://[::1]/',
      'https://[fd00::1]/',
    ]) {
      expect(
        () => MangaSourceConfiguration.fromInput(value),
        throwsA(isA<MangaSourceValidationException>()),
        reason: value,
      );
    }
  });

  test('refuse les identifiants intégrés', () {
    expect(
      () => MangaSourceConfiguration.fromInput(
        'https://user:password@example.com/',
      ),
      throwsA(isA<MangaSourceValidationException>()),
    );
  });

  test('refuse les paramètres et fragments', () {
    for (final value in [
      'https://example.com/?source=1',
      'https://example.com/#catalogue',
    ]) {
      expect(
        () => MangaSourceConfiguration.fromInput(value),
        throwsA(isA<MangaSourceValidationException>()),
      );
    }
  });
}

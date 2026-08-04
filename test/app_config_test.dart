import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/config/app_config.dart';

void main() {
  test('le Client ID AniList intégré est configuré', () {
    expect(AppConfig.anilistClientId, isNotEmpty);
    expect(AppConfig.anilistClientId, matches(RegExp(r'^\d+$')));
  });
}

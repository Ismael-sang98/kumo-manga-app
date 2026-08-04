import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/services/anilist_oauth.dart';

void main() {
  test('l’URL OAuth contient la route et le callback attendus', () {
    final uri = buildAnilistAuthorizationUri(
      clientId: '1234',
      state: 'secure-state',
    );

    expect(uri.scheme, 'https');
    expect(uri.host, 'anilist.co');
    expect(uri.path, '/api/v2/oauth/authorize');
    expect(uri.queryParameters['client_id'], '1234');
    expect(uri.queryParameters.containsKey('redirect_uri'), isFalse);
    expect(uri.queryParameters['response_type'], 'token');
    expect(uri.queryParameters['state'], 'secure-state');
  });

  test('le callback valide le token et le state', () {
    final result = parseAnilistCallback(
      Uri.parse(
        'mangaapp://callback#access_token=jwt-token&state=secure-state',
      ),
      expectedState: 'secure-state',
    );

    expect(result.isSuccess, isTrue);
    expect(result.token, 'jwt-token');
  });

  test('le callback refuse un state différent', () {
    final result = parseAnilistCallback(
      Uri.parse('mangaapp://callback#access_token=jwt-token&state=other'),
      expectedState: 'secure-state',
    );

    expect(result.isSuccess, isFalse);
    expect(result.error, isNotNull);
  });
}

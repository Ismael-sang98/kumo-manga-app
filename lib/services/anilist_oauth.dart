const anilistRedirectUrl = 'mangaapp://callback';

class AnilistOAuthResult {
  const AnilistOAuthResult._({this.token, this.error});

  const AnilistOAuthResult.success(String token) : this._(token: token);

  const AnilistOAuthResult.failure(String error) : this._(error: error);

  final String? token;
  final String? error;

  bool get isSuccess => token?.isNotEmpty == true;
}

Uri buildAnilistAuthorizationUri({
  required String clientId,
  required String state,
}) {
  return Uri.https('anilist.co', '/api/v2/oauth/authorize', {
    'client_id': clientId.trim(),
    'response_type': 'token',
    'state': state,
  });
}

bool isAnilistCallback(Uri uri) =>
    uri.scheme == 'mangaapp' && uri.host == 'callback';

AnilistOAuthResult parseAnilistCallback(
  Uri uri, {
  required String expectedState,
}) {
  if (!isAnilistCallback(uri)) {
    return const AnilistOAuthResult.failure('Callback AniList non autorisé.');
  }

  final parameters = <String, String>{...uri.queryParameters};
  if (uri.fragment.isNotEmpty) {
    try {
      parameters.addAll(Uri.splitQueryString(uri.fragment));
    } on FormatException {
      return const AnilistOAuthResult.failure('Réponse AniList invalide.');
    }
  }

  final oauthError = parameters['error_description'] ?? parameters['error'];
  if (oauthError?.isNotEmpty == true) {
    return AnilistOAuthResult.failure(
      'AniList a refusé la connexion : $oauthError',
    );
  }
  if (parameters['state'] != expectedState) {
    return const AnilistOAuthResult.failure(
      'La réponse AniList ne correspond pas à cette demande de connexion.',
    );
  }
  final token = parameters['access_token'];
  if (token == null || token.isEmpty) {
    return const AnilistOAuthResult.failure(
      'AniList n’a renvoyé aucun token. Vérifiez la Redirect URL du client.',
    );
  }
  return AnilistOAuthResult.success(token);
}

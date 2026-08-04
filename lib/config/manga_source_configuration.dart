class MangaSourceValidationException implements Exception {
  const MangaSourceValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MangaSourceConfiguration {
  const MangaSourceConfiguration._(this.baseUri);

  static final Uri defaultBaseUri = Uri.parse('https://anime-sama.to/');

  factory MangaSourceConfiguration.fromInput(String input) {
    final normalized = normalizeBaseUri(input);
    return MangaSourceConfiguration._(normalized);
  }

  factory MangaSourceConfiguration.defaults() {
    return MangaSourceConfiguration._(defaultBaseUri);
  }

  final Uri baseUri;

  Uri resolve(String relativePath) => baseUri.resolve(relativePath);

  Uri replaceWithPathSegments(Iterable<String> relativeSegments) {
    return baseUri.replace(
      pathSegments: [
        ...baseUri.pathSegments.where((segment) => segment.isNotEmpty),
        ...relativeSegments,
      ],
      query: null,
      fragment: null,
    );
  }

  static Uri normalizeBaseUri(String input) {
    final trimmed = input.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.isAbsolute) {
      throw const MangaSourceValidationException(
        'Saisissez une URL HTTPS absolue.',
      );
    }
    if (uri.scheme.toLowerCase() != 'https') {
      throw const MangaSourceValidationException(
        'Seules les adresses HTTPS sont autorisées.',
      );
    }
    if (uri.host.isEmpty) {
      throw const MangaSourceValidationException(
        'L’adresse doit contenir un nom de domaine.',
      );
    }
    if (uri.userInfo.isNotEmpty) {
      throw const MangaSourceValidationException(
        'Les identifiants intégrés dans l’URL sont interdits.',
      );
    }
    if (uri.hasQuery || uri.hasFragment) {
      throw const MangaSourceValidationException(
        'L’URL de base ne doit contenir ni paramètres ni fragment.',
      );
    }
    if (_isForbiddenHost(uri.host)) {
      throw const MangaSourceValidationException(
        'Les adresses locales, privées ou de boucle locale sont interdites.',
      );
    }

    final normalizedSegments =
        uri.pathSegments
            .where((segment) => segment.isNotEmpty)
            .toList(growable: true)
          ..add('');
    var normalizedHost = uri.host.toLowerCase();
    if (normalizedHost.endsWith('.')) {
      normalizedHost = normalizedHost.substring(0, normalizedHost.length - 1);
    }
    if (normalizedSegments.length == 1) {
      return uri.replace(scheme: 'https', host: normalizedHost, path: '/');
    }
    return uri.replace(
      scheme: 'https',
      host: normalizedHost,
      pathSegments: normalizedSegments,
    );
  }

  static bool _isForbiddenHost(String rawHost) {
    var host = rawHost.toLowerCase().replaceAll(RegExp(r'^\[|\]$'), '');
    if (host.endsWith('.')) host = host.substring(0, host.length - 1);
    if (host == 'localhost' ||
        host.endsWith('.localhost') ||
        host == 'local' ||
        host.endsWith('.local')) {
      return true;
    }

    if (host.contains(':')) {
      if (host == '::' || host == '::1') return true;
      if (host.startsWith('fc') || host.startsWith('fd')) return true;
      if (RegExp(r'^fe[89ab]').hasMatch(host)) return true;
      final mappedIpv4 = host.split(':').last;
      if (_isForbiddenIpv4(mappedIpv4)) return true;
      return false;
    }
    return _isForbiddenIpv4(host);
  }

  static bool _isForbiddenIpv4(String host) {
    final parts = host.split('.');
    if (parts.length != 4) return false;
    final numbers = parts.map(int.tryParse).toList(growable: false);
    if (numbers.any((number) => number == null || number < 0 || number > 255)) {
      return false;
    }
    final first = numbers[0]!;
    final second = numbers[1]!;
    return first == 0 ||
        first == 10 ||
        first == 127 ||
        (first == 100 && second >= 64 && second <= 127) ||
        (first == 169 && second == 254) ||
        (first == 172 && second >= 16 && second <= 31) ||
        (first == 192 && second == 168) ||
        (first == 198 && (second == 18 || second == 19)) ||
        first >= 224;
  }
}

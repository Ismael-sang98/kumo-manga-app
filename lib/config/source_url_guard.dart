import 'package:manga_app/config/manga_source_configuration.dart';

/// Shared HTTPS & anti-SSRF validator for source base URLs and external CDN
/// nodes (such as MangaDex@Home image servers).
abstract final class SourceUrlGuard {
  /// Validates and normalizes a source base URI (`https://`, no userInfo,
  /// no query/fragment, no localhost/private/loopback/link-local/CGNAT IPs).
  static Uri validateBaseUri(String input) =>
      MangaSourceConfiguration.normalizeBaseUri(input);

  /// Validates a MangaDex@Home (or similar CDN) node base URL.
  /// Allows optional non-empty path prefixes while enforcing HTTPS + anti-SSRF
  /// and forbidding credentials, query strings, and fragments.
  static Uri validateCdnBaseUri(String input) {
    final normalized = MangaSourceConfiguration.normalizeBaseUri(input);
    final raw = normalized.toString();
    return raw.endsWith('/')
        ? Uri.parse(raw.substring(0, raw.length - 1))
        : normalized;
  }

  /// Checks whether [uri] is HTTPS, passes anti-SSRF host rules, and belongs
  /// to [trustedBaseUri] (exact host or subdomain).
  static bool isTrustedForBase(Uri uri, Uri trustedBaseUri) {
    if (!uri.isAbsolute || uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    try {
      MangaSourceConfiguration.normalizeBaseUri('https://${uri.host}/');
    } on MangaSourceValidationException {
      return false;
    }
    final expectedHost = trustedBaseUri.host.toLowerCase();
    final actualHost = uri.host.toLowerCase();
    return actualHost == expectedHost || actualHost.endsWith('.$expectedHost');
  }
}

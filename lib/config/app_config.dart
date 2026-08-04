abstract final class AppConfig {
  static const String anilistClientId = String.fromEnvironment(
    'ANILIST_CLIENT_ID',
    defaultValue: '47683',
  );
}

import 'package:manga_app/data/platform/biometric_auth_adapter_stub.dart'
    if (dart.library.io) 'package:manga_app/data/platform/biometric_auth_adapter_io.dart'
    as impl;
import 'package:manga_app/domain/models/app_lock.dart';

/// Authentification locale (empreinte, repli code du téléphone) — ADR-0003.
/// Ne lève jamais d'exception : toute issue devient un [AppLockAuthResult].
abstract interface class BiometricAuthAdapter {
  /// Vrai si l'appareil a un verrouillage d'écran ou une biométrie enrôlée.
  Future<bool> isAvailable();

  Future<AppLockAuthResult> authenticate({required String reason});
}

/// Masquage de l'aperçu dans les applications récentes (sans `FLAG_SECURE`).
abstract interface class PrivacyScreenAdapter {
  /// Renvoie `false` si la plateforme ne sait pas masquer l'aperçu (Android
  /// < 13, Web) : l'interface affiche alors son propre voile.
  Future<bool> setRecentsHidden(bool hidden);
}

BiometricAuthAdapter createPlatformBiometricAuthAdapter() =>
    impl.createPlatformBiometricAuthAdapter();

PrivacyScreenAdapter createPlatformPrivacyScreenAdapter() =>
    impl.createPlatformPrivacyScreenAdapter();

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:manga_app/data/platform/biometric_auth_adapter.dart';
import 'package:manga_app/domain/models/app_lock.dart';

class LocalAuthBiometricAdapter implements BiometricAuthAdapter {
  LocalAuthBiometricAdapter({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object catch (error) {
      debugPrint('AppLock: isDeviceSupported indisponible ($error)');
      return false;
    }
  }

  @override
  Future<AppLockAuthResult> authenticate({required String reason}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Repli PIN / schéma / mot de passe du téléphone (ADR-0003, A1).
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? AppLockAuthResult.success : AppLockAuthResult.canceled;
    } on LocalAuthException catch (error) {
      return mapLocalAuthCode(error.code);
    } on Object catch (error) {
      debugPrint('AppLock: échec inattendu ($error)');
      return AppLockAuthResult.failed;
    }
  }
}

/// Correspondance `LocalAuthExceptionCode` → [AppLockAuthResult]
/// (`02_TRD` §2.3).
@visibleForTesting
AppLockAuthResult mapLocalAuthCode(LocalAuthExceptionCode code) =>
    switch (code) {
      LocalAuthExceptionCode.userCanceled ||
      LocalAuthExceptionCode.systemCanceled ||
      LocalAuthExceptionCode.timeout ||
      LocalAuthExceptionCode.userRequestedFallback =>
        AppLockAuthResult.canceled,
      LocalAuthExceptionCode.temporaryLockout ||
      LocalAuthExceptionCode.biometricLockout => AppLockAuthResult.lockedOut,
      LocalAuthExceptionCode.noCredentialsSet ||
      LocalAuthExceptionCode.noBiometricHardware ||
      LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
      LocalAuthExceptionCode.uiUnavailable => AppLockAuthResult.unavailable,
      _ => AppLockAuthResult.failed,
    };

class MethodChannelPrivacyScreenAdapter implements PrivacyScreenAdapter {
  static const MethodChannel _channel = MethodChannel('kumo/privacy');

  @override
  Future<bool> setRecentsHidden(bool hidden) async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('setRecentsHidden', {
            'hidden': hidden,
          }) ??
          false;
    } on Object catch (error) {
      debugPrint('AppLock: masquage des récentes indisponible ($error)');
      return false;
    }
  }
}

BiometricAuthAdapter createPlatformBiometricAuthAdapter() =>
    LocalAuthBiometricAdapter();

PrivacyScreenAdapter createPlatformPrivacyScreenAdapter() =>
    MethodChannelPrivacyScreenAdapter();

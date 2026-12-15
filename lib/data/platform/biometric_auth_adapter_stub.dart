import 'package:manga_app/data/platform/biometric_auth_adapter.dart';
import 'package:manga_app/domain/models/app_lock.dart';

class StubBiometricAuthAdapter implements BiometricAuthAdapter {
  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<AppLockAuthResult> authenticate({required String reason}) async =>
      AppLockAuthResult.unavailable;
}

class StubPrivacyScreenAdapter implements PrivacyScreenAdapter {
  @override
  Future<bool> setRecentsHidden(bool hidden) async => false;
}

BiometricAuthAdapter createPlatformBiometricAuthAdapter() =>
    StubBiometricAuthAdapter();

PrivacyScreenAdapter createPlatformPrivacyScreenAdapter() =>
    StubPrivacyScreenAdapter();

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:manga_app/data/platform/biometric_auth_adapter_io.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Formule 7 — AppLockPolicy.shouldLockOnResume', () {
    final t0 = DateTime.utc(2026, 12, 15, 10);
    bool lock({
      bool enabled = true,
      DateTime? pausedAt,
      required Duration away,
      AppLockRelockDelay delay = AppLockRelockDelay.oneMinute,
    }) => AppLockPolicy.shouldLockOnResume(
      isEnabled: enabled,
      pausedAt: pausedAt ?? t0,
      now: t0.add(away),
      delay: delay,
    );

    test('désactivé ou jamais passé en arrière-plan : jamais verrouillé', () {
      expect(lock(enabled: false, away: const Duration(hours: 1)), isFalse);
      expect(
        AppLockPolicy.shouldLockOnResume(
          isEnabled: true,
          pausedAt: null,
          now: t0,
          delay: AppLockRelockDelay.immediate,
        ),
        isFalse,
      );
    });

    test('juste avant / exactement au délai', () {
      expect(lock(away: const Duration(seconds: 59)), isFalse);
      expect(lock(away: const Duration(seconds: 60)), isTrue);
      expect(
        lock(
          away: const Duration(minutes: 14, seconds: 59),
          delay: AppLockRelockDelay.fifteenMinutes,
        ),
        isFalse,
      );
    });

    test('Immédiat : verrouille dès le retour', () {
      expect(
        lock(away: Duration.zero, delay: AppLockRelockDelay.immediate),
        isTrue,
      );
    });

    test('horloge reculée : verrouille par sécurité', () {
      expect(lock(away: const Duration(minutes: -5)), isTrue);
    });

    test('délai persisté inconnu → 1 min par défaut', () {
      expect(
        AppLockRelockDelay.fromSeconds(300),
        AppLockRelockDelay.fiveMinutes,
      );
      expect(AppLockRelockDelay.fromSeconds(42), AppLockRelockDelay.oneMinute);
      expect(
        AppLockRelockDelay.fromSeconds(null),
        AppLockRelockDelay.oneMinute,
      );
    });
  });

  test('codes local_auth → AppLockAuthResult (02_TRD §2.3)', () {
    expect(
      mapLocalAuthCode(LocalAuthExceptionCode.userCanceled),
      AppLockAuthResult.canceled,
    );
    expect(
      mapLocalAuthCode(LocalAuthExceptionCode.biometricLockout),
      AppLockAuthResult.lockedOut,
    );
    expect(
      mapLocalAuthCode(LocalAuthExceptionCode.noCredentialsSet),
      AppLockAuthResult.unavailable,
    );
    expect(
      mapLocalAuthCode(LocalAuthExceptionCode.deviceError),
      AppLockAuthResult.failed,
    );
  });

  group('AppLockController', () {
    late DateTime now;
    late FakeBiometricAuthAdapter auth;
    late FakePrivacyScreenAdapter privacy;

    Future<AppLockController> create({
      Map<String, Object> prefs = const {},
      bool nativeHiding = true,
    }) async {
      SharedPreferences.setMockInitialValues(prefs);
      privacy = FakePrivacyScreenAdapter(supported: nativeHiding);
      final controller = AppLockController(
        auth: auth,
        privacy: privacy,
        clock: () => now,
      );
      addTearDown(controller.dispose);
      await controller.initialized;
      return controller;
    }

    setUp(() {
      now = DateTime.utc(2026, 12, 15, 10);
      auth = FakeBiometricAuthAdapter();
    });

    test('désactivé par défaut : déverrouillé, rien n’est masqué', () async {
      final lock = await create();
      expect(lock.isReady, isTrue);
      expect(lock.isEnabled, isFalse);
      expect(lock.isLocked, isFalse);
      expect(privacy.calls, isEmpty);
    });

    test(
      'activé : verrouillé au lancement et aperçu des récentes masqué',
      () async {
        final lock = await create(prefs: {AppLockController.enabledKey: true});
        expect(lock.state, AppLockState.locked);
        expect(privacy.calls, [true]);

        expect(await lock.unlock(), AppLockAuthResult.success);
        expect(lock.isLocked, isFalse);
      },
    );

    test('échec ou annulation : reste verrouillé', () async {
      final lock = await create(prefs: {AppLockController.enabledKey: true});
      auth.result = AppLockAuthResult.canceled;
      await lock.unlock();
      expect(lock.state, AppLockState.locked);
      expect(lock.lastResult, AppLockAuthResult.canceled);
    });

    test('retour d’arrière-plan : avant / après le délai', () async {
      final lock = await create(
        prefs: {
          AppLockController.enabledKey: true,
          AppLockController.relockDelayKey: 60,
        },
      );
      await lock.unlock();

      lock.didChangeAppLifecycleState(AppLifecycleState.paused);
      now = now.add(const Duration(seconds: 30));
      lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(lock.isLocked, isFalse);

      lock.didChangeAppLifecycleState(AppLifecycleState.paused);
      now = now.add(const Duration(minutes: 2));
      lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(lock.isLocked, isTrue);
    });

    test(
      '« inactive » seul (volet de notifications) ne reverrouille pas',
      () async {
        final lock = await create(
          prefs: {
            AppLockController.enabledKey: true,
            AppLockController.relockDelayKey: 0,
          },
        );
        await lock.unlock();
        lock.didChangeAppLifecycleState(AppLifecycleState.inactive);
        now = now.add(const Duration(minutes: 10));
        lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
        expect(lock.isLocked, isFalse);
      },
    );

    test(
      'cycle de vie ignoré pendant l’authentification (écran du code)',
      () async {
        final lock = await create(
          prefs: {
            AppLockController.enabledKey: true,
            AppLockController.relockDelayKey: 0,
          },
        );
        auth.pending = Completer<AppLockAuthResult>();
        final unlocking = lock.unlock();
        expect(lock.state, AppLockState.authenticating);

        // L'écran du code du téléphone met Kumo en pause puis le reprend.
        lock.didChangeAppLifecycleState(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 20));
        lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
        auth.pending!.complete(AppLockAuthResult.success);
        await unlocking;

        expect(lock.isLocked, isFalse);
      },
    );

    test('activation et désactivation exigent une authentification', () async {
      final lock = await create();
      auth.result = AppLockAuthResult.canceled;
      expect(await lock.enable(), AppLockAuthResult.canceled);
      expect(lock.isEnabled, isFalse);

      auth.result = AppLockAuthResult.success;
      await lock.enable();
      expect(lock.isEnabled, isTrue);
      expect(lock.isLocked, isFalse, reason: 'pas de verrou immédiat');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AppLockController.enabledKey), isTrue);

      auth.result = AppLockAuthResult.failed;
      await lock.disable();
      expect(lock.isEnabled, isTrue);

      auth.result = AppLockAuthResult.success;
      await lock.disable();
      expect(lock.isEnabled, isFalse);
      expect(privacy.calls.last, isFalse);
    });

    test('verrouillage d’écran supprimé : désactivation possible sans '
        'authentification', () async {
      final lock = await create(prefs: {AppLockController.enabledKey: true});
      auth
        ..result = AppLockAuthResult.unavailable
        ..available = false;
      await lock.unlock();
      expect(lock.isLocked, isTrue);

      final calls = auth.authenticateCalls;
      expect(await lock.disable(), AppLockAuthResult.success);
      expect(auth.authenticateCalls, calls);
      expect(lock.isEnabled, isFalse);
      expect(lock.isLocked, isFalse);
    });

    test('Android < 13 : voile de confidentialité sur « inactive »', () async {
      final lock = await create(
        prefs: {AppLockController.enabledKey: true},
        nativeHiding: false,
      );
      await lock.unlock();
      lock.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(lock.showPrivacyVeil, isTrue);
      lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(lock.showPrivacyVeil, isFalse);
    });

    test('délai et proposition unique persistés', () async {
      final lock = await create();
      await lock.setRelockDelay(AppLockRelockDelay.fiveMinutes);
      await lock.markPromptShown();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(AppLockController.relockDelayKey), 300);
      expect(prefs.getBool(AppLockController.promptShownKey), isTrue);
    });
  });
}

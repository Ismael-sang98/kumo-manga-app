import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/lock/app_lock_gate.dart';
import 'package:manga_app/widgets/lock/app_lock_prompt_sheet.dart';
import 'package:manga_app/widgets/profile/security_settings_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  late FakeBiometricAuthAdapter auth;
  late FakePrivacyScreenAdapter privacy;

  AppLockController createLock(WidgetTester tester) {
    final lock = AppLockController(auth: auth, privacy: privacy);
    addTearDown(lock.dispose);
    return lock;
  }

  Future<void> pumpGate(WidgetTester tester, AppLockController lock) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppLockController>.value(
        value: lock,
        child: MaterialApp(
          builder: (context, child) => AppLockGate(child: child!),
          home: const Scaffold(body: Text('Bibliothèque secrète')),
        ),
      ),
    );
    await tester.runAsync(() => lock.initialized);
    await tester.pumpAndSettle();
  }

  setUp(() {
    auth = FakeBiometricAuthAdapter();
    privacy = FakePrivacyScreenAdapter();
  });

  group('S-10 AppLockGate', () {
    testWidgets('verrou désactivé : application directement accessible', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final lock = createLock(tester);
      await pumpGate(tester, lock);
      expect(find.text('Kumo est verrouillé'), findsNothing);
      expect(auth.authenticateCalls, 0);
      await tester.tap(find.text('Bibliothèque secrète'));
    });

    testWidgets(
      'verrou actif : invite automatique, contenu caché puis révélé',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          AppLockController.enabledKey: true,
        });
        auth.result = AppLockAuthResult.canceled;
        final lock = createLock(tester);
        await pumpGate(tester, lock);

        expect(auth.authenticateCalls, 1, reason: 'dialogue système auto');
        expect(find.text('Kumo est verrouillé'), findsOneWidget);
        expect(
          find.text('Touchez Déverrouiller pour réessayer.'),
          findsOneWidget,
        );
        // Le contenu reste monté mais n'est ni touchable ni lu par TalkBack.
        expect(find.text('Bibliothèque secrète').hitTestable(), findsNothing);
        expect(find.bySemanticsLabel('Bibliothèque secrète'), findsNothing);

        auth.result = AppLockAuthResult.success;
        await tester.tap(find.text('Déverrouiller'));
        await tester.pumpAndSettle();

        expect(find.text('Kumo est verrouillé'), findsNothing);
        expect(find.text('Bibliothèque secrète').hitTestable(), findsOneWidget);
      },
    );

    testWidgets('verrouillage d’écran supprimé : bouton de désactivation', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        AppLockController.enabledKey: true,
      });
      auth
        ..available = false
        ..result = AppLockAuthResult.unavailable;
      final lock = createLock(tester);
      await pumpGate(tester, lock);

      expect(find.textContaining('Aucun verrouillage d’écran'), findsOneWidget);
      await tester.tap(find.text('Désactiver le verrouillage'));
      await tester.pumpAndSettle();

      expect(lock.isEnabled, isFalse);
      expect(find.text('Kumo est verrouillé'), findsNothing);
    });
  });

  group('M-10 AppLockPromptSheet', () {
    Future<BuildContext> pumpHost(WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Accueil'))),
      );
      return tester.element(find.text('Accueil'));
    }

    testWidgets('proposée une seule fois, active le verrou', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final lock = createLock(tester);
      final context = await pumpHost(tester);

      final prompt = maybePromptAppLock(context, lock);
      await tester.runAsync(() => lock.initialized);
      await tester.pumpAndSettle();
      expect(find.text('Protéger Kumo'), findsOneWidget);
      expect(lock.promptShown, isTrue);

      await tester.tap(find.text('Activer le verrouillage'));
      await tester.pumpAndSettle();
      await prompt;
      expect(find.text('Protéger Kumo'), findsNothing);
      expect(lock.isEnabled, isTrue);

      await maybePromptAppLock(context, lock);
      await tester.pumpAndSettle();
      expect(find.text('Protéger Kumo'), findsNothing);
    });

    testWidgets('« Plus tard » ne réaffiche jamais la feuille', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final lock = createLock(tester);
      final context = await pumpHost(tester);

      maybePromptAppLock(context, lock).ignore();
      await tester.runAsync(() => lock.initialized);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plus tard'));
      await tester.pumpAndSettle();
      expect(lock.isEnabled, isFalse);

      await maybePromptAppLock(context, lock);
      await tester.pumpAndSettle();
      expect(find.text('Protéger Kumo'), findsNothing);
    });

    testWidgets('pas de proposition sans verrouillage d’écran', (tester) async {
      SharedPreferences.setMockInitialValues({});
      auth.available = false;
      final lock = createLock(tester);
      final context = await pumpHost(tester);

      final prompt = maybePromptAppLock(context, lock);
      await tester.runAsync(() => lock.initialized);
      await tester.pumpAndSettle();
      await prompt;
      expect(find.text('Protéger Kumo'), findsNothing);
      expect(lock.promptShown, isFalse);
    });
  });

  testWidgets('Profil › Sécurité : interrupteur et délai de reverrouillage', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final lock = createLock(tester);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppLockController>.value(
        value: lock,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SecuritySettingsCard()),
          ),
        ),
      ),
    );
    await tester.runAsync(() => lock.initialized);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('relock-fiveMinutes')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('app-lock-switch')));
    await tester.pumpAndSettle();
    expect(lock.isEnabled, isTrue);

    await tester.tap(find.byKey(const ValueKey('relock-fiveMinutes')));
    await tester.pumpAndSettle();
    expect(lock.relockDelay, AppLockRelockDelay.fiveMinutes);

    auth.result = AppLockAuthResult.canceled;
    await tester.tap(find.byKey(const ValueKey('app-lock-switch')));
    await tester.pumpAndSettle();
    expect(lock.isEnabled, isTrue, reason: 'désactivation refusée');
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/launch/kumo_launch_mark.dart';
import 'package:manga_app/widgets/lock/kumo_static_cloud.dart';
import 'package:provider/provider.dart';

/// `S-10` : écran de verrouillage. Le nuage occupe exactement la place du
/// splash natif ; le dialogue système s'ouvre seul à l'affichage.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _unlock();
    });
  }

  Future<void> _unlock() => context.read<AppLockController>().unlock();

  Future<void> _disable() => context.read<AppLockController>().disable();

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLockController>();
    final busy = lock.state == AppLockState.authenticating;
    final unavailable = lock.lastResult == AppLockAuthResult.unavailable;
    final textTheme = Theme.of(context).textTheme;
    const onDark = Color(0xFFD4E4FA);
    const onDarkMuted = Color(0xFFB7C4D9);

    return Material(
      color: kumoNightBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentTop =
              constraints.maxHeight / 2 + KumoLaunchMark.cloudHeight / 2 + 36;
          return Stack(
            children: [
              const Center(child: KumoStaticCloud()),
              Positioned(
                top: contentTop,
                left: 32,
                right: 32,
                child: Column(
                  children: [
                    Text(
                      'Kumo est verrouillé',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: onDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: busy || unavailable ? null : _unlock,
                      icon: const Icon(Icons.fingerprint_rounded),
                      label: const Text('Déverrouiller'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD0BCFF),
                        foregroundColor: const Color(0xFF3C0091),
                        minimumSize: const Size(200, 52),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: Text(
                        appLockMessage(lock.lastResult, busy: busy),
                        key: ValueKey(lock.lastResult),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: onDarkMuted,
                        ),
                      ),
                    ),
                    if (unavailable) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _disable,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFD0BCFF),
                        ),
                        child: const Text('Désactiver le verrouillage'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Messages `ERR_LOCK_*` (`ERROR_CATALOG.md`) sous le bouton.
String appLockMessage(AppLockAuthResult? result, {required bool busy}) {
  if (busy) return 'Touchez le capteur d’empreinte ou saisissez votre code.';
  return switch (result) {
    null ||
    AppLockAuthResult.success => 'Empreinte digitale ou code du téléphone.',
    AppLockAuthResult.canceled => 'Touchez Déverrouiller pour réessayer.',
    AppLockAuthResult.lockedOut =>
      'Trop de tentatives. Réessayez dans un instant ou utilisez le code du téléphone.',
    AppLockAuthResult.unavailable =>
      'Aucun verrouillage d’écran n’est configuré sur ce téléphone. '
          'Le verrouillage de Kumo ne peut pas fonctionner.',
    AppLockAuthResult.failed => 'Déverrouillage impossible. Réessayez.',
  };
}

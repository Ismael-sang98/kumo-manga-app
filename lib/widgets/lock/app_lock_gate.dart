import 'package:flutter/material.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/lock/app_lock_screen.dart';
import 'package:manga_app/widgets/lock/kumo_static_cloud.dart';
import 'package:provider/provider.dart';

/// Placé dans `MaterialApp.builder` : couvre toutes les routes. L'application
/// reste montée dessous (chargements conservés) mais n'est ni visible, ni
/// touchable, ni lue par TalkBack tant que le verrou est actif.
class AppLockGate extends StatelessWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLockController>();
    final covered = !lock.isReady || lock.isLocked;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    final Widget cover;
    if (!lock.isReady) {
      cover = const KumoPrivacyVeil(key: ValueKey('veil-loading'));
    } else if (lock.isLocked) {
      cover = const AppLockScreen(key: ValueKey('lock'));
    } else if (lock.showPrivacyVeil) {
      cover = const KumoPrivacyVeil(key: ValueKey('veil-recents'));
    } else {
      cover = const SizedBox.shrink(key: ValueKey('none'));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: covered,
          child: IgnorePointer(ignoring: covered, child: child),
        ),
        AnimatedSwitcher(
          duration: duration,
          // Apparition instantanée (rien ne doit transparaître), sortie en
          // fondu sur l'application déverrouillée.
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          switchInCurve: const Threshold(0),
          switchOutCurve: Curves.easeOutCubic,
          layoutBuilder: (current, previous) =>
              Stack(fit: StackFit.expand, children: [...previous, ?current]),
          child: cover,
        ),
      ],
    );
  }
}

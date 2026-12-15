import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/lock/app_lock_screen.dart';

/// `M-10` : proposée une seule fois après l'ouverture, si l'appareil a un
/// verrouillage d'écran et que le verrou de Kumo est désactivé.
Future<void> maybePromptAppLock(
  BuildContext context,
  AppLockController lock,
) async {
  await lock.initialized;
  if (lock.isEnabled || lock.promptShown) return;
  if (!await lock.isAvailable()) return;
  if (!context.mounted) return;
  await lock.markPromptShown();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => AppLockPromptSheet(lock: lock),
  );
}

class AppLockPromptSheet extends StatefulWidget {
  const AppLockPromptSheet({super.key, required this.lock});

  final AppLockController lock;

  @override
  State<AppLockPromptSheet> createState() => _AppLockPromptSheetState();
}

class _AppLockPromptSheetState extends State<AppLockPromptSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _enable() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.lock.enable();
    if (!mounted) return;
    if (result == AppLockAuthResult.success) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = appLockMessage(result, busy: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.fingerprint_rounded,
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Protéger Kumo',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Déverrouillez avec votre empreinte ou le code du téléphone. '
              'Personne d’autre n’ouvrira votre bibliothèque.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _enable,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: const Text('Activer le verrouillage'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
              child: const Text('Plus tard'),
            ),
            const SizedBox(height: 4),
            Text(
              'Modifiable à tout moment dans Profil › Sécurité.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

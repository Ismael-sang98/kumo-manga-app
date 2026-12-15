import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/lock/app_lock_screen.dart';
import 'package:provider/provider.dart';

/// Carte *Sécurité* de `ProfileScreen` (ADR-0003) : interrupteur du verrou
/// et délai de reverrouillage.
class SecuritySettingsCard extends StatefulWidget {
  const SecuritySettingsCard({super.key});

  @override
  State<SecuritySettingsCard> createState() => _SecuritySettingsCardState();
}

class _SecuritySettingsCardState extends State<SecuritySettingsCard> {
  Future<bool>? _available;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _available ??= _controllerOrNull(context)?.isAvailable();
  }

  static AppLockController? _controllerOrNull(BuildContext context) {
    try {
      return Provider.of<AppLockController>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _toggle(AppLockController lock, bool enable) async {
    setState(() => _busy = true);
    final result = enable ? await lock.enable() : await lock.disable();
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != AppLockAuthResult.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appLockMessage(result, busy: false))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controllerOrNull(context) == null) return const SizedBox.shrink();
    final lock = context.watch<AppLockController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      key: const ValueKey('security-settings-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: FutureBuilder<bool>(
          future: _available,
          builder: (context, snapshot) {
            final available = snapshot.data ?? false;
            final canToggle = !_busy && (available || lock.isEnabled);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Sécurité',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  key: const ValueKey('app-lock-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Verrouiller Kumo'),
                  subtitle: Text(
                    available || lock.isEnabled
                        ? 'Empreinte digitale ou code du téléphone à l’ouverture.'
                        : 'Configurez un verrouillage d’écran sur le téléphone pour l’utiliser.',
                  ),
                  value: lock.isEnabled,
                  onChanged: canToggle ? (value) => _toggle(lock, value) : null,
                ),
                if (lock.isEnabled) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Reverrouiller après un passage en arrière-plan',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final delay in AppLockRelockDelay.values)
                        ChoiceChip(
                          key: ValueKey('relock-${delay.name}'),
                          label: Text(delay.label),
                          selected: lock.relockDelay == delay,
                          onSelected: (_) => lock.setRelockDelay(delay),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

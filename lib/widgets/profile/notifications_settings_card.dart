import 'package:flutter/material.dart';
import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:provider/provider.dart';

class NotificationsSettingsCard extends StatefulWidget {
  const NotificationsSettingsCard({
    super.key,
    this.notificationAdapter,
    this.schedulerAdapter,
    this.onCheckNow,
  });

  final LocalNotificationAdapter? notificationAdapter;
  final BackgroundSchedulerAdapter? schedulerAdapter;
  final Future<int> Function()? onCheckNow;

  @override
  State<NotificationsSettingsCard> createState() =>
      _NotificationsSettingsCardState();
}

class _NotificationsSettingsCardState extends State<NotificationsSettingsCard> {
  static const List<int> _intervalChoicesHours = <int>[0, 6, 12, 24];

  bool _isChecking = false;

  LocalNotificationAdapter get _notifications =>
      widget.notificationAdapter ?? createPlatformLocalNotificationAdapter();

  BackgroundSchedulerAdapter get _scheduler =>
      widget.schedulerAdapter ?? createPlatformBackgroundSchedulerAdapter();

  Future<void> _onToggleNotifications(
    SettingsProvider settings,
    bool enabled,
  ) async {
    if (enabled) {
      // Strictly opt-in: request POST_NOTIFICATIONS only when user toggles ON.
      final granted = await _notifications.requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Autorisation de notifications refusée par le système.',
            ),
          ),
        );
        return;
      }
      final hours = settings.chapterCheckIntervalHours == 0
          ? 12
          : settings.chapterCheckIntervalHours;
      await settings.setChapterCheckIntervalHours(hours);
      await settings.setChapterNotificationsEnabled(true);
      await _scheduler.schedulePeriodicChapterCheck(
        frequency: Duration(hours: hours),
        wifiOnly: settings.downloadWifiOnly,
      );
      return;
    }

    await settings.setChapterNotificationsEnabled(false);
    await _scheduler.cancelPeriodicChapterCheck();
  }

  Future<void> _onSelectInterval(SettingsProvider settings, int hours) async {
    await settings.setChapterCheckIntervalHours(hours);
    if (hours == 0) {
      await settings.setChapterNotificationsEnabled(false);
      await _scheduler.cancelPeriodicChapterCheck();
    } else if (settings.chapterNotificationsEnabled) {
      await _scheduler.schedulePeriodicChapterCheck(
        frequency: Duration(hours: hours),
        wifiOnly: settings.downloadWifiOnly,
      );
    }
  }

  Future<void> _handleCheckNow() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    try {
      final foundCount = widget.onCheckNow == null
          ? 0
          : await widget.onCheckNow!();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            foundCount > 0
                ? '$foundCount manga(s) avec de nouveaux chapitres.'
                : 'Aucun nouveau chapitre détecté.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final enabled = settings.chapterNotificationsEnabled;
        final interval = enabled ? settings.chapterCheckIntervalHours : 0;

        return Container(
          key: const ValueKey('notifications-settings-card'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Veille & Notifications',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  key: const ValueKey('chapter-notifications-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Alertes nouveaux chapitres'),
                  subtitle: const Text(
                    'Vérifie périodiquement vos favoris et suivis AniList en arrière-plan.',
                  ),
                  value: enabled,
                  onChanged: (val) => _onToggleNotifications(settings, val),
                ),
                const SizedBox(height: 8),
                Text(
                  'Fréquence de vérification',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _intervalChoicesHours.map((hours) {
                    return ChoiceChip(
                      key: ValueKey('check-interval-$hours'),
                      label: Text(hours == 0 ? 'Désactivé' : '$hours h'),
                      selected: interval == hours,
                      onSelected: (_) => _onSelectInterval(settings, hours),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const ValueKey('check-chapters-now-button'),
                  onPressed: _isChecking ? null : _handleCheckNow,
                  icon: _isChecking
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                  label: Text(
                    _isChecking ? 'Vérification…' : 'Vérifier maintenant',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

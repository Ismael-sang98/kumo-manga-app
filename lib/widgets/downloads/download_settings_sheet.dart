import 'package:flutter/material.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:provider/provider.dart';

class DownloadSettingsSheet extends StatelessWidget {
  const DownloadSettingsSheet({super.key});

  static const List<int> _quotaChoicesGb = <int>[0, 1, 2, 5, 10];
  static const List<int> _keepChoices = <int>[0, 1, 3, 5, 10];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  'Paramètres de téléchargement',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  key: const ValueKey('download-wifi-only-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Wi-Fi uniquement'),
                  subtitle: const Text(
                    'Met en pause automatiquement sur données mobiles.',
                  ),
                  value: settings.downloadWifiOnly,
                  onChanged: settings.setDownloadWifiOnly,
                ),
                const Divider(height: 24),
                Text(
                  'Nettoyage automatique',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<int>(
                  key: const ValueKey('auto-cleanup-segmented'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<int>(value: 0, label: Text('Désactivé')),
                    ButtonSegment<int>(value: 1, label: Text('Après lecture')),
                    ButtonSegment<int>(value: 2, label: Text('Différé 24h')),
                  ],
                  selected: {settings.autoCleanupMode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      settings.setAutoCleanupMode(selection.first);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Conserver les N derniers chapitres',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _keepChoices.map((count) {
                    final selected = settings.keepLastChapters == count;
                    return ChoiceChip(
                      label: Text(count == 0 ? 'Tous' : '$count'),
                      selected: selected,
                      onSelected: (_) => settings.setKeepLastChapters(count),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Quota de stockage',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quotaChoicesGb.map((gb) {
                    final selected = settings.maxStorageLimitGB == gb;
                    return ChoiceChip(
                      key: ValueKey('quota-chip-$gb'),
                      label: Text(gb == 0 ? 'Illimité' : '$gb Go'),
                      selected: selected,
                      onSelected: (_) => settings.setMaxStorageLimitGB(gb),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

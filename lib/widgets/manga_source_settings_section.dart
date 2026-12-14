import 'package:flutter/material.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/widgets/profile/multi_source_controls_card.dart';
import 'package:provider/provider.dart';

class MangaSourceSettingsSection extends StatefulWidget {
  const MangaSourceSettingsSection({super.key});

  @override
  State<MangaSourceSettingsSection> createState() =>
      _MangaSourceSettingsSectionState();
}

class _MangaSourceSettingsSectionState
    extends State<MangaSourceSettingsSection> {
  final _controller = TextEditingController();
  MangaSourceProvider? _provider;
  bool _hasUserEdited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<MangaSourceProvider>();
    if (_provider == provider) return;
    _provider = provider;
    provider.initialized.then((_) {
      if (!mounted || _hasUserEdited) return;
      _controller.text = provider.activeBaseUri.toString();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _test(MangaSourceProvider provider) async {
    final result = await provider.testConnection(_controller.text);
    if (!mounted || result == null) return;
    _controller.text = result.normalizedUri.toString();
    _hasUserEdited = true;
  }

  Future<void> _save(MangaSourceProvider provider) async {
    final success = await provider.save(_controller.text);
    if (!mounted || !success) return;
    _controller.text = provider.activeBaseUri.toString();
    _hasUserEdited = false;
  }

  Future<void> _restore(MangaSourceProvider provider) async {
    final success = await provider.restoreDefault();
    if (!mounted || !success) return;
    _controller.text = provider.activeBaseUri.toString();
    _hasUserEdited = false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Consumer<MangaSourceProvider>(
      builder: (context, provider, child) {
        if (!provider.isInitialized) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final feedback = provider.feedback;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.dns_outlined, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      'Source manga',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'URL actuellement utilisée',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  provider.activeBaseUri.toString(),
                  key: const ValueKey('manga-source-active-url'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('manga-source-url-field'),
                  controller: _controller,
                  enabled: !provider.isBusy,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nouvelle URL HTTPS',
                    hintText: 'https://exemple.com/',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link),
                  ),
                  onChanged: (_) => _hasUserEdited = true,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('manga-source-test-button'),
                      onPressed: provider.isBusy ? null : () => _test(provider),
                      icon: provider.isTesting
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.network_check),
                      label: const Text('Tester'),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('manga-source-save-button'),
                      onPressed: provider.isBusy ? null : () => _save(provider),
                      icon: provider.isSaving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Enregistrer'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('manga-source-restore-button'),
                      onPressed: provider.isBusy
                          ? null
                          : () => _restore(provider),
                      icon: const Icon(Icons.restore),
                      label: const Text('Restaurer l’adresse par défaut'),
                    ),
                  ],
                ),
                if (feedback != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    key: const ValueKey('manga-source-feedback'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _feedbackColor(
                        colorScheme,
                        feedback.level,
                      ).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _feedbackIcon(feedback.level),
                          color: _feedbackColor(colorScheme, feedback.level),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(feedback.message)),
                      ],
                    ),
                  ),
                ],
                MultiSourceControlsCard(provider: provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _feedbackColor(
    ColorScheme colorScheme,
    MangaSourceFeedbackLevel level,
  ) => switch (level) {
    MangaSourceFeedbackLevel.success => Colors.green,
    MangaSourceFeedbackLevel.warning => Colors.orange,
    MangaSourceFeedbackLevel.error => colorScheme.error,
  };

  IconData _feedbackIcon(MangaSourceFeedbackLevel level) => switch (level) {
    MangaSourceFeedbackLevel.success => Icons.check_circle_outline,
    MangaSourceFeedbackLevel.warning => Icons.warning_amber,
    MangaSourceFeedbackLevel.error => Icons.error_outline,
  };
}

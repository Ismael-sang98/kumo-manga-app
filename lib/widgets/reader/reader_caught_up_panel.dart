import 'package:flutter/material.dart';
import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/manga_related_content.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/chapter_alert_activator.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/providers/taste_profile_builder.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:provider/provider.dart';

/// Fin du dernier chapitre disponible : alerte 1 tap (séries `RELEASING`)
/// puis rail « Dans la même veine » (recommandations AniList, connus exclus).
class ReaderCaughtUpPanel extends StatefulWidget {
  const ReaderCaughtUpPanel({
    super.key,
    required this.manga,
    this.alertActivator,
  });

  final AnilistManga manga;
  final ChapterAlertActivator? alertActivator;

  @override
  State<ReaderCaughtUpPanel> createState() => _ReaderCaughtUpPanelState();
}

class _ReaderCaughtUpPanelState extends State<ReaderCaughtUpPanel> {
  late final Future<MangaRelatedContent> _related;
  bool _activating = false;

  bool get _isReleasing => widget.manga.status == 'RELEASING';

  @override
  void initState() {
    super.initState();
    _related = context.read<AnilistProvider>().getMangaRelatedContent(
      widget.manga.id,
    );
  }

  ChapterAlertActivator get _activator =>
      widget.alertActivator ??
      ChapterAlertActivator(
        notifications: createPlatformLocalNotificationAdapter(),
        scheduler: createPlatformBackgroundSchedulerAdapter(),
      );

  Future<void> _activateAlert() async {
    if (_activating) return;
    setState(() => _activating = true);
    final outcome = await _activator.activate(
      library: context.read<LibraryProvider>(),
      settings: context.read<SettingsProvider>(),
      manga: widget.manga,
    );
    if (!mounted) return;
    setState(() => _activating = false);
    final message = switch (outcome) {
      ChapterAlertOutcome.enabled =>
        'Alerte activée : vous serez prévenu du prochain chapitre.',
      ChapterAlertOutcome.alreadyEnabled => 'L’alerte est déjà active.',
      ChapterAlertOutcome.permissionDenied =>
        'Autorisation de notifications refusée par le système.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _open(AnilistManga manga, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vous êtes à jour',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isReleasing
                    ? 'C’était le dernier chapitre sorti de ${widget.manga.bestTitle}.'
                    : 'Vous avez lu tous les chapitres disponibles de ${widget.manga.bestTitle}.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (_isReleasing) ...[
                const SizedBox(height: 20),
                _buildAlertButton(colorScheme),
              ],
            ],
          ),
        ),
        FutureBuilder<MangaRelatedContent>(
          future: _related,
          builder: (context, snapshot) {
            final similar = _similar(snapshot.data);
            if (similar.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 32),
              child: MangaHorizontalSection(
                title: 'Dans la même veine',
                mangas: similar,
                heroPrefix: 'reader_end_${widget.manga.id}',
                spacingAfterTitle: 12,
                onOpenManga: _open,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAlertButton(ColorScheme colorScheme) {
    final active = ChapterAlertActivator.isActive(
      context.watch<LibraryProvider>(),
      context.watch<SettingsProvider>(),
      widget.manga,
    );
    if (active) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.notifications_active_rounded),
        label: const Text('Alerte activée'),
      );
    }
    return FilledButton.icon(
      onPressed: _activating ? null : _activateAlert,
      icon: const Icon(Icons.notifications_none_rounded),
      label: const Text('Me prévenir du prochain chapitre'),
    );
  }

  List<AnilistManga> _similar(MangaRelatedContent? content) {
    if (content == null) return const <AnilistManga>[];
    final profile = buildTasteProfile(
      context.read<LibraryProvider>(),
      context.read<AnilistProvider>(),
    );
    return const RecommendationEngineService().excludeKnown(
      profile,
      content.recommendations
          .where((m) => m.id != widget.manga.id)
          .toList(growable: false),
      limit: 10,
    );
  }
}

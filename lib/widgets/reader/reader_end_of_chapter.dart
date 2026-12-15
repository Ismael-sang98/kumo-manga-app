import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/chapter_alert_activator.dart';
import 'package:manga_app/widgets/reader/reader_caught_up_panel.dart';

/// Dernière « page » du lecteur.
///
/// - Un chapitre suivant existe : enchaînement direct (*Chapitre suivant*).
/// - Dernier chapitre disponible : panneau « à jour » avec mangas similaires,
///   et pour une série `RELEASING` l'activation d'alerte en 1 tap.
class ReaderEndOfChapter extends StatelessWidget {
  const ReaderEndOfChapter({
    super.key,
    required this.manga,
    required this.hasNextChapter,
    required this.onNextChapter,
    this.alertActivator,
  });

  final AnilistManga manga;
  final bool hasNextChapter;
  final VoidCallback onNextChapter;
  final ChapterAlertActivator? alertActivator;

  @override
  Widget build(BuildContext context) {
    if (!hasNextChapter) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: ReaderCaughtUpPanel(
          manga: manga,
          alertActivator: alertActivator,
        ),
      );
    }
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Fin du chapitre',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Merci pour votre lecture.',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onNextChapter,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Chapitre suivant'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

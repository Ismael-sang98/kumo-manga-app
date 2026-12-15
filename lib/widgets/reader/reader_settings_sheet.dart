import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/widgets/reader/reading_direction_chips.dart';

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({super.key, this.manga});

  /// Manga lu : le choix de sens est alors mémorisé pour cette œuvre.
  final AnilistManga? manga;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          final mangaId = manga?.id;
          final current = manga;
          final direction = current == null
              ? settings.readingDirection
              : settings.directionFor(current);
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Paramètres de lecture',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),

                // Mode Immersif
                SwitchListTile(
                  title: const Text('Mode Immersif'),
                  subtitle: const Text('Cacher les barres système'),
                  value: settings.immersiveMode,
                  onChanged: (val) => settings.setImmersiveMode(val),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),

                // Direction de lecture
                Text(
                  'Direction de lecture',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ReadingDirectionChips(
                  selected: direction,
                  onSelected: (value) => mangaId == null
                      ? settings.setReadingDirection(value)
                      : settings.setMangaReadingDirection(mangaId, value),
                ),
                if (mangaId != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: settings.hasDirectionOverride(mangaId)
                          ? () => settings.clearMangaReadingDirection(mangaId)
                          : null,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.auto_mode_rounded, size: 18),
                      label: Text(
                        settings.hasDirectionOverride(mangaId)
                            ? 'Revenir au mode automatique'
                            : 'Mode automatique (selon le format)',
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Ajustement de l'image (désactivé en mode Webtoon)
                if (direction != ReadingDirection.webtoon) ...[
                  Text(
                    'Ajustement de l\'image',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Page entière'),
                        selected: settings.imageFit == ImageFitMode.contain,
                        onSelected: (val) {
                          if (val) settings.setImageFit(ImageFitMode.contain);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Largeur'),
                        selected: settings.imageFit == ImageFitMode.width,
                        onSelected: (val) {
                          if (val) settings.setImageFit(ImageFitMode.width);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Hauteur'),
                        selected: settings.imageFit == ImageFitMode.height,
                        onSelected: (val) {
                          if (val) settings.setImageFit(ImageFitMode.height);
                        },
                      ),
                    ],
                  ),
                ],

                // Espacement Webtoon
                if (direction == ReadingDirection.webtoon) ...[
                  Text(
                    'Espacement vertical : ${settings.webtoonSpacing.toInt()}px',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: settings.webtoonSpacing,
                    min: 0,
                    max: 48,
                    divisions: 12,
                    label: settings.webtoonSpacing.toInt().toString(),
                    onChanged: (val) => settings.setWebtoonSpacing(val),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

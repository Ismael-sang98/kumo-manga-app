import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/providers/settings_provider.dart';

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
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
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Droite à gauche (Manga)'),
                      selected:
                          settings.readingDirection == ReadingDirection.rtl,
                      onSelected: (val) {
                        if (val) {
                          settings.setReadingDirection(ReadingDirection.rtl);
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Gauche à droite (Comic)'),
                      selected:
                          settings.readingDirection == ReadingDirection.ltr,
                      onSelected: (val) {
                        if (val) {
                          settings.setReadingDirection(ReadingDirection.ltr);
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Vertical (Webtoon)'),
                      selected:
                          settings.readingDirection == ReadingDirection.webtoon,
                      onSelected: (val) {
                        if (val) {
                          settings.setReadingDirection(
                            ReadingDirection.webtoon,
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Ajustement de l'image (désactivé en mode Webtoon)
                if (settings.readingDirection != ReadingDirection.webtoon) ...[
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
                if (settings.readingDirection == ReadingDirection.webtoon) ...[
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

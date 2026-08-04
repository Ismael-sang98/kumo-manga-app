import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';


class ReaderHUD extends StatelessWidget {
  final bool visible;
  final AnilistManga manga;
  final MangaChapter chapter;
  final int currentPage;
  final int totalPages;
  final bool isWebtoonMode;
  final VoidCallback onBack;
  final VoidCallback? onPreviousChapter;
  final VoidCallback? onNextChapter;
  final VoidCallback onChaptersList;
  final VoidCallback onSettings;
  final VoidCallback? onRestartChapter;
  final ValueChanged<double>? onSliderChanged;
  final ValueChanged<double>? onSliderChangeEnd;

  const ReaderHUD({
    super.key,
    required this.visible,
    required this.manga,
    required this.chapter,
    required this.currentPage,
    required this.totalPages,
    required this.isWebtoonMode,
    required this.onBack,
    this.onPreviousChapter,
    this.onNextChapter,
    required this.onChaptersList,
    required this.onSettings,
    this.onRestartChapter,
    this.onSliderChanged,
    this.onSliderChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final displayTitle = manga.bestTitle;
    final displaySubtitle = chapter.title.isEmpty
        ? 'Chapitre ${chapter.id}'
        : 'Chapitre ${chapter.id} - ${chapter.title}';

    return Stack(
      children: [
        // Top Bar
        AnimatedPositioned(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          top: visible ? 0 : -100,
          left: 0,
          right: 0,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              bottom: 24,
              left: 8,
              right: 8,
            ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (displaySubtitle.isNotEmpty)
                          Text(
                            displaySubtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onRestartChapter != null)
                    IconButton(
                      icon: const Icon(Icons.restart_alt, color: Colors.white),
                      onPressed: onRestartChapter,
                      tooltip: 'Recommencer ce chapitre',
                    ),
                  AnilistFollowButton(
                    manga: manga,
                    style: AnilistFollowButtonStyle.compact,
                  ),
                ],
              ),
            ),
          ),

        // Bottom Bar
        AnimatedPositioned(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          bottom: visible ? 0 : -150,
          left: 0,
          right: 0,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
            padding: EdgeInsets.only(
              top: 32,
              bottom: MediaQuery.of(context).padding.bottom + 12,
              left: 16,
              right: 16,
            ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Slider
                  Row(
                    children: [
                      Text(
                        '$currentPage',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 3,
                            activeTrackColor: colorScheme.primary,
                            inactiveTrackColor: Colors.white24,
                            thumbColor: colorScheme.primary,
                            overlayColor: colorScheme.primary.withValues(
                              alpha: 0.2,
                            ),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                          ),
                          child: Slider(
                            value: currentPage.toDouble().clamp(
                              1.0,
                              totalPages == 0 ? 1.0 : totalPages.toDouble(),
                            ),
                            min: 1,
                            max: totalPages == 0 ? 1.0 : totalPages.toDouble(),
                            onChanged: onSliderChanged,
                            onChangeEnd: onSliderChangeEnd,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$totalPages',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildAction(Icons.settings, 'Paramètres', onSettings),
                      _buildAction(
                        Icons.skip_previous,
                        'Précédent',
                        onPreviousChapter,
                      ),
                      _buildAction(
                        Icons.format_list_bulleted,
                        'Chapitres',
                        onChaptersList,
                      ),
                      _buildAction(Icons.skip_next, 'Suivant', onNextChapter),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAction(IconData icon, String label, VoidCallback? onTap) {
    final disabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: disabled ? Colors.white30 : Colors.white),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: disabled ? Colors.white30 : Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

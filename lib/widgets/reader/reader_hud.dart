import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/reader_settings.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:manga_app/widgets/reader/reader_hud_bar.dart';
import 'package:manga_app/widgets/reader/reader_hud_controls.dart';

/// HUD du lecteur (ADR-0004) : barres en fondu + glissement (aucun relayout
/// pendant l'animation), inertes et exclues de TalkBack une fois masquées.
class ReaderHUD extends StatelessWidget {
  final bool visible;
  final AnilistManga manga;
  final MangaChapter chapter;
  final int currentPage;
  final int totalPages;
  final ReadingDirection direction;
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
    required this.direction,
    required this.onBack,
    this.onPreviousChapter,
    this.onNextChapter,
    required this.onChaptersList,
    required this.onSettings,
    this.onRestartChapter,
    this.onSliderChanged,
    this.onSliderChangeEnd,
  });

  static const Duration duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ReaderHudBar(
            visible: visible,
            hiddenOffset: const Offset(0, -1),
            fromTop: true,
            padding: EdgeInsets.fromLTRB(4, padding.top + 4, 4, 28),
            child: _topRow(),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ReaderHudBar(
            visible: visible,
            hiddenOffset: const Offset(0, 1),
            fromTop: false,
            padding: EdgeInsets.fromLTRB(12, 36, 12, padding.bottom + 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ReaderPageSlider(
                  currentPage: currentPage,
                  totalPages: totalPages,
                  onChanged: onSliderChanged,
                  onChangeEnd: onSliderChangeEnd,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ReaderHudAction(
                      icon: Icons.tune_rounded,
                      label: 'Réglages',
                      tooltip: 'Réglages de lecture',
                      onTap: onSettings,
                    ),
                    ReaderHudAction(
                      icon: Icons.skip_previous_rounded,
                      label: 'Précédent',
                      tooltip: 'Chapitre précédent',
                      onTap: onPreviousChapter,
                    ),
                    ReaderHudAction(
                      icon: Icons.format_list_bulleted_rounded,
                      label: 'Chapitres',
                      tooltip: 'Liste des chapitres',
                      onTap: onChaptersList,
                    ),
                    ReaderHudAction(
                      icon: Icons.skip_next_rounded,
                      label: 'Suivant',
                      tooltip: 'Chapitre suivant',
                      onTap: onNextChapter,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _topRow() {
    final subtitle = chapter.title.isEmpty
        ? 'Chapitre ${chapter.id}'
        : chapter.title;
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          tooltip: 'Retour',
          onPressed: onBack,
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                manga.bestTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ReaderModeBadge(direction: direction),
                ],
              ),
            ],
          ),
        ),
        if (onRestartChapter != null)
          IconButton(
            icon: const Icon(Icons.restart_alt_rounded, color: Colors.white),
            onPressed: onRestartChapter,
            tooltip: 'Recommencer ce chapitre',
          ),
        AnilistFollowButton(
          manga: manga,
          style: AnilistFollowButtonStyle.compact,
        ),
      ],
    );
  }
}

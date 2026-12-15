import 'package:flutter/material.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/utils/chapter_display.dart';

/// Repère discret quand le HUD est masqué (ADR-0004, A1) : barre `2 dp` en
/// bas + pastille « 12 / 45 » en bas à droite.
class ReaderProgressIndicator extends StatelessWidget {
  const ReaderProgressIndicator({
    super.key,
    required this.visible,
    required this.currentPage,
    required this.totalPages,
  });

  final bool visible;
  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    final show = visible && totalPages > 0;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final fraction = totalPages == 0
        ? 0.0
        : (currentPage / totalPages).clamp(0.0, 1.0);
    final primary = Theme.of(context).colorScheme.primary;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return IgnorePointer(
      child: AnimatedOpacity(
        key: const ValueKey('reader-progress-indicator'),
        opacity: show ? 1 : 0,
        duration: duration,
        child: Semantics(
          label: show ? 'Page $currentPage sur $totalPages' : null,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 12, 8 + bottom),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          '$currentPage / $totalPages',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 2,
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      widthFactor: fraction,
                      heightFactor: 1,
                      child: ColoredBox(color: primary.withValues(alpha: 0.8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille d'introduction du chapitre (`1,6 s`), qui rappelle le geste pour
/// afficher les commandes. Remplace le message répété à chaque ouverture.
class ReaderChapterIntro extends StatelessWidget {
  const ReaderChapterIntro({
    super.key,
    required this.visible,
    required this.chapter,
  });

  static const Duration displayDuration = Duration(milliseconds: 1600);

  final bool visible;
  final MangaChapter chapter;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final title = chapterCleanTitle(chapter);
    final textTheme = Theme.of(context).textTheme;

    return IgnorePointer(
      child: Center(
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, 0.25),
          duration: duration,
          curve: const Cubic(0.16, 1, 0.3, 1),
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: duration,
            curve: Curves.easeOut,
            child: Container(
              key: const ValueKey('reader-chapter-intro'),
              constraints: const BoxConstraints(maxWidth: 320),
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              decoration: BoxDecoration(
                color: const Color(0xD9101014),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Chapitre ${chapter.id}',
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.touch_app_outlined,
                        size: 14,
                        color: Colors.white54,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Touchez le centre pour les commandes',
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

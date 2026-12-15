import 'package:flutter/material.dart';
import 'package:manga_app/domain/services/reading_resume_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/widgets/home/continue_reading_card.dart';
import 'package:manga_app/widgets/home/home_section_header.dart';
import 'package:provider/provider.dart';

/// Rail *Continuer la lecture* de l'Accueil avec **Reprise 1-clic**.
class ContinueReadingCarousel extends StatelessWidget {
  const ContinueReadingCarousel({
    super.key,
    required this.onOpenManga,
    required this.onResume,
    this.resumingMangaId,
  });

  final void Function(AnilistManga manga, String heroTag) onOpenManga;
  final ValueChanged<AnilistManga> onResume;

  /// Manga dont la reprise est en cours de résolution (indicateur bouton).
  final int? resumingMangaId;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final recents = library.recentlyReadMangas;
    if (recents.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(title: 'Continuer la lecture'),
        SizedBox(
          height: 148,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: recents.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final manga = recents[index];
              final progress = library.getReadingProgress(manga.id.toString());
              final latestKnown = library.latestKnownChapterNumber(manga.id);
              final heroTag = 'recent_${manga.id}';
              return ContinueReadingCard(
                key: ValueKey<int>(manga.id),
                manga: manga,
                heroTag: heroTag,
                chapterLabel: library.getLastReadChapterLabel(
                  manga.id.toString(),
                ),
                pageIndex: progress?.pageIndex ?? 1,
                progress: seriesProgress(
                  lastReadChapterId: progress?.chapterId,
                  chapterProgress: progress?.chapterProgress ?? 0,
                  totalChapters: manga.chapters,
                  latestKnownNumber: latestKnown,
                ),
                newChapters: newChapterCount(
                  lastReadChapterId: progress?.chapterId,
                  latestKnownNumber: latestKnown,
                ),
                isResuming: resumingMangaId == manga.id,
                onOpenDetails: () => onOpenManga(manga, heroTag),
                onResume: () => onResume(manga),
              );
            },
          ),
        ),
      ],
    );
  }
}

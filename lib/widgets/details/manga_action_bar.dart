import 'package:flutter/material.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:provider/provider.dart';

class MangaActionBar extends StatelessWidget {
  const MangaActionBar({
    super.key,
    required this.manga,
    required this.chapters,
    required this.onOpenReader,
  });

  final AnilistManga manga;
  final List<MangaChapter>? chapters;
  final ValueChanged<MangaChapter> onOpenReader;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mangaId = manga.id.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnilistFollowButton(manga: manga),
          const SizedBox(height: 12),
          Consumer<LibraryProvider>(
            builder: (context, library, _) {
              final lastReadChapter = chapters == null
                  ? null
                  : library.resolveLastReadChapter(mangaId, chapters!);
              final hasReadHistory = lastReadChapter != null;

              return ElevatedButton.icon(
                onPressed: chapters != null && chapters!.isNotEmpty
                    ? () {
                        final chapterToRead = lastReadChapter ?? chapters!.last;
                        onOpenReader(chapterToRead);
                      }
                    : null,
                icon: Icon(hasReadHistory ? Icons.play_arrow : Icons.menu_book),
                label: Text(hasReadHistory ? 'Reprendre' : 'Premier Chapitre'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

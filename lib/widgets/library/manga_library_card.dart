import 'package:flutter/material.dart';
import 'package:manga_app/models/library_entry.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/widgets/app_manga_card.dart';

class MangaLibraryCard extends StatelessWidget {
  final LibraryEntry entry;
  final VoidCallback? onLongPress;
  final bool showAnilistBadge;

  const MangaLibraryCard({
    super.key,
    required this.entry,
    this.onLongPress,
    this.showAnilistBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final manga = entry.manga;

    return AppMangaCard(
      manga: manga,
      heroTag: 'library_${manga.id}',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (context) => MangaDetailsScreen(
              anilistManga: manga,
              heroTag: 'library_${manga.id}',
            ),
            settings: RouteSettings(name: '/library/manga/${manga.id}'),
          ),
        );
      },
      onLongPress: onLongPress,
      progressLabel: entry.localProgressLabel,
      isFavorite: entry.isLocalFavorite,
      isDownloaded: entry.hasDownloads,
      isAnilistFollowed: showAnilistBadge ? entry.isAnilistFollowed : false,
    );
  }
}

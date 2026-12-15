import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/home_suggestions_provider.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:provider/provider.dart';

/// Rails *Recommandé pour toi* et *Parce que tu lis [Titre]* (masqués vides).
class HomeSuggestionRails extends StatelessWidget {
  const HomeSuggestionRails({super.key, required this.onOpenManga});

  final void Function(AnilistManga manga, String heroTag) onOpenManga;

  @override
  Widget build(BuildContext context) {
    final suggestions = context.watch<HomeSuggestionsProvider>();
    final seed = suggestions.seed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (suggestions.forYou.isNotEmpty) ...[
          MangaHorizontalSection(
            title: 'Recommandé pour toi',
            mangas: suggestions.forYou,
            heroPrefix: 'foryou',
            spacingAfterTitle: 12,
            onOpenManga: onOpenManga,
          ),
          const SizedBox(height: 28),
        ],
        if (seed != null && suggestions.becauseYouRead.isNotEmpty) ...[
          MangaHorizontalSection(
            title: 'Parce que tu lis ${seed.bestTitle}',
            mangas: suggestions.becauseYouRead,
            heroPrefix: 'because_${seed.id}',
            spacingAfterTitle: 12,
            onOpenManga: onOpenManga,
          ),
          const SizedBox(height: 28),
        ],
      ],
    );
  }
}

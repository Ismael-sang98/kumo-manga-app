import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/manga_related_content.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/taste_profile_builder.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/widgets/details/related_works_rail.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:provider/provider.dart';

/// Bas de fiche : *Si vous aimez ce titre* (`recommendations`, mangas connus
/// exclus) et *Œuvres liées* (`relations` : suites, préquelles, spin-offs).
/// Section non critique : masquée hors-ligne ou en cas d'erreur.
class MangaRelatedSection extends StatefulWidget {
  const MangaRelatedSection({super.key, required this.manga});

  final AnilistManga manga;

  @override
  State<MangaRelatedSection> createState() => _MangaRelatedSectionState();
}

class _MangaRelatedSectionState extends State<MangaRelatedSection> {
  late Future<MangaRelatedContent> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AnilistProvider>().getMangaRelatedContent(
      widget.manga.id,
    );
  }

  void _open(AnilistManga manga, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MangaRelatedContent>(
      future: _future,
      builder: (context, snapshot) {
        final content = snapshot.data;
        if (content == null || content.isEmpty) {
          return const SizedBox.shrink();
        }
        final profile = buildTasteProfile(
          context.read<LibraryProvider>(),
          context.read<AnilistProvider>(),
        );
        final similar = const RecommendationEngineService().excludeKnown(
          profile,
          content.recommendations
              .where((m) => m.id != widget.manga.id)
              .toList(growable: false),
          limit: 10,
        );
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (similar.isNotEmpty)
                MangaHorizontalSection(
                  title: 'Si vous aimez ce titre',
                  mangas: similar,
                  heroPrefix: 'similar_${widget.manga.id}',
                  spacingAfterTitle: 12,
                  onOpenManga: _open,
                ),
              if (content.relations.isNotEmpty) ...[
                const SizedBox(height: 28),
                RelatedWorksRail(
                  relations: content.relations,
                  heroPrefix: 'related_${widget.manga.id}',
                  onOpenManga: _open,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

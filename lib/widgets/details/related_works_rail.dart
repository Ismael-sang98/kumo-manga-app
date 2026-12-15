import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/manga_related_content.dart';
import 'package:manga_app/widgets/app_manga_card.dart';
import 'package:manga_app/widgets/home/home_section_header.dart';

/// Rail *Œuvres liées* : chaque carte porte son type de relation en français.
class RelatedWorksRail extends StatelessWidget {
  const RelatedWorksRail({
    super.key,
    required this.relations,
    required this.heroPrefix,
    required this.onOpenManga,
  });

  final List<MangaRelation> relations;
  final String heroPrefix;
  final void Function(AnilistManga manga, String heroTag) onOpenManga;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(title: 'Œuvres liées'),
        SizedBox(
          height: 240,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: relations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final relation = relations[index];
              final heroTag = '${heroPrefix}_${relation.manga.id}';
              return SizedBox(
                width: 120,
                child: AppMangaCard(
                  manga: relation.manga,
                  heroTag: heroTag,
                  onTap: () => onOpenManga(relation.manga, heroTag),
                  topRightWidget: Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        child: Text(
                          relation.label,
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

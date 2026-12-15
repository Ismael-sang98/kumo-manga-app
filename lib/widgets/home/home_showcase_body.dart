import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/home_showcase_provider.dart';
import 'package:manga_app/screens/manga_list_screen.dart';
import 'package:manga_app/widgets/explore/manga_horizontal_section.dart';
import 'package:manga_app/widgets/explore/offline_state_card.dart';
import 'package:manga_app/widgets/home/continue_reading_carousel.dart';
import 'package:manga_app/widgets/home/hero_spotlight_carousel.dart';
import 'package:manga_app/widgets/home/home_section_header.dart';
import 'package:manga_app/widgets/home/home_skeleton.dart';
import 'package:manga_app/widgets/home/home_suggestion_rails.dart';
import 'package:manga_app/widgets/home/top_ten_numbered_carousel.dart';
import 'package:provider/provider.dart';

/// Contenu défilant de l'Accueil, dans l'ordre de `03_APPFLOW.md` (`S-02A`).
class HomeShowcaseBody extends StatelessWidget {
  const HomeShowcaseBody({
    super.key,
    required this.onOpenManga,
    required this.onResume,
    this.resumingMangaId,
  });

  final void Function(AnilistManga manga, String heroTag) onOpenManga;
  final ValueChanged<AnilistManga> onResume;
  final int? resumingMangaId;

  static const _rails = <(ShowcaseFeed, String)>[
    (ShowcaseFeed.releasingPopular, 'En cours de diffusion'),
    (ShowcaseFeed.releasingNew, 'Nouvelles séries en cours'),
    (ShowcaseFeed.topRated, 'Les mieux notés'),
  ];

  void _seeMore(BuildContext context, ShowcaseFeed feed, String title) {
    final showcase = context.read<HomeShowcaseProvider>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MangaListScreen(
          title: title,
          fetchPage: (page) => showcase.fetchPage(feed, page),
          initialMangas: showcase.feed(feed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showcase = context.watch<HomeShowcaseProvider>();
    final continueReading = ContinueReadingCarousel(
      onOpenManga: onOpenManga,
      onResume: onResume,
      resumingMangaId: resumingMangaId,
    );

    if (!showcase.hasContent) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          continueReading,
          const SizedBox(height: 28),
          if (showcase.errorMessage != null)
            OfflineStateCard(
              onRetry: showcase.load,
              errorMessage: showcase.errorMessage,
              compact: true,
            )
          else
            const HomeSkeleton(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ScopeTransition(
          scopeKey: showcase.displayedScope,
          isLoading: showcase.isLoading,
          child: HeroSpotlightCarousel(
            mangas: showcase.spotlight,
            onOpenManga: onOpenManga,
          ),
        ),
        const SizedBox(height: 28),
        continueReading,
        const SizedBox(height: 28),
        HomeSuggestionRails(onOpenManga: onOpenManga),
        _ScopeTransition(
          scopeKey: showcase.displayedScope,
          isLoading: showcase.isLoading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeSectionHeader(title: 'Top 10 du moment'),
              TopTenNumberedCarousel(
                mangas: showcase.topTen,
                onOpenManga: onOpenManga,
              ),
              for (final (feed, title) in _rails)
                if (showcase.feed(feed).isNotEmpty) ...[
                  const SizedBox(height: 28),
                  MangaHorizontalSection(
                    title: title,
                    mangas: showcase.feed(feed),
                    heroPrefix: 'home_${feed.name}',
                    spacingAfterTitle: 12,
                    onOpenManga: onOpenManga,
                    onSeeMore: () => _seeMore(context, feed, title),
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Fondu croisé lors d'un changement de portée ; contenu atténué pendant le
/// rechargement. Instantané si les animations système sont réduites.
class _ScopeTransition extends StatelessWidget {
  const _ScopeTransition({
    required this.scopeKey,
    required this.isLoading,
    required this.child,
  });

  final HomeScope scopeKey;
  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return AnimatedOpacity(
      opacity: isLoading ? 0.45 : 1,
      duration: duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: KeyedSubtree(key: ValueKey<HomeScope>(scopeKey), child: child),
      ),
    );
  }
}

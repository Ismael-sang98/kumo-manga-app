import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/home_showcase_provider.dart';
import 'package:manga_app/widgets/home/home_navigation.dart';
import 'package:manga_app/widgets/home/home_scope_pills_bar.dart';
import 'package:manga_app/widgets/home/home_showcase_body.dart';
import 'package:manga_app/widgets/shared/profile_avatar_button.dart';
import 'package:provider/provider.dart';

/// Onglet *Accueil* (`S-02A`) : vitrine éditoriale (pilules de portée, Hero
/// *À la une*, Reprise 1-clic, Top 10 et rails *En cours*).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.showcaseFetcher});

  /// Source des flux vitrine ; par défaut `AnilistProvider.getShowcaseFeed`.
  final ShowcaseFetcher? showcaseFetcher;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeShowcaseProvider _showcase;
  int? _resumingMangaId;

  @override
  void initState() {
    super.initState();
    final anilist = context.read<AnilistProvider>();
    _showcase = HomeShowcaseProvider(
      fetcher:
          widget.showcaseFetcher ??
          (feed, scope, page) =>
              anilist.getShowcaseFeed(feed, scope: scope, page: page),
    );
    _showcase.load();
  }

  @override
  void dispose() {
    _showcase.dispose();
    super.dispose();
  }

  void _openDetails(AnilistManga manga, String heroTag) =>
      HomeNavigation.openDetails(context, manga, heroTag);

  Future<void> _resume(AnilistManga manga) async {
    if (_resumingMangaId != null) return;
    setState(() => _resumingMangaId = manga.id);
    try {
      await HomeNavigation.resume(context, manga);
    } finally {
      if (mounted) setState(() => _resumingMangaId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeShowcaseProvider>.value(
      value: _showcase,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _showcase.load,
          child: CustomScrollView(
            slivers: [
              const SliverAppBar(
                floating: true,
                snap: true,
                centerTitle: false,
                title: Text('Kumo'),
                actions: [ProfileAvatarButton(), SizedBox(width: 8)],
              ),
              SliverToBoxAdapter(
                child: Selector<HomeShowcaseProvider, Object>(
                  selector: (_, showcase) => showcase.scope,
                  builder: (context, _, _) => HomeScopePillsBar(
                    selected: _showcase.scope,
                    onSelected: _showcase.selectScope,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(
                child: HomeShowcaseBody(
                  onOpenManga: _openDetails,
                  onResume: _resume,
                  resumingMangaId: _resumingMangaId,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 112)),
            ],
          ),
        ),
      ),
    );
  }
}

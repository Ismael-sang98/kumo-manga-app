import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/anilist_suggestion_source.dart';
import 'package:manga_app/providers/home_showcase_provider.dart';
import 'package:manga_app/providers/home_suggestions_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/taste_profile_builder.dart';
import 'package:manga_app/widgets/home/home_navigation.dart';
import 'package:manga_app/widgets/home/home_scope_pills_bar.dart';
import 'package:manga_app/widgets/home/home_showcase_body.dart';
import 'package:manga_app/widgets/shared/profile_avatar_button.dart';
import 'package:provider/provider.dart';

/// Onglet *Accueil* (`S-02A`) : vitrine éditoriale (pilules de portée, Hero
/// *À la une*, Reprise 1-clic, Top 10 et rails *En cours*).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.showcaseFetcher, this.suggestionSource});

  /// Source des flux vitrine ; par défaut `AnilistProvider.getShowcaseFeed`.
  final ShowcaseFetcher? showcaseFetcher;

  /// Source des suggestions ; par défaut `AnilistSuggestionSource`.
  final SuggestionSource? suggestionSource;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeShowcaseProvider _showcase;
  late final HomeSuggestionsProvider _suggestions;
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
    _suggestions = HomeSuggestionsProvider(
      source: widget.suggestionSource ?? AnilistSuggestionSource(anilist),
    );
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    final library = context.read<LibraryProvider>();
    final anilist = context.read<AnilistProvider>();
    await library.initialized;
    if (!mounted) return;
    await _suggestions.load(buildTasteProfile(library, anilist));
  }

  Future<void> _refresh() =>
      Future.wait<void>([_showcase.load(), _loadSuggestions()]);

  @override
  void dispose() {
    _showcase.dispose();
    _suggestions.dispose();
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeShowcaseProvider>.value(value: _showcase),
        ChangeNotifierProvider<HomeSuggestionsProvider>.value(
          value: _suggestions,
        ),
      ],
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refresh,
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

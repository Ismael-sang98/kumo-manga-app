import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/screens/reader_screen.dart';
import 'package:manga_app/widgets/anilist_follow_button.dart';
import 'package:manga_app/widgets/details/source_candidate_picker_sheet.dart';
import 'package:manga_app/widgets/details/source_language_bar.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/utils/chapter_sort.dart';
import 'package:manga_app/theme/app_theme.dart';

class MangaDetailsScreen extends StatefulWidget {
  final AnilistManga anilistManga;
  final String? heroTag;

  const MangaDetailsScreen({
    super.key,
    required this.anilistManga,
    this.heroTag,
  });

  @override
  State<MangaDetailsScreen> createState() => _MangaDetailsScreenState();
}

class _MangaDetailsScreenState extends State<MangaDetailsScreen> {
  List<MangaChapter>? _chapters;
  bool _isLoadingSource = true;
  String? _sourceErrorMessage;
  bool _isSynopsisExpanded = false;
  MangaSourceProvider? _sourceProvider;
  int _sourceGeneration = -1;
  bool _sourceRefreshScheduled = false;
  bool _localChaptersLoaded = false;
  String? _sourceWarningMessage;
  bool _showManualSearchFallback = false;
  SourceMatchResult? _matchResult;
  String _activeSourceId = KumoDatabase.animeSamaSourceId;
  MangaLanguage _selectedLanguage = MangaLanguage.vf;
  bool _hasUserLanguageOverride = false;
  String? _preferredSourceOverride;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sourceProvider = context.read<MangaSourceProvider>();
    if (_sourceProvider == sourceProvider) {
      return;
    }

    _sourceProvider?.removeListener(_handleSourceChanged);
    _sourceProvider = sourceProvider..addListener(_handleSourceChanged);
    sourceProvider.initialized.then((_) => _handleSourceChanged());
    _handleSourceChanged();
    _loadLocalChapters();
  }

  Future<void> _loadLocalChapters() async {
    if (_localChaptersLoaded) return;
    _localChaptersLoaded = true;
    final library = context.read<LibraryProvider>();
    await library.initialized;
    if (!mounted) return;
    final chapters = library.downloadedChaptersFor(
      widget.anilistManga.id.toString(),
    );
    if (chapters.isEmpty) return;
    setState(() {
      _chapters = chapters;
      _isLoadingSource = false;
      _sourceWarningMessage =
          'Chapitres téléchargés disponibles hors connexion.';
    });
  }

  void _handleSourceChanged() {
    final sourceProvider = _sourceProvider;
    if (!mounted ||
        sourceProvider == null ||
        !sourceProvider.isInitialized ||
        sourceProvider.serviceGeneration == _sourceGeneration) {
      return;
    }
    _sourceGeneration = sourceProvider.serviceGeneration;
    if (_sourceRefreshScheduled) return;
    _sourceRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sourceRefreshScheduled = false;
      if (mounted) _fetchReadingSource();
    });
  }

  @override
  void dispose() {
    _sourceProvider?.removeListener(_handleSourceChanged);
    super.dispose();
  }

  Future<void> _fetchReadingSource() async {
    if (kIsWeb) {
      setState(() {
        _sourceErrorMessage =
            'La lecture depuis la source externe est disponible dans l’application native.';
        _isLoadingSource = false;
      });
      return;
    }

    if (!mounted) return;
    if (mounted) {
      setState(() {
        _isLoadingSource = true;
        _sourceErrorMessage = null;
        if (_chapters == null || _chapters!.isEmpty) _chapters = null;
      });
    }

    final library = Provider.of<LibraryProvider>(context, listen: false);
    final manualAssoc = library.getManualLink(
      widget.anilistManga.id.toString(),
    );

    final sourceProvider =
        _sourceProvider ?? context.read<MangaSourceProvider>();
    await sourceProvider.initialized;
    if (!mounted) return;
    if (!_hasUserLanguageOverride) {
      _selectedLanguage = sourceProvider.preferredLanguage;
    }
    final requestedGeneration = sourceProvider.serviceGeneration;

    if (sourceProvider.enabledConnectors.isEmpty) {
      setState(() {
        _sourceErrorMessage = 'Source manga non configurée ou indisponible.';
        _isLoadingSource = false;
        _showManualSearchFallback = false;
      });
      return;
    }

    try {
      final result = await sourceProvider.resolveManga(
        manga: widget.anilistManga,
        language: _selectedLanguage,
        savedAssociation: manualAssoc,
        preferredSourceId: _preferredSourceOverride,
      );
      if (!mounted || sourceProvider.serviceGeneration != requestedGeneration) {
        return;
      }

      if (result.isAutoResolved && result.chapters.isNotEmpty) {
        await library.registerDownloadedMetadata(
          widget.anilistManga,
          result.chapters,
        );
        if (!mounted ||
            sourceProvider.serviceGeneration != requestedGeneration) {
          return;
        }
        setState(() {
          _matchResult = result;
          _activeSourceId =
              result.activeSourceId ?? sourceProvider.primarySourceId;
          _chapters = result.chapters;
          _sourceErrorMessage = null;
          _sourceWarningMessage = null;
          _isLoadingSource = false;
          _showManualSearchFallback = false;
        });
        return;
      }

      if (result.confidence == MatchConfidenceTier.ambiguous &&
          result.candidates.isNotEmpty) {
        setState(() {
          _matchResult = result;
          _activeSourceId =
              result.activeSourceId ?? sourceProvider.primarySourceId;
          _sourceErrorMessage = null;
          _sourceWarningMessage = _chapters?.isNotEmpty == true
              ? 'Mode hors ligne : seuls les chapitres téléchargés sont affichés.'
              : null;
          _showManualSearchFallback = true;
          _isLoadingSource = false;
        });
        return;
      }

      setState(() {
        _matchResult = result;
        _activeSourceId =
            result.activeSourceId ?? sourceProvider.primarySourceId;
        if (_chapters?.isNotEmpty == true) {
          _sourceWarningMessage =
              'Mode hors ligne : seuls les chapitres téléchargés sont affichés.';
          _sourceErrorMessage = null;
          _showManualSearchFallback = false;
        } else {
          _sourceErrorMessage =
              'Chapitres introuvables\n\nLa correspondance avec la source n’a pas été trouvée.';
          _showManualSearchFallback = true;
        }
        _isLoadingSource = false;
      });
    } catch (error) {
      if (!mounted || sourceProvider.serviceGeneration != requestedGeneration) {
        return;
      }
      setState(() {
        final detail = error is MangaProviderException
            ? ' ${error.message}'
            : '';
        final message =
            'Source indisponible pour : ${widget.anilistManga.bestTitle}.$detail';
        if (_chapters?.isNotEmpty == true) {
          _sourceWarningMessage =
              'Mode hors ligne : seuls les chapitres téléchargés sont affichés.';
          _sourceErrorMessage = null;
          _showManualSearchFallback = false;
        } else {
          _sourceErrorMessage = message;
          _showManualSearchFallback = false;
        }
        _isLoadingSource = false;
      });
    }
  }

  Future<void> _selectCandidateAndSave(SourceMangaCandidate candidate) async {
    final library = context.read<LibraryProvider>();
    final sourceProvider = context.read<MangaSourceProvider>();
    final association = ManualAssociation(
      title: candidate.title,
      cataloguePath: candidate.sourceId == KumoDatabase.mangadexSourceId
          ? candidate.id
          : candidate.catalogueUrl.path,
      readerPath: candidate.readerUrl.path,
      language: candidate.language == MangaLanguage.vf ? 'vf' : 'va',
      sourceId: candidate.sourceId,
      isUserConfirmed: true,
      matchScore: 1.0,
    );
    await library.saveDetailedManualLink(
      widget.anilistManga.id.toString(),
      association,
    );
    await sourceProvider.saveAssociation(
      widget.anilistManga.id,
      association,
      manga: widget.anilistManga,
    );
    if (!mounted) return;
    setState(() {
      _activeSourceId = candidate.sourceId;
      _preferredSourceOverride = candidate.sourceId;
      _selectedLanguage = candidate.language;
      _hasUserLanguageOverride = true;
    });
    await _fetchReadingSource();
  }

  void _openCandidatePicker() {
    final candidates =
        _matchResult?.candidates ?? const <ScoredMangaCandidate>[];
    if (candidates.isEmpty) {
      _showManualSearchDialog();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SourceCandidatePickerSheet(
        mangaTitle: widget.anilistManga.bestTitle,
        candidates: candidates,
        onCandidateSelected: (candidate) {
          Navigator.pop(sheetContext);
          _selectCandidateAndSave(candidate);
        },
        onManualSearch: () {
          Navigator.pop(sheetContext);
          _showManualSearchDialog();
        },
      ),
    );
  }

  Future<void> _showManualSearchDialog() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return _ManualSearchSheet(
          anilistManga: widget.anilistManga,
          onAssociationCreated: _fetchReadingSource,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // We use Anilist ID for favorites to maintain consistency with Anilist UI
    final mangaIdStr = widget.anilistManga.id.toString();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Consumer<LibraryProvider>(
            builder: (context, library, child) {
              final isFavorite = library.isFavorite(mangaIdStr);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer.withValues(
                          alpha: 0.5,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? colorScheme.primary : Colors.white,
                      ),
                    ),
                    onPressed: () {
                      library.toggleFavorite(widget.anilistManga);
                    },
                  ),
                  PopupMenuButton<String>(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer.withValues(
                          alpha: 0.5,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.more_vert, color: Colors.white),
                    ),
                    onSelected: (value) async {
                      if (_chapters == null) return;
                      if (value == 'download_all') {
                        for (final chapter in _chapters!) {
                          if (!library.isChapterDownloaded(
                            mangaIdStr,
                            chapter,
                          )) {
                            await library.downloadChapter(
                              manga: widget.anilistManga,
                              chapter: chapter,
                            );
                          }
                        }
                      } else if (value == 'delete_all') {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Tout supprimer ?'),
                            content: const Text(
                              'Voulez-vous supprimer tous les chapitres téléchargés de ce manga ?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Annuler'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Supprimer'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          final downloaded = library.downloadedChaptersFor(
                            mangaIdStr,
                          );
                          for (final chapter in downloaded) {
                            await library.deleteDownloadedChapter(
                              mangaIdStr,
                              chapter,
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'download_all',
                        child: Text('Télécharger tous les chapitres'),
                      ),
                      const PopupMenuItem(
                        value: 'delete_all',
                        child: Text('Supprimer tous les téléchargements'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(colorScheme),
                const SizedBox(height: 24),
                _buildInfoSection(colorScheme),
                const SizedBox(height: 24),
                _buildActions(colorScheme, mangaIdStr),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Chapitres',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _buildChaptersList(colorScheme, mangaIdStr),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  Widget _buildHeroSection(ColorScheme colorScheme) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final bgImageUrl = widget.anilistManga.bannerUrl.isNotEmpty
        ? widget.anilistManga.bannerUrl
        : widget.anilistManga.coverUrl;

    return Stack(
      children: [
        // Blurred Background
        SizedBox(
          height: 300,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: themeExt?.blurLight ?? 8.0,
                    sigmaY: themeExt?.blurLight ?? 8.0,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: bgImageUrl,
                    fit: BoxFit.cover,
                    memCacheWidth:
                        400, // Background is blurred, we don't need high res
                  ),
                ),
              ),
              Container(color: Colors.black.withValues(alpha: 0.3)),
            ],
          ),
        ),
        // Gradient overlay for smooth transition
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  colorScheme.surface.withValues(alpha: 0.5),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
          ),
        ),
        // Cover and Title positioned to overlap banner
        Positioned(
          bottom: 0,
          left: 20,
          right: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Hero(
                  tag:
                      widget.heroTag ??
                      'details_cover_${widget.anilistManga.id}',
                  child: CachedNetworkImage(
                    imageUrl: widget.anilistManga.coverUrl,
                    width: 120,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.anilistManga.averageScore != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: 14,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.anilistManga.averageScore}%',
                              style: TextStyle(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      widget.anilistManga.titleRomaji,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Genres
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.anilistManga.genres.take(4).map((genre) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  genre,
                  style: TextStyle(color: colorScheme.onSurface, fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Metadata row: format | status | year | chapters
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (widget.anilistManga.formatLabel.isNotEmpty)
                _buildMetaBadge(
                  widget.anilistManga.formatLabel,
                  colorScheme.primary.withValues(alpha: 0.15),
                  colorScheme.primary,
                ),
              if (widget.anilistManga.statusLabel.isNotEmpty)
                _buildMetaBadge(
                  widget.anilistManga.statusLabel,
                  _statusColor.withValues(alpha: 0.15),
                  _statusColor,
                ),
              if (widget.anilistManga.startYear != null)
                _buildMetaBadge(
                  'Debut ${widget.anilistManga.startYear}',
                  colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  colorScheme.onSurfaceVariant,
                ),
              if (widget.anilistManga.chapters != null)
                _buildMetaBadge(
                  '${widget.anilistManga.chapters} ch.',
                  colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  colorScheme.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 24),
          // Synopsis
          GestureDetector(
            onTap: () =>
                setState(() => _isSynopsisExpanded = !_isSynopsisExpanded),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 250),
                  crossFadeState: _isSynopsisExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Text(
                    widget.anilistManga.description,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondChild: Text(
                    widget.anilistManga.description,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      _isSynopsisExpanded ? 'Voir moins' : 'Lire plus',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      _isSynopsisExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: colorScheme.primary,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(ColorScheme colorScheme, String mangaId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnilistFollowButton(manga: widget.anilistManga),
          const SizedBox(height: 12),
          Consumer<LibraryProvider>(
            builder: (context, library, child) {
              final lastReadChapter = _chapters == null
                  ? null
                  : library.resolveLastReadChapter(mangaId, _chapters!);
              final hasReadHistory = lastReadChapter != null;

              return ElevatedButton.icon(
                onPressed: _chapters != null && _chapters!.isNotEmpty
                    ? () {
                        final chapterToRead =
                            lastReadChapter ?? _chapters!.last;
                        _openReader(chapterToRead);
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

  Widget _buildChaptersList(ColorScheme colorScheme, String mangaId) {
    final sourceProvider = context.watch<MangaSourceProvider>();
    final availableSources = sourceProvider.enabledConnectors
        .map((c) => c.sourceId)
        .toList(growable: false);
    final sourceBarSliver = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: SourceLanguageBar(
          activeSourceId: _activeSourceId,
          selectedLanguage: _selectedLanguage,
          availableSourceIds: availableSources.isNotEmpty
              ? availableSources
              : const <String>[KumoDatabase.animeSamaSourceId],
          matchedTitle: _matchResult?.selectedCandidate?.title,
          onLanguageChanged: (lang) {
            setState(() {
              _selectedLanguage = lang;
              _hasUserLanguageOverride = true;
            });
            _fetchReadingSource();
          },
          onSourceChanged: (sourceId) {
            setState(() {
              _activeSourceId = sourceId;
              _preferredSourceOverride = sourceId;
            });
            _fetchReadingSource();
          },
          onFixMatch: _openCandidatePicker,
        ),
      ),
    );

    if (_isLoadingSource && (_chapters == null || _chapters!.isEmpty)) {
      return SliverMainAxisGroup(
        slivers: [
          sourceBarSliver,
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      );
    }

    if (_matchResult?.confidence == MatchConfidenceTier.ambiguous &&
        (_chapters == null || _chapters!.isEmpty)) {
      final themeExt = Theme.of(context).extension<AppThemeExtension>();
      final warningColor = themeExt?.warning ?? colorScheme.secondary;
      return SliverMainAxisGroup(
        slivers: [
          sourceBarSliver,
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Container(
                key: const ValueKey('ambiguous-match-banner'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: warningColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: warningColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.help_outline_rounded, color: warningColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Confirmez le manga correspondant',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Plusieurs mangas correspondent sur cette source. '
                      'Sélectionnez le bon titre pour éviter toute erreur.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          key: const ValueKey('open-candidate-picker-button'),
                          onPressed: _openCandidatePicker,
                          icon: const Icon(Icons.list_alt_rounded),
                          label: const Text('Choisir le bon titre'),
                        ),
                        if (!kIsWeb)
                          OutlinedButton.icon(
                            onPressed: _showManualSearchDialog,
                            icon: const Icon(Icons.search),
                            label: const Text('Recherche manuelle'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (_sourceErrorMessage != null) {
      return SliverMainAxisGroup(
        slivers: [
          sourceBarSliver,
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Text(
                    _sourceErrorMessage!,
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (!kIsWeb)
                    Wrap(
                      spacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _fetchReadingSource,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _showManualSearchFallback
                              ? _showManualSearchDialog
                              : null,
                          icon: const Icon(Icons.search),
                          label: const Text('Recherche manuelle'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                            foregroundColor: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_chapters == null || _chapters!.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          sourceBarSliver,
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'Aucun chapitre disponible.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final library = Provider.of<LibraryProvider>(context);
    final manualAssoc = library.getManualLink(mangaId);

    return SliverMainAxisGroup(
      slivers: [
        sourceBarSliver,
        if (manualAssoc != null && !_isLoadingSource)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Material(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.link, color: colorScheme.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Source associée : ${manualAssoc.title}',
                          style: TextStyle(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) async {
                          if (value == 'edit') {
                            _showManualSearchDialog();
                          } else if (value == 'delete') {
                            await library.deleteManualLink(mangaId);
                            if (mounted) _fetchReadingSource();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Modifier l\'association'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Supprimer l\'association'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_sourceWarningMessage != null || _isLoadingSource)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Material(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (_isLoadingSource)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(Icons.offline_pin, color: colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _isLoadingSource
                              ? 'Actualisation de la source…'
                              : _sourceWarningMessage!,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Consumer<LibraryProvider>(
              builder: (context, library, child) {
                final isAscending = library.chapterSortOrder == 'ascending';
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_chapters!.length} chapitres',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Tooltip(
                      message: isAscending
                          ? 'Du premier au dernier'
                          : 'Du dernier au premier',
                      child: TextButton.icon(
                        icon: Icon(
                          isAscending
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          size: 18,
                        ),
                        label: Text(isAscending ? 'Croissant' : 'Décroissant'),
                        onPressed: () {
                          library.setChapterSortOrder(
                            isAscending ? 'descending' : 'ascending',
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: Consumer<LibraryProvider>(
            builder: (context, library, child) {
              final sortedChapters = ChapterSort.sortChapters(
                _chapters!,
                library.chapterSortOrder == 'ascending'
                    ? ChapterSortOrder.ascending
                    : ChapterSortOrder.descending,
              );

              return SliverList.builder(
                itemCount: sortedChapters.length,
                itemBuilder: (context, index) {
                  final chapter = sortedChapters[index];
                  final isRead = library.hasReadChapter(mangaId, chapter);
                  final isDownloaded = library.isChapterDownloaded(
                    mangaId,
                    chapter,
                  );
                  final isDownloading = library.isChapterDownloading(
                    mangaId,
                    chapter,
                  );
                  final downloadProgress = library.chapterDownloadProgress(
                    mangaId,
                    chapter,
                  );

                  return InkWell(
                    onTap: () => _openReader(chapter),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer.withValues(
                          alpha: isRead ? 0.2 : 0.6,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isRead
                              ? Colors.transparent
                              : Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isRead ? Icons.check_circle : Icons.book,
                              color: isRead
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  chapter.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isRead
                                        ? colorScheme.onSurface.withValues(
                                            alpha: 0.5,
                                          )
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: isDownloaded
                                ? 'Supprimer le téléchargement'
                                : 'Télécharger le chapitre',
                            icon: isDownloading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    isDownloaded
                                        ? Icons.download_done
                                        : Icons.download_outlined,
                                    color: isDownloaded
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                  ),
                            onPressed: () async {
                              if (!library.areDownloadsSupported) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Les téléchargements hors ligne ne sont pas disponibles sur le Web.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (isDownloaded) {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text(
                                      'Supprimer le téléchargement ?',
                                    ),
                                    content: Text(chapter.title),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, false),
                                        child: const Text('Annuler'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, true),
                                        child: const Text('Supprimer'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) {
                                  await library.deleteDownloadedChapter(
                                    mangaId,
                                    chapter,
                                  );
                                }
                              } else if (!isDownloading) {
                                final success = await library.downloadChapter(
                                  manga: widget.anilistManga,
                                  chapter: chapter,
                                );
                                if (!context.mounted) return;
                                if (!success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        library.chapterDownloadError(
                                              mangaId,
                                              chapter,
                                            ) ??
                                            'Téléchargement impossible.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                          if (isDownloading && downloadProgress != null)
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(downloadProgress * 100).round()} %',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMetaBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color get _statusColor => switch (widget.anilistManga.status) {
    'RELEASING' => const Color(0xFF4CAF50),
    'HIATUS' => const Color(0xFFFF9800),
    'CANCELLED' => const Color(0xFFF44336),
    _ => const Color(0xFF9E9E9E),
  };

  void _openReader(MangaChapter chapter) {
    if (_chapters == null) return;
    // Save to recently read for the home screen widget
    context.read<LibraryProvider>().saveRecentlyRead(widget.anilistManga);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ReaderScreen(
          mangaId: widget.anilistManga.id.toString(),
          manga: widget.anilistManga,
          chapter: chapter,
          allChapters: _chapters!,
        ),
      ),
    );
  }
}

class _ManualSearchSheet extends StatefulWidget {
  final AnilistManga anilistManga;
  final VoidCallback onAssociationCreated;

  const _ManualSearchSheet({
    required this.anilistManga,
    required this.onAssociationCreated,
  });

  @override
  State<_ManualSearchSheet> createState() => _ManualSearchSheetState();
}

class _ManualSearchSheetState extends State<_ManualSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<SourceMangaCandidate> _searchResults = [];
  List<int> _searchChaptersCount = [];
  bool _isSearching = false;
  String? _searchError;
  MangaLanguage _selectedLanguage = MangaLanguage.vf;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<MangaSourceProvider>().preferredLanguage;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
      _searchResults = [];
      _searchChaptersCount = [];
    });

    try {
      final sourceProvider = context.read<MangaSourceProvider>();
      await sourceProvider.initialized;

      final results = await sourceProvider.searchManual(
        query: query,
        language: _selectedLanguage,
      );
      final filtered = <SourceMangaCandidate>[];
      final counts = <int>[];

      for (final res in results) {
        if (res.language != _selectedLanguage) continue;
        try {
          final chapters = await sourceProvider.findChaptersForCandidate(res);
          if (chapters.isNotEmpty) {
            filtered.add(res);
            counts.add(chapters.length);
          }
        } catch (_) {
          // Ignorer les erreurs pour un candidat spécifique
        }
      }

      if (!mounted) return;
      setState(() {
        _searchResults = filtered;
        _searchChaptersCount = counts;
        _isSearching = false;
        if (filtered.isEmpty) {
          _searchError = 'Aucun manga compatible trouvé.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Associer manuellement',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Text(
            'Titre original : ${widget.anilistManga.titleRomaji}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Nom sur la source...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _performSearch(),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<MangaLanguage>(
                value: _selectedLanguage,
                items: const [
                  DropdownMenuItem(value: MangaLanguage.vf, child: Text('VF')),
                  DropdownMenuItem(value: MangaLanguage.va, child: Text('VA')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedLanguage = val);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isSearching ? null : _performSearch,
            child: const Text('Rechercher'),
          ),
          const SizedBox(height: 16),
          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_searchError != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _searchError!,
                style: TextStyle(color: colorScheme.error),
                textAlign: TextAlign.center,
              ),
            )
          else if (_searchResults.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final result = _searchResults[index];
                  final count = _searchChaptersCount[index];
                  final sourceLabel = result.sourceId == 'mangadex'
                      ? 'MangaDex'
                      : 'Anime-Sama';
                  return ListTile(
                    title: Text(result.title),
                    subtitle: Text(
                      '$sourceLabel • ${result.language == MangaLanguage.vf ? "VF" : "VA"} • $count chapitres\n${result.catalogueUrl.path}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Confirmer l\'association'),
                            content: Text(
                              'Voulez-vous associer :\n\n'
                              '${widget.anilistManga.titleRomaji}\n'
                              'avec\n'
                              '${result.title} ($sourceLabel • $count chapitres) ?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Annuler'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Confirmer'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          if (!context.mounted) return;
                          final library = Provider.of<LibraryProvider>(
                            context,
                            listen: false,
                          );
                          final sourceProvider =
                              Provider.of<MangaSourceProvider>(
                                context,
                                listen: false,
                              );
                          final association = ManualAssociation(
                            sourceId: result.sourceId,
                            title: result.title,
                            fichePath: result.sourceId == 'mangadex'
                                ? result.id
                                : result.catalogueUrl.path,
                            readerPath: result.readerUrl.path,
                            language: result.language == MangaLanguage.vf
                                ? 'vf'
                                : 'va',
                            isUserConfirmed: true,
                          );
                          await library.saveDetailedManualLink(
                            widget.anilistManga.id.toString(),
                            association,
                          );
                          await sourceProvider.saveAssociation(
                            widget.anilistManga.id,
                            association,
                            manga: widget.anilistManga,
                          );
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          widget.onAssociationCreated();
                        }
                      },
                      child: const Text('Sélectionner'),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

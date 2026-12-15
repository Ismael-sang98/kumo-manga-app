import 'package:flutter/foundation.dart';
import 'package:manga_app/widgets/shared/staggered_reveal.dart';
import 'package:manga_app/widgets/reader/reader_route.dart';
import 'package:manga_app/domain/services/chapter_batch_selector.dart';
import 'package:manga_app/widgets/details/chapter_jump_result.dart';
import 'package:manga_app/widgets/details/chapter_toolbar.dart';
import 'package:manga_app/widgets/details/manga_related_section.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/screens/reader_screen.dart';
import 'package:manga_app/widgets/details/chapter_list_tile.dart';
import 'package:manga_app/widgets/details/manga_action_bar.dart';
import 'package:manga_app/widgets/details/manga_header_sliver.dart';
import 'package:manga_app/widgets/details/manga_synopsis_section.dart';
import 'package:manga_app/widgets/details/manual_search_sheet.dart';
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
  final StaggerGate _chapterReveal = StaggerGate();
  ChapterListFilter _chapterFilter = ChapterListFilter.all;
  MangaChapter? _jumpTarget;
  List<MangaChapter>? _chapters;
  bool _isLoadingSource = true;
  String? _sourceErrorMessage;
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
  bool _isLanguageFallback = false;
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
          if (result.resolvedLanguage != null) {
            _selectedLanguage = result.resolvedLanguage!;
          }
          _isLanguageFallback = result.isLanguageFallback;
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
        _isLanguageFallback = false;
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
        referenceCoverUrl: widget.anilistManga.coverUrl,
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
        return ManualSearchSheet(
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
                      if (value == 'toggle_notifications') {
                        final currentlyMuted = library
                            .isMangaNotificationsMuted(widget.anilistManga.id);
                        await library.setMangaNotificationsEnabled(
                          widget.anilistManga,
                          currentlyMuted,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              currentlyMuted
                                  ? 'Alertes chapitres activées pour ce manga.'
                                  : 'Alertes chapitres désactivées pour ce manga.',
                            ),
                          ),
                        );
                        return;
                      }
                      if (_chapters == null) return;
                      if (value == 'delete_all') {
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
                    itemBuilder: (context) {
                      final isMuted = library.isMangaNotificationsMuted(
                        widget.anilistManga.id,
                      );
                      return [
                        PopupMenuItem<String>(
                          value: 'toggle_notifications',
                          child: Row(
                            children: [
                              Icon(
                                isMuted
                                    ? Icons.notifications_active_outlined
                                    : Icons.notifications_off_outlined,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isMuted
                                    ? 'Activer les alertes'
                                    : 'Désactiver les alertes',
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete_all',
                          child: Text('Supprimer tous les téléchargements'),
                        ),
                      ];
                    },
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
                MangaHeaderSliver(
                  manga: widget.anilistManga,
                  heroTag: widget.heroTag,
                ),
                const SizedBox(height: 24),
                MangaSynopsisSection(manga: widget.anilistManga),
                const SizedBox(height: 24),
                MangaActionBar(
                  manga: widget.anilistManga,
                  chapters: _chapters,
                  onOpenReader: _openReader,
                ),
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
          SliverToBoxAdapter(
            child: MangaRelatedSection(manga: widget.anilistManga),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  Future<void> _resetSourceAssociation() async {
    final mangaId = widget.anilistManga.id.toString();
    final library = context.read<LibraryProvider>();
    final sourceProvider = context.read<MangaSourceProvider>();
    await library.deleteManualLink(mangaId);
    await sourceProvider.deleteAllAssociationsForManga(widget.anilistManga.id);
    if (!mounted) return;
    setState(() {
      _preferredSourceOverride = null;
      _hasUserLanguageOverride = false;
      _isLanguageFallback = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Association source réinitialisée.')),
    );
    await _fetchReadingSource();
  }

  Widget _buildChaptersList(ColorScheme colorScheme, String mangaId) {
    final sourceProvider = context.watch<MangaSourceProvider>();
    final libraryForBar = context.watch<LibraryProvider>();
    final hasSavedAssoc =
        libraryForBar.getManualLink(mangaId) != null ||
        (_matchResult?.matchedViaManualAssociation ?? false);
    final isVerifiedId =
        _matchResult?.selectedCandidate?.isVerifiedForAnilist(
          widget.anilistManga.id,
        ) ??
        false;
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
          isLanguageFallback: _isLanguageFallback,
          isVerifiedAnilistId: isVerifiedId,
          onResetAssociation: hasSavedAssoc ? _resetSourceAssociation : null,
          onLanguageChanged: (lang) {
            setState(() {
              _selectedLanguage = lang;
              _hasUserLanguageOverride = true;
              _isLanguageFallback = false;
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
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: Consumer<LibraryProvider>(
            builder: (context, library, child) {
              final isAscending = library.chapterSortOrder == 'ascending';
              bool isRead(MangaChapter c) => library.hasReadChapter(mangaId, c);
              bool isDownloaded(MangaChapter c) =>
                  library.isChapterDownloaded(mangaId, c);
              final sortedChapters = filterChapters(
                ChapterSort.sortChapters(
                  _chapters!,
                  isAscending
                      ? ChapterSortOrder.ascending
                      : ChapterSortOrder.descending,
                ),
                _chapterFilter,
                isRead: isRead,
                isDownloaded: isDownloaded,
              );
              final jumpTarget = _jumpTarget;

              return SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ChapterToolbar(
                        visibleCount: sortedChapters.length,
                        totalCount: _chapters!.length,
                        isAscending: isAscending,
                        onToggleSort: () => library.setChapterSortOrder(
                          isAscending ? 'descending' : 'ascending',
                        ),
                        filter: _chapterFilter,
                        onFilterChanged: (value) =>
                            setState(() => _chapterFilter = value),
                        onJump: _jumpToChapter,
                        onBatchDownload: library.areDownloadsSupported
                            ? (mode) => _downloadBatch(mode, library)
                            : null,
                      ),
                    ),
                  ),
                  if (jumpTarget != null)
                    SliverToBoxAdapter(
                      child: ChapterJumpResult(
                        onClear: () => setState(() => _jumpTarget = null),
                        child: ChapterListTile(
                          manga: widget.anilistManga,
                          chapter: jumpTarget,
                          library: library,
                          onTap: () => _openReader(jumpTarget),
                        ),
                      ),
                    ),
                  SliverList.builder(
                    itemCount: sortedChapters.length,
                    itemBuilder: (context, index) {
                      final chapter = sortedChapters[index];
                      return StaggeredReveal(
                        gate: _chapterReveal,
                        index: index,
                        child: ChapterListTile(
                          manga: widget.anilistManga,
                          chapter: chapter,
                          library: library,
                          onTap: () => _openReader(chapter),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _jumpToChapter(String query) {
    final found = findChapterByNumber(_chapters ?? const [], query);
    setState(() => _jumpTarget = found);
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aucun chapitre ne correspond à « $query ».')),
      );
    }
  }

  Future<void> _downloadBatch(
    ChapterBatchMode mode,
    LibraryProvider library,
  ) async {
    final mangaId = widget.anilistManga.id.toString();
    final batch = selectChapterBatch(
      _chapters ?? const [],
      mode,
      isRead: (c) => library.hasReadChapter(mangaId, c),
      isDownloaded: (c) => library.isChapterDownloaded(mangaId, c),
    );
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          batch.isEmpty
              ? 'Rien à télécharger : tout est déjà disponible.'
              : '${batch.length} chapitre(s) ajouté(s) à la file.',
        ),
      ),
    );
    for (final chapter in batch) {
      await library.downloadChapter(
        manga: widget.anilistManga,
        chapter: chapter,
      );
    }
  }

  void _openReader(MangaChapter chapter) {
    if (_chapters == null) return;
    context.read<LibraryProvider>().saveRecentlyRead(widget.anilistManga);
    Navigator.push(
      context,
      ReaderRoute<void>(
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

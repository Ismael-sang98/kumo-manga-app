import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/services/local_image_provider.dart';
import 'package:manga_app/utils/chapter_sort.dart';

import 'package:manga_app/widgets/reader/reader_hud.dart';
import 'package:manga_app/widgets/reader/page_viewer.dart';
import 'package:manga_app/widgets/reader/webtoon_viewer.dart';
import 'package:manga_app/widgets/reader/reader_settings_sheet.dart';
import 'package:manga_app/widgets/reader/reader_chapters_sheet.dart';

class ReaderScreen extends StatefulWidget {
  final String mangaId;
  final AnilistManga manga;
  final MangaChapter chapter;
  final List<MangaChapter> allChapters;

  const ReaderScreen({
    super.key,
    required this.mangaId,
    required this.manga,
    required this.chapter,
    required this.allChapters,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> with WidgetsBindingObserver {
  final ValueNotifier<bool> _hudVisible = ValueNotifier(false);
  final ValueNotifier<bool> _showOnboarding = ValueNotifier(true);
  final ValueNotifier<int> _currentPage = ValueNotifier(1);
  
  bool _isRestoring = false;
  double _initialOffsetFraction = 0.0;
  late final LibraryProvider _libraryProvider;

  late PageController _pageController;
  late ScrollController _webtoonController;
  final GlobalKey<WebtoonViewerState> _webtoonKey = GlobalKey<WebtoonViewerState>();
  Timer? _hideHudTimer;

  bool _hasSyncedProgress = false;
  final Map<int, Future<String?>> _localPageFutures = {};
  late final List<MangaChapter> _sortedChapters;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sortedChapters = ChapterSort.sortChapters(
      widget.allChapters,
      ChapterSortOrder.ascending,
    );

    _libraryProvider = context.read<LibraryProvider>();
    final progress = _libraryProvider.getReadingProgress(widget.mangaId);
    
    int initialPage = 1;
    if (progress != null && progress.chapterId == widget.chapter.id) {
       initialPage = progress.completed ? 1 : progress.pageIndex;
       _initialOffsetFraction = progress.completed ? 0.0 : progress.pageOffsetFraction;
    }

    final clampedPage = initialPage.clamp(
      1,
      widget.chapter.pageUrls.isNotEmpty ? widget.chapter.pageUrls.length : 1,
    );

    _currentPage.value = clampedPage;
    _pageController = PageController(initialPage: clampedPage - 1);
    _webtoonController = ScrollController()..addListener(_onWebtoonScroll);
    
    final settings = context.read<SettingsProvider>();
    final isWebtoon = settings.readingDirection == ReadingDirection.webtoon;
    if (isWebtoon && clampedPage > 1) {
       _isRestoring = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyImmersiveMode();
      _libraryProvider.markChapterOpened(widget.mangaId, widget.chapter);
      _precacheNextPages(clampedPage - 1);
      _showHudTemporarily();
      Timer(const Duration(seconds: 3), () {
        if (mounted) _showOnboarding.value = false;
      });
    });
  }

  void _applyImmersiveMode() {
    final settings = context.read<SettingsProvider>();
    if (settings.immersiveMode) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _restoreSystemUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  void _showHudTemporarily() {
    _hudVisible.value = true;
    _startHideHudTimer();
  }

  void _toggleHUD() {
    _showOnboarding.value = false;
    _hudVisible.value = !_hudVisible.value;
    if (_hudVisible.value) {
      _startHideHudTimer();
    } else {
      _hideHudTimer?.cancel();
    }
  }

  void _startHideHudTimer() {
    _hideHudTimer?.cancel();
    _hideHudTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        _hudVisible.value = false;
      }
    });
  }

  void _onWebtoonScroll() {
    if (!_webtoonController.hasClients) return;

    // Auto-complete at the very end
    if (_webtoonController.position.pixels >=
        _webtoonController.position.maxScrollExtent - 150) {
      _completeChapter();
    }

    // Hide HUD on scroll
    if (_hudVisible.value) {
      _hudVisible.value = false;
      _hideHudTimer?.cancel();
    }
  }

  Future<void> _precacheNextPages(int currentIndex) async {
    if (!mounted) return;

    for (int i = 1; i <= 3; i++) {
      int nextIndex = currentIndex + i;
      if (nextIndex < widget.chapter.pageUrls.length) {
        final localPath = await _libraryProvider.getLocalPagePath(
          widget.mangaId,
          widget.chapter,
          nextIndex,
        );
        if (!mounted) return;
        final localProvider = localPath == null
            ? null
            : localImageProvider(localPath);
        await precacheImage(
          localProvider ??
              CachedNetworkImageProvider(
                widget.chapter.pageUrls[nextIndex].toString(),
                headers: widget.chapter.headers,
              ),
          context,
          onError: (error, stackTrace) {},
        );
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _forceSaveProgress();
    }
  }

  void _forceSaveProgress() {
    _libraryProvider.forcePersistLastRead();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _forceSaveProgress();
    _restoreSystemUI();
    _hideHudTimer?.cancel();
    _pageController.dispose();
    _webtoonController
      ..removeListener(_onWebtoonScroll)
      ..dispose();
    _hudVisible.dispose();
    _showOnboarding.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  void _openSettings() {
    _hideHudTimer?.cancel();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ReaderSettingsSheet(),
    ).then((_) {
      _applyImmersiveMode();
      _showHudTemporarily();
    });
  }

  void _showChaptersList() {
    _hideHudTimer?.cancel();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ReaderChaptersSheet(
          mangaId: widget.mangaId,
          currentChapter: widget.chapter,
          allChapters: widget.allChapters,
          onChapterSelected: (chapter) {
            _navigateToChapter(chapter);
          },
        );
      },
    ).then((_) {
      _applyImmersiveMode();
      _showHudTemporarily();
    });
  }

  void _navigateToChapter(MangaChapter chapter) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ReaderScreen(
          mangaId: widget.mangaId,
          manga: widget.manga,
          chapter: chapter,
          allChapters: widget.allChapters,
        ),
      ),
    );
  }

  void _goToNextChapter() {
    final currentListPos = _sortedChapters.indexWhere(
      (chapter) => chapter.id == widget.chapter.id,
    );

    if (currentListPos != -1 && currentListPos < _sortedChapters.length - 1) {
      _navigateToChapter(_sortedChapters[currentListPos + 1]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vous êtes au dernier chapitre disponible !'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  Future<void> _handleRestartChapter() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recommencer ce chapitre ?'),
        content: const Text('Toute votre progression sur ce chapitre sera effacée et la lecture reprendra à la première page.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Recommencer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    await context.read<LibraryProvider>().resetChapterProgress(
      widget.mangaId,
      widget.chapter,
    );

    if (!mounted) return;

    _currentPage.value = 1;
    final settings = context.read<SettingsProvider>();
    final isWebtoon = settings.readingDirection == ReadingDirection.webtoon;

    if (isWebtoon) {
      if (_webtoonController.hasClients) {
        _webtoonController.jumpTo(0);
      }
    } else {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  void _goToPreviousChapter() {
    final currentListPos = _sortedChapters.indexWhere(
      (chapter) => chapter.id == widget.chapter.id,
    );

    if (currentListPos > 0) {
      _navigateToChapter(_sortedChapters[currentListPos - 1]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vous êtes au premier chapitre !'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  Future<void> _completeChapter() async {
    if (_hasSyncedProgress) return;
    _hasSyncedProgress = true;
    await context.read<LibraryProvider>().markChapterRead(
      widget.mangaId,
      widget.chapter,
    );
    if (!mounted) return;

    final progress = widget.chapter.anilistProgress;
    final mediaId = int.tryParse(widget.mangaId);
    final anilist = context.read<AnilistProvider>();
    if (!anilist.isAuthenticated || progress == null || mediaId == null) return;
    final success = await anilist.updateProgress(mediaId, progress);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            anilist.progressErrorFor(mediaId) ??
                'La progression n’a pas pu être synchronisée avec AniList.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('AniList synchronisé (chapitre ${widget.chapter.id})'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  BoxFit _getBoxFit(ImageFitMode mode) {
    switch (mode) {
      case ImageFitMode.width:
        return BoxFit.fitWidth;
      case ImageFitMode.height:
        return BoxFit.fitHeight;
      case ImageFitMode.contain:
        return BoxFit.contain;
      case ImageFitMode.original:
        return BoxFit.none;
    }
  }

  Widget _buildImage(BuildContext context, int index, BoxFit fit) {
    return FutureBuilder<String?>(
      future: _localPageFutures.putIfAbsent(
        index,
        () => context.read<LibraryProvider>().getLocalPagePath(
          widget.mangaId,
          widget.chapter,
          index,
        ),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 300,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white24),
            ),
          );
        }

        final localPath = snapshot.data;
        if (localPath != null) {
          final provider = localImageProvider(localPath);
          if (provider != null) {
            return Image(
              image: provider,
              fit: fit,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                height: 300,
                child: Center(
                  child: Icon(Icons.error, color: Colors.white54, size: 48),
                ),
              ),
            );
          }
        }
        return _RetryableImage(
          imageUrl: widget.chapter.pageUrls[index].toString(),
          httpHeaders: widget.chapter.headers,
          fit: fit,
          localPath: localPath,
        );
      },
    );
  }

  Widget _buildEndMarker(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Fin du Chapitre',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Merci pour votre lecture.',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _goToNextChapter,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Chapitre Suivant'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          final isWebtoon =
              settings.readingDirection == ReadingDirection.webtoon;
          final fit = _getBoxFit(settings.imageFit);

          return Stack(
            children: [
              // Viewer layer
              Positioned.fill(
                child: isWebtoon
                    ? WebtoonViewer(
                        key: _webtoonKey,
                        scrollController: _webtoonController,
                        itemCount: widget.chapter.pageUrls.length + 1,
                        spacing: settings.webtoonSpacing,
                        onCenterTap: _toggleHUD,
                        initialScrollIndex: _currentPage.value,
                        initialScrollOffsetFraction: _initialOffsetFraction,
                        onRestored: () {
                          if (mounted && _isRestoring) {
                            setState(() => _isRestoring = false);
                          }
                        },
                        onProgressChanged: (pageIndex, offsetFraction, chapterProgress) {
                          _currentPage.value = pageIndex;
                          context.read<LibraryProvider>().updateReadingProgress(
                            widget.mangaId,
                            widget.chapter,
                            pageIndex,
                            pageOffsetFraction: offsetFraction,
                            chapterProgress: chapterProgress,
                          );
                        },
                        itemBuilder: (context, index) {
                          if (index == widget.chapter.pageUrls.length) {
                            return _buildEndMarker(colorScheme);
                          }
                          return _buildImage(
                            context,
                            index,
                            BoxFit.fitWidth,
                          ); // Webtoon is usually fitWidth
                        },
                      )
                    : PageViewer(
                        pageController: _pageController,
                        itemCount: widget.chapter.pageUrls.length + 1,
                        direction: settings.readingDirection,
                        onCenterTap: _toggleHUD,
                        onPageChanged: (index) {
                          if (index == widget.chapter.pageUrls.length) {
                            _completeChapter();
                          }
                          final page = (index < widget.chapter.pageUrls.length)
                              ? index + 1
                              : widget.chapter.pageUrls.length;
                          _currentPage.value = page;
                          context.read<LibraryProvider>().updateReadingProgress(
                            widget.mangaId,
                            widget.chapter,
                            page,
                          );
                          _precacheNextPages(index);
                        },
                        itemBuilder: (context, index) {
                          if (index == widget.chapter.pageUrls.length) {
                            return _buildEndMarker(colorScheme);
                          }
                          return _buildImage(context, index, fit);
                        },
                      ),
              ),

              // HUD layer
              ValueListenableBuilder<bool>(
                valueListenable: _hudVisible,
                builder: (context, isVisible, child) {
                  return ValueListenableBuilder<int>(
                    valueListenable: _currentPage,
                    builder: (context, page, child) {
                      final currentIndex = _sortedChapters.indexWhere(
                        (c) => c.id == widget.chapter.id,
                      );
                      final hasPrev = currentIndex > 0;
                      final hasNext =
                          currentIndex != -1 &&
                          currentIndex < _sortedChapters.length - 1;

                      return ReaderHUD(
                        visible: isVisible,
                        manga: widget.manga,
                        chapter: widget.chapter,
                        currentPage: page,
                        totalPages: widget.chapter.pageUrls.length,
                        isWebtoonMode: isWebtoon,
                        onBack: () => Navigator.pop(context),
                        onPreviousChapter: hasPrev
                            ? _goToPreviousChapter
                            : null,
                        onNextChapter: hasNext ? _goToNextChapter : null,
                        onChaptersList: _showChaptersList,
                        onSettings: _openSettings,
                        onRestartChapter: _handleRestartChapter,
                        onSliderChanged: (val) {
                          _startHideHudTimer();
                          _currentPage.value = val.toInt();
                          if (isWebtoon) {
                            _webtoonKey.currentState?.jumpToIndex(val.toInt() - 1);
                          } else {
                            if (_pageController.hasClients) {
                              _pageController.jumpToPage(val.toInt() - 1);
                            }
                          }
                        },
                        onSliderChangeEnd: (val) {
                          _startHideHudTimer();
                          context.read<LibraryProvider>().updateReadingProgress(
                            widget.mangaId,
                            widget.chapter,
                            val.toInt(),
                          );
                        },
                      );
                    },
                  );
                },
              ),

              // Onboarding Overlay
              ValueListenableBuilder<bool>(
                valueListenable: _showOnboarding,
                builder: (context, show, child) {
                  return AnimatedOpacity(
                    opacity: show && !_isRestoring ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Text(
                            'Appuyez au centre pour afficher/masquer',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              // Restore Overlay
              if (_isRestoring)
                Positioned.fill(
                  child: Container(
                    color: Colors.black,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white24),
                          SizedBox(height: 16),
                          Text(
                            'Reprise de la lecture…',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RetryableImage extends StatefulWidget {
  final String imageUrl;
  final Map<String, String>? httpHeaders;
  final BoxFit fit;
  final String? localPath;

  const _RetryableImage({
    required this.imageUrl,
    this.httpHeaders,
    required this.fit,
    this.localPath,
  });

  @override
  State<_RetryableImage> createState() => _RetryableImageState();
}

class _RetryableImageState extends State<_RetryableImage> {
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      key: ValueKey('${widget.imageUrl}_$_retryKey'),
      imageUrl: widget.imageUrl,
      httpHeaders: widget.httpHeaders,
      fit: widget.fit,
      width: double.infinity,
      placeholder: (context, url) => const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator(color: Colors.white24)),
      ),
      errorWidget: (context, url, error) => SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.white54, size: 48),
              const SizedBox(height: 12),
              Text(
                widget.localPath == null
                    ? 'Page non téléchargée et réseau indisponible.'
                    : 'La page locale est illisible.',
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _retryKey++;
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/widgets/home/hero_spotlight_slide.dart';
import 'package:manga_app/widgets/home/spotlight_page_dots.dart';

/// Bannière *À la une* : carrousel auto-défilant (6 s) avec mise à l'échelle
/// des diapositives voisines et indicateurs animés.
///
/// Le défilement automatique est suspendu pendant un geste, lorsque l'onglet
/// est masqué (`TickerMode`) et désactivé si l'utilisateur a réduit les
/// animations système.
class HeroSpotlightCarousel extends StatefulWidget {
  const HeroSpotlightCarousel({
    super.key,
    required this.mangas,
    required this.onOpenManga,
    this.autoAdvanceInterval = const Duration(seconds: 6),
  });

  final List<AnilistManga> mangas;
  final void Function(AnilistManga manga, String heroTag) onOpenManga;
  final Duration autoAdvanceInterval;

  @override
  State<HeroSpotlightCarousel> createState() => _HeroSpotlightCarouselState();
}

class _HeroSpotlightCarouselState extends State<HeroSpotlightCarousel> {
  static const _slideDuration = Duration(milliseconds: 520);

  final PageController _controller = PageController(viewportFraction: 0.88);
  Timer? _timer;
  int _page = 0;
  bool _userDragging = false;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant HeroSpotlightCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mangas != widget.mangas) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
      _restartTimer();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_reduceMotion || widget.mangas.length < 2) return;
    _timer = Timer.periodic(widget.autoAdvanceInterval, (_) => _advance());
  }

  void _advance() {
    if (!mounted || _userDragging || !_controller.hasClients) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    final next = (_page + 1) % widget.mangas.length;
    _controller.animateToPage(
      next,
      duration: _slideDuration,
      curve: Curves.easeOutCubic,
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _userDragging = true;
      _timer?.cancel();
    } else if (notification is ScrollEndNotification && _userDragging) {
      _userDragging = false;
      _restartTimer();
    }
    return false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mangas = widget.mangas;
    if (mangas.isEmpty) return const SizedBox.shrink();
    final reduceMotion = _reduceMotion;

    return Column(
      children: [
        SizedBox(
          height: 236,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              controller: _controller,
              itemCount: mangas.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final manga = mangas[index];
                final heroTag = 'spotlight_${manga.id}';
                final slide = Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: HeroSpotlightSlide(
                    manga: manga,
                    rank: index + 1,
                    heroTag: heroTag,
                    onTap: () => widget.onOpenManga(manga, heroTag),
                  ),
                );
                if (reduceMotion) return slide;
                return _ScaledPage(
                  controller: _controller,
                  index: index,
                  child: slide,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        SpotlightPageDots(
          count: mangas.length,
          active: _page,
          animate: !reduceMotion,
        ),
      ],
    );
  }
}

/// Réduit légèrement les diapositives hors centre (profondeur sans flou).
class _ScaledPage extends StatelessWidget {
  const _ScaledPage({
    required this.controller,
    required this.index,
    required this.child,
  });

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        var delta = 0.0;
        if (controller.hasClients && controller.position.haveDimensions) {
          delta = ((controller.page ?? 0) - index).abs().clamp(0.0, 1.0);
        } else if (index != controller.initialPage) {
          delta = 1.0;
        }
        return Transform.scale(scale: 1 - 0.07 * delta, child: child);
      },
    );
  }
}

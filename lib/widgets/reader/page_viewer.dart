import 'package:flutter/material.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/widgets/reader/zoomable_reader_page.dart';

/// Lecteur paginé RTL / LTR. Zones de tap : 30 % gauche / 40 % centre (HUD) /
/// 30 % droite. Le `PageView` est verrouillé tant que la page est zoomée
/// (ADR-0004, B1) pour que le panoramique ne tourne pas la page.
class PageViewer extends StatefulWidget {
  final PageController pageController;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ReadingDirection direction;
  final VoidCallback onCenterTap;
  final ValueChanged<int> onPageChanged;

  const PageViewer({
    super.key,
    required this.pageController,
    required this.itemCount,
    required this.itemBuilder,
    required this.direction,
    required this.onCenterTap,
    required this.onPageChanged,
  });

  static const Duration turnDuration = Duration(milliseconds: 280);
  static const Curve turnCurve = Cubic(0.2, 0, 0, 1);

  @override
  State<PageViewer> createState() => _PageViewerState();
}

class _PageViewerState extends State<PageViewer> {
  bool _zoomed = false;

  void _setZoomed(bool zoomed) {
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  void _turn({required bool forward}) {
    final controller = widget.pageController;
    if (!controller.hasClients) return;
    final page = (controller.page ?? controller.initialPage.toDouble()).round();
    final target = forward ? page + 1 : page - 1;
    if (target < 0 || target >= widget.itemCount) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(target);
      return;
    }
    controller.animateToPage(
      target,
      duration: PageViewer.turnDuration,
      curve: PageViewer.turnCurve,
    );
  }

  void _handleTap(TapUpDetails details, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;

    if (dx > width * 0.3 && dx < width * 0.7) {
      widget.onCenterTap();
      return;
    }
    // Zoomé : un tap latéral ne doit pas faire perdre la zone agrandie.
    if (_zoomed) return;
    final isLeftTap = dx <= width * 0.3;
    final forward = widget.direction == ReadingDirection.rtl
        ? isLeftTap
        : !isLeftTap;
    _turn(forward: forward);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapUp: (details) => _handleTap(details, constraints),
          child: PageView.builder(
            controller: widget.pageController,
            reverse: widget.direction == ReadingDirection.rtl,
            physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
            onPageChanged: (index) {
              // La page quittée est démontée : son zoom disparaît avec elle.
              _setZoomed(false);
              widget.onPageChanged(index);
            },
            itemCount: widget.itemCount,
            itemBuilder: (context, index) => ZoomableReaderPage(
              key: ValueKey('reader-page-$index'),
              onZoomChanged: _setZoomed,
              child: widget.itemBuilder(context, index),
            ),
          ),
        );
      },
    );
  }
}

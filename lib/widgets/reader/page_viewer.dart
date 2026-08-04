import 'package:flutter/material.dart';
import 'package:manga_app/providers/settings_provider.dart';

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

  @override
  State<PageViewer> createState() => _PageViewerState();
}

class _PageViewerState extends State<PageViewer> {
  // Store the TransformationController for each page if we want double-tap to zoom
  final Map<int, TransformationController> _transformControllers = {};

  @override
  void dispose() {
    for (final controller in _transformControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TransformationController _getController(int index) {
    return _transformControllers.putIfAbsent(
      index,
      () => TransformationController(),
    );
  }

  void _handleDoubleTap(int index, TapDownDetails details) {
    final controller = _getController(index);
    if (controller.value.getMaxScaleOnAxis() > 1.0) {
      // Zoom out
      controller.value = Matrix4.identity();
    } else {
      // Zoom in
      final position = details.localPosition;
      controller.value = Matrix4.identity()
        ..setTranslationRaw(-position.dx * 1.5, -position.dy * 1.5, 0.0)
        ..multiply(Matrix4.diagonal3Values(2.5, 2.5, 1.0));
    }
  }

  void _handleTap(TapUpDetails details, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;

    // Middle 40% for HUD
    if (dx > width * 0.3 && dx < width * 0.7) {
      widget.onCenterTap();
    } else {
      final isLeftTap = dx <= width * 0.3;
      final isRightTap = dx >= width * 0.7;

      bool goNext = false;
      bool goPrev = false;

      if (widget.direction == ReadingDirection.rtl) {
        if (isLeftTap) goNext = true;
        if (isRightTap) goPrev = true;
      } else {
        if (isLeftTap) goPrev = true;
        if (isRightTap) goNext = true;
      }

      if (goNext && widget.pageController.page! < widget.itemCount - 1) {
        widget.pageController.nextPage(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else if (goPrev && widget.pageController.page! > 0) {
        widget.pageController.previousPage(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    }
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
            onPageChanged: (index) {
              // Reset zoom for previous pages
              for (final controller in _transformControllers.values) {
                controller.value = Matrix4.identity();
              }
              widget.onPageChanged(index);
            },
            itemCount: widget.itemCount,
            itemBuilder: (context, index) {
              return GestureDetector(
                onDoubleTapDown: (details) => _handleDoubleTap(index, details),
                onDoubleTap: () {}, // Required to enable onDoubleTapDown
                child: InteractiveViewer(
                  transformationController: _getController(index),
                  minScale: 1.0,
                  maxScale: 4.0,
                  // Disable pan if not zoomed in so PageView can swipe
                  panEnabled: true,
                  scaleEnabled: true,
                  child: widget.itemBuilder(context, index),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

class WebtoonViewer extends StatefulWidget {
  final ScrollController scrollController;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double spacing;
  final VoidCallback onCenterTap;
  final void Function(
    int pageIndex,
    double offsetFraction,
    double chapterProgress,
  )?
  onProgressChanged;
  final int initialScrollIndex;
  final double initialScrollOffsetFraction;
  final VoidCallback? onRestored;

  const WebtoonViewer({
    super.key,
    required this.scrollController,
    required this.itemCount,
    required this.itemBuilder,
    required this.spacing,
    required this.onCenterTap,
    this.onProgressChanged,
    this.initialScrollIndex = 1,
    this.initialScrollOffsetFraction = 0.0,
    this.onRestored,
  });

  @override
  State<WebtoonViewer> createState() => WebtoonViewerState();
}

class WebtoonViewerState extends State<WebtoonViewer> {
  final Map<int, GlobalKey> _itemKeys = {};
  bool _isRestoring = false;
  int _lastReportedPage = 1;

  @override
  void initState() {
    super.initState();
    if (widget.initialScrollIndex > 1) {
      _isRestoring = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onRestored?.call(),
      );
    }
  }

  void _restorePosition() async {
    _jumpToIndexInternal(
      widget.initialScrollIndex - 1,
      widget.initialScrollOffsetFraction,
    ).then((_) {
      _isRestoring = false;
      if (mounted) widget.onRestored?.call();
    });
  }

  void jumpToIndex(int index) {
    _jumpToIndexInternal(index, 0.0);
  }

  Future<void> _jumpToIndexInternal(
    int targetIndex,
    double offsetFraction,
  ) async {
    if (!mounted || !widget.scrollController.hasClients) return;

    // Jump down roughly to force items to build
    while (_itemKeys[targetIndex] == null) {
      if (!mounted || !widget.scrollController.hasClients) return;
      widget.scrollController.jumpTo(
        widget.scrollController.position.maxScrollExtent,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    if (!mounted || !widget.scrollController.hasClients) return;

    final itemContext = _itemKeys[targetIndex]?.currentContext;
    if (itemContext != null && itemContext.mounted) {
      Scrollable.ensureVisible(itemContext, alignment: offsetFraction);
    }
  }

  GlobalKey _getKey(int index) {
    return _itemKeys.putIfAbsent(index, () => GlobalKey());
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_isRestoring || widget.onProgressChanged == null) return false;

    if (notification is ScrollEndNotification) {
      _calculateVisiblePage();
    }
    return false;
  }

  void _calculateVisiblePage() {
    if (!mounted || !widget.scrollController.hasClients) return;

    final viewportHeight = widget.scrollController.position.viewportDimension;
    int bestIndex = -1;
    double bestVisibility = 0;
    double bestOffsetFraction = 0;

    for (final entry in _itemKeys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;

      final renderBox = ctx.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.hasSize) continue;

      final position = renderBox.localToGlobal(
        Offset.zero,
        ancestor: context.findRenderObject(),
      );
      final itemTop = position.dy;
      final itemBottom = itemTop + renderBox.size.height;

      // Calculate how much of the item is visible
      final visibleTop = itemTop.clamp(0.0, viewportHeight);
      final visibleBottom = itemBottom.clamp(0.0, viewportHeight);
      final visibleHeight = visibleBottom - visibleTop;

      if (visibleHeight > bestVisibility) {
        bestVisibility = visibleHeight;
        bestIndex = entry.key;

        // Calculate offset fraction: how far down we scrolled inside this item
        if (itemTop < 0) {
          bestOffsetFraction = (-itemTop) / renderBox.size.height;
        } else {
          bestOffsetFraction = 0.0;
        }
      }
    }

    if (bestIndex != -1) {
      final pageIndex = bestIndex + 1; // 1-indexed
      if (pageIndex != _lastReportedPage || bestOffsetFraction > 0) {
        _lastReportedPage = pageIndex;
        final maxExtent = widget.scrollController.position.maxScrollExtent;
        final currentOffset = widget.scrollController.offset;
        final chapterProgress = maxExtent > 0
            ? (currentOffset / maxExtent).clamp(0.0, 1.0)
            : 0.0;
        widget.onProgressChanged!(
          pageIndex,
          bestOffsetFraction,
          chapterProgress,
        );
      }
    }
  }

  void _handleTap(TapUpDetails details, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;

    // Middle 40% for HUD
    if (dx > width * 0.3 && dx < width * 0.7) {
      widget.onCenterTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapUp: (details) => _handleTap(details, constraints),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
            child: ListView.builder(
              controller: widget.scrollController,
              padding: EdgeInsets.zero,
              // ~1,5 écran construit d'avance (ADR-0004).
              cacheExtent: constraints.maxHeight * 1.5,
              itemCount: widget.itemCount,
              itemBuilder: (context, index) {
                final child = KeyedSubtree(
                  key: _getKey(index),
                  child: widget.itemBuilder(context, index),
                );
                if (widget.spacing > 0 && index < widget.itemCount - 1) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      child,
                      SizedBox(height: widget.spacing),
                    ],
                  );
                }
                return child;
              },
            ),
          ),
        );
      },
    );
  }
}

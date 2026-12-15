import 'package:flutter/material.dart';

/// Page zoomable du lecteur paginé (ADR-0004, B1) : double-tap animé centré
/// sur le doigt, pincement libre `×1..×4`, panoramique seulement une fois
/// zoomé pour laisser le `PageView` tourner les pages à l'échelle `1`.
class ZoomableReaderPage extends StatefulWidget {
  const ZoomableReaderPage({
    super.key,
    required this.child,
    this.onZoomChanged,
    this.doubleTapScale = 2.5,
    this.maxScale = 4,
  });

  static const Duration zoomDuration = Duration(milliseconds: 260);
  static const Curve zoomCurve = Cubic(0.2, 0, 0, 1);

  final Widget child;
  final ValueChanged<bool>? onZoomChanged;
  final double doubleTapScale;
  final double maxScale;

  @override
  State<ZoomableReaderPage> createState() => _ZoomableReaderPageState();
}

class _ZoomableReaderPageState extends State<ZoomableReaderPage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: ZoomableReaderPage.zoomDuration,
  )..addListener(_applyAnimatedMatrix);
  Animation<Matrix4>? _matrix;
  Offset _doubleTapPosition = Offset.zero;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _zoom.dispose();
    _transform
      ..removeListener(_onTransformChanged)
      ..dispose();
    super.dispose();
  }

  void _applyAnimatedMatrix() {
    final matrix = _matrix;
    if (matrix != null) _transform.value = matrix.value;
  }

  void _onTransformChanged() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
    widget.onZoomChanged?.call(zoomed);
  }

  void _handleDoubleTap() {
    final Matrix4 target;
    if (_zoomed) {
      target = Matrix4.identity();
    } else {
      // Le point touché reste fixe : t = -(s - 1) · p.
      final scale = widget.doubleTapScale;
      final focal = _doubleTapPosition;
      target = Matrix4.identity()
        ..setTranslationRaw(-focal.dx * (scale - 1), -focal.dy * (scale - 1), 0)
        ..multiply(Matrix4.diagonal3Values(scale, scale, 1));
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.stop();
      _transform.value = target;
      return;
    }
    _matrix = Matrix4Tween(begin: _transform.value, end: target).animate(
      CurvedAnimation(parent: _zoom, curve: ZoomableReaderPage.zoomCurve),
    );
    _zoom.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: widget.maxScale,
        panEnabled: _zoomed,
        onInteractionStart: (_) => _zoom.stop(),
        child: widget.child,
      ),
    );
  }
}

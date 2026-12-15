import 'package:flutter/material.dart';

/// Fenêtre d'apparition partagée par les éléments d'un même écran : seuls les
/// éléments montés peu après le premier s'animent, jamais ceux qui arrivent au
/// défilement ou après un filtrage (ADR-0004, D2).
class StaggerGate {
  StaggerGate({this.window = const Duration(milliseconds: 700)});

  final Duration window;
  Stopwatch? _clock;

  bool shouldAnimate() {
    final clock = _clock ??= Stopwatch()..start();
    return clock.elapsed < window;
  }
}

/// Fondu + montée de `12 dp`, `220 ms`, décalé de `30 ms` par rang, pour les
/// 12 premiers éléments d'une liste. Sans mouvement si animations réduites.
class StaggeredReveal extends StatefulWidget {
  const StaggeredReveal({
    super.key,
    required this.gate,
    required this.index,
    required this.child,
  });

  static const int maxAnimated = 12;
  static const Duration itemDuration = Duration(milliseconds: 220);
  static const Duration step = Duration(milliseconds: 30);

  final StaggerGate gate;
  final int index;
  final Widget child;

  @override
  State<StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<StaggeredReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _progress;
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final animate =
        widget.index < StaggeredReveal.maxAnimated &&
        !MediaQuery.disableAnimationsOf(context) &&
        widget.gate.shouldAnimate();
    if (!animate) return;

    final delay = StaggeredReveal.step * widget.index;
    final total = delay + StaggeredReveal.itemDuration;
    final controller = AnimationController(vsync: this, duration: total);
    _controller = controller;
    _progress = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: const Cubic(0.16, 1, 0.3, 1),
      ),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    if (progress == null) return widget.child;
    return AnimatedBuilder(
      animation: progress,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: progress.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - progress.value)),
          child: child,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Route du lecteur (ADR-0004, D1) : fondu sur noir et légère mise à
/// l'échelle `0,98 → 1`, sans le flash clair d'un glissement Material.
class ReaderRoute<T> extends PageRouteBuilder<T> {
  ReaderRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: _transition,
      );

  static Widget _transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    final scale = Tween<double>(begin: 0.98, end: 1).animate(
      CurvedAnimation(parent: animation, curve: const Cubic(0.16, 1, 0.3, 1)),
    );
    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: ColoredBox(color: Colors.black, child: child),
      ),
    );
  }
}

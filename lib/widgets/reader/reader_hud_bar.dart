import 'package:flutter/material.dart';

/// Barre haute ou basse du HUD : fondu + glissement `200 ms` sans relayout,
/// inerte et exclue de TalkBack une fois masquée.
class ReaderHudBar extends StatelessWidget {
  const ReaderHudBar({
    super.key,
    required this.visible,
    required this.hiddenOffset,
    required this.fromTop,
    required this.padding,
    required this.child,
  });

  final bool visible;
  final Offset hiddenOffset;
  final bool fromTop;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : hiddenOffset,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: duration,
            curve: Curves.easeOut,
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: fromTop
                        ? Alignment.topCenter
                        : Alignment.bottomCenter,
                    end: fromTop ? Alignment.bottomCenter : Alignment.topCenter,
                    colors: const [
                      Color(0xE6000000),
                      Color(0x99000000),
                      Color(0x00000000),
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

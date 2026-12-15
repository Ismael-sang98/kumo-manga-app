import 'package:flutter/material.dart';

/// Indicateurs de pagination du Hero *À la une* (pastille active allongée).
class SpotlightPageDots extends StatelessWidget {
  const SpotlightPageDots({
    super.key,
    required this.count,
    required this.active,
    required this.animate,
  });

  final int count;
  final int active;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Diapositive ${active + 1} sur $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(count, (index) {
          final isActive = index == active;
          return AnimatedContainer(
            duration: animate
                ? const Duration(milliseconds: 300)
                : Duration.zero,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: isActive ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Badge `+N nouv.` et bouton **Reprendre** de `ContinueReadingCard`.
class ContinueReadingNewBadge extends StatelessWidget {
  const ContinueReadingNewBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '$count nouveaux chapitres',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(
            '+$count nouv.',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class ContinueReadingResumeButton extends StatelessWidget {
  const ContinueReadingResumeButton({
    super.key,
    required this.isResuming,
    required this.title,
    required this.onResume,
  });

  final bool isResuming;
  final String title;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Reprendre la lecture de $title',
      child: FilledButton.icon(
        onPressed: isResuming ? null : onResume,
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.compact,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        icon: isResuming
            ? SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            : const Icon(Icons.play_arrow_rounded, size: 18),
        label: const Text('Reprendre'),
      ),
    );
  }
}

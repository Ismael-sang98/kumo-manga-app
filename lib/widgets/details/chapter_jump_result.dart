import 'package:flutter/material.dart';

/// Chapitre trouvé par le saut rapide, mis en évidence sous la barre
/// d'outils (évite un défilement approximatif dans une longue liste).
class ChapterJumpResult extends StatelessWidget {
  const ChapterJumpResult({
    super.key,
    required this.child,
    required this.onClear,
  });

  final Widget child;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chapitre trouvé',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Fermer le résultat',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          Padding(padding: const EdgeInsets.only(right: 8), child: child),
        ],
      ),
    );
  }
}

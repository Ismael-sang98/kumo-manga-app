import 'package:flutter/material.dart';

/// Ratio largeur / hauteur moyen d'une page de manga (`1 : 1,42`).
const double kReaderPageAspectRatio = 1 / 1.42;

/// Emplacement d'une page en attente (ADR-0004) : même ratio qu'une page pour
/// que le défilement Webtoon ne « bondisse » pas à l'arrivée de l'image.
class ReaderPagePlaceholder extends StatelessWidget {
  const ReaderPagePlaceholder({super.key, required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: AspectRatio(
        aspectRatio: kReaderPageAspectRatio,
        child: Semantics(
          label: 'Chargement de la page $pageNumber',
          child: ColoredBox(
            color: const Color(0xFF0B0B0F),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Text(
                    '$pageNumber',
                    style: textTheme.displaySmall?.copyWith(
                      color: Colors.white24,
                      fontWeight: FontWeight.w300,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  width: 56,
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: Colors.white38,
                    backgroundColor: Colors.white10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Page illisible (réseau ou fichier local) avec reprise.
class ReaderPageError extends StatelessWidget {
  const ReaderPageError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: kReaderPageAspectRatio,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: Colors.white54,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

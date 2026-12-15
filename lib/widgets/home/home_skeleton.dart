import 'package:flutter/material.dart';

/// Squelette statique de chargement (Hero + rail), sans animation parasite.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final block = Theme.of(context).colorScheme.surfaceContainer;
    Widget box(double width, double height, double radius) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: block,
        borderRadius: BorderRadius.circular(radius),
      ),
    );

    return Semantics(
      label: 'Chargement de la vitrine',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(double.infinity, 236, 16),
            const SizedBox(height: 28),
            box(160, 20, 6),
            const SizedBox(height: 12),
            // Rail statique rogné au bord de l'écran : jamais de débordement,
            // quelle que soit la largeur (téléphone compact, paysage, tablette).
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 6,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, _) => Align(
                  alignment: Alignment.topCenter,
                  child: box(112, 168, 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

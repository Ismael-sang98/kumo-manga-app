import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Nuage du logo Kumo (雲) en vecteur, à l'identique de `asset/logo.png`
/// (relevé sur la grille 1024 px), pour animer chaque bouffée séparément.
///
/// Coordonnées normalisées sur la largeur du nuage : hauteur = 0.6607 × largeur.
class KumoCloudPainter extends CustomPainter {
  KumoCloudPainter({
    required this.breath,
    required this.glow,
    required this.topColor,
    required this.bottomColor,
    required this.glowColor,
  }) : super(repaint: Listenable.merge([breath, glow]));

  /// Progression 0 → 1 de la vague de respiration (gauche → haut → droite).
  final Animation<double> breath;

  /// Intensité 0 → 1 du halo derrière le nuage.
  final Animation<double> glow;
  final Color topColor;
  final Color bottomColor;
  final Color glowColor;

  static const double aspectRatio = 1 / 0.6607;
  static const double _flatBottom = 0.6607;

  // (centre x, centre y, rayon, pic de la vague sur [0, 1]).
  static const List<(double, double, double, double)> _puffs = [
    (0.2232, 0.4375, 0.2232, 0.30),
    (0.5179, 0.3036, 0.3036, 0.50),
    (0.7946, 0.4554, 0.2054, 0.70),
  ];

  /// Gonflement d'une bouffée : bosse sinusoïdale centrée sur [peak].
  static double inflation(double t, double peak) {
    const halfWidth = 0.30;
    final distance = (t - peak).abs();
    if (distance >= halfWidth) return 0;
    return math.cos(distance / halfWidth * math.pi / 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cloudRect = Offset.zero & Size(w, w * _flatBottom);

    final glowValue = glow.value;
    if (glowValue > 0) {
      final center = cloudRect.center;
      final radius = w * (0.55 + 0.35 * glowValue);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              glowColor.withValues(alpha: 0.30 * glowValue),
              glowColor.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    // Un seul shader en coordonnées du nuage : les formes superposées se
    // fondent sans couture, comme dans le logo.
    final fill = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, bottomColor],
      ).createShader(cloudRect);

    canvas.save();
    // La base du nuage reste plate même quand les bouffées gonflent.
    canvas.clipRect(Rect.fromLTRB(-w, -w, w * 2, w * _flatBottom));
    canvas.drawRect(Rect.fromLTRB(0.2232 * w, 0.3929 * w, 0.7946 * w, w), fill);
    for (final (cx, cy, r, peak) in _puffs) {
      final scale = 1 + 0.07 * inflation(breath.value, peak);
      canvas.drawCircle(Offset(cx * w, cy * w), r * w * scale, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(KumoCloudPainter oldDelegate) =>
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.breath != breath ||
      oldDelegate.glow != glow;
}

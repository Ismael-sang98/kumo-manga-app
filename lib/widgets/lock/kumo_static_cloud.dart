import 'package:flutter/material.dart';
import 'package:manga_app/widgets/launch/kumo_cloud_painter.dart';
import 'package:manga_app/widgets/launch/kumo_launch_mark.dart';

/// Fond nuit du splash natif (`flutter_native_splash.color`).
const Color kumoNightBackground = Color(0xFF051424);

/// Nuage Kumo immobile, à la taille et aux couleurs du splash natif.
class KumoStaticCloud extends StatelessWidget {
  const KumoStaticCloud({super.key});

  static const Animation<double> _still = AlwaysStoppedAnimation<double>(0);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(KumoLaunchMark.cloudWidth, KumoLaunchMark.cloudHeight),
        painter: KumoCloudPainter(
          breath: _still,
          glow: _still,
          topColor: const Color(0xFFD2BFFF),
          bottomColor: const Color(0xFFA985FF),
          glowColor: const Color(0xFFA078FF),
        ),
      ),
    );
  }
}

/// Voile opaque (aperçu des récentes, chargement des réglages du verrou).
class KumoPrivacyVeil extends StatelessWidget {
  const KumoPrivacyVeil({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: kumoNightBackground,
      child: Center(child: KumoStaticCloud()),
    );
  }
}

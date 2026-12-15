import 'package:flutter/material.dart';
import 'package:manga_app/widgets/launch/kumo_cloud_painter.dart';

/// Marque de lancement : nuage vectoriel centré exactement comme le splash
/// natif, mot-symbole « Kumo » révélé lettre à lettre en dessous.
class KumoLaunchMark extends StatelessWidget {
  const KumoLaunchMark({
    super.key,
    required this.breath,
    required this.glow,
    required this.letters,
  });

  final Animation<double> breath;
  final Animation<double> glow;

  /// Une animation de révélation par lettre de [word].
  final List<Animation<double>> letters;

  static const String word = 'Kumo';
  static const double cloudWidth = 148;
  static const double cloudHeight = cloudWidth / KumoCloudPainter.aspectRatio;
  static const double wordGap = 18;
  static const double wordHeight = 44;

  @override
  Widget build(BuildContext context) {
    final wordStyle = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
      height: 1.2,
      color: const Color(0xFFd0bcff),
    );
    // Le nuage seul occupe le centre ; le mot déborde dessous sans le décaler.
    return Center(
      child: SizedBox(
        width: 220,
        height: cloudHeight,
        child: OverflowBox(
          maxHeight: double.infinity,
          alignment: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: const Size(cloudWidth, cloudHeight),
                  painter: KumoCloudPainter(
                    breath: breath,
                    glow: glow,
                    topColor: const Color(0xFFD2BFFF),
                    bottomColor: const Color(0xFFA985FF),
                    glowColor: const Color(0xFFa078ff),
                  ),
                ),
              ),
              const SizedBox(height: wordGap),
              SizedBox(
                height: wordHeight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < word.length; i++)
                      FadeTransition(
                        opacity: letters[i],
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.35),
                            end: Offset.zero,
                          ).animate(letters[i]),
                          child: Text(word[i], style: wordStyle),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

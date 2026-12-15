import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/reader_settings.dart';

/// Action du bas du HUD : icône + libellé, cible `64 × 48 dp`, infobulle.
class ReaderHudAction extends StatelessWidget {
  const ReaderHudAction({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? Colors.white30 : Colors.white;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: onTap == null ? Colors.white30 : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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

/// Pastille du sens de lecture (`RTL` / `LTR` / `Webtoon`).
class ReaderModeBadge extends StatelessWidget {
  const ReaderModeBadge({super.key, required this.direction});

  final ReadingDirection direction;

  static String labelFor(ReadingDirection direction) => switch (direction) {
    ReadingDirection.rtl => 'RTL',
    ReadingDirection.ltr => 'LTR',
    ReadingDirection.webtoon => 'Webtoon',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        labelFor(direction),
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Curseur de pages avec numéros en chiffres tabulaires.
class ReaderPageSlider extends StatelessWidget {
  const ReaderPageSlider({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.onChanged,
    this.onChangeEnd,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final max = totalPages <= 1 ? 1.0 : totalPages.toDouble();
    const numbers = TextStyle(
      fontSize: 12,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            '$currentPage',
            textAlign: TextAlign.center,
            style: numbers.copyWith(color: Colors.white),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              activeTrackColor: primary,
              inactiveTrackColor: Colors.white24,
              thumbColor: primary,
              overlayColor: primary.withValues(alpha: 0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              valueIndicatorColor: primary,
              showValueIndicator: ShowValueIndicator.onDrag,
            ),
            child: Slider(
              value: currentPage.toDouble().clamp(1.0, max),
              min: 1,
              max: max,
              divisions: totalPages > 1 ? totalPages - 1 : null,
              label: 'Page $currentPage',
              semanticFormatterCallback: (value) =>
                  'Page ${value.round()} sur $totalPages',
              onChanged: totalPages > 1 ? onChanged : null,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$totalPages',
            textAlign: TextAlign.center,
            style: numbers.copyWith(color: Colors.white70),
          ),
        ),
      ],
    );
  }
}

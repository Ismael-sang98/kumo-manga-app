import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/theme/app_theme.dart';

class MangaSynopsisSection extends StatefulWidget {
  const MangaSynopsisSection({super.key, required this.manga});

  final AnilistManga manga;

  @override
  State<MangaSynopsisSection> createState() => _MangaSynopsisSectionState();
}

class _MangaSynopsisSectionState extends State<MangaSynopsisSection> {
  bool _isExpanded = false;

  Color get _statusColor => switch (widget.manga.status) {
    'RELEASING' => const Color(0xFF4CAF50),
    'HIATUS' => const Color(0xFFFF9800),
    'CANCELLED' => const Color(0xFFF44336),
    _ => const Color(0xFF9E9E9E),
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppThemeExtension>();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : (ext?.durationComponent ?? const Duration(milliseconds: 220));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.manga.genres.take(4).map((genre) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  genre,
                  style: TextStyle(color: colorScheme.onSurface, fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (widget.manga.formatLabel.isNotEmpty)
                _MetaBadge(
                  text: widget.manga.formatLabel,
                  bg: colorScheme.primary.withValues(alpha: 0.15),
                  fg: colorScheme.primary,
                ),
              if (widget.manga.statusLabel.isNotEmpty)
                _MetaBadge(
                  text: widget.manga.statusLabel,
                  bg: _statusColor.withValues(alpha: 0.15),
                  fg: _statusColor,
                ),
              if (widget.manga.startYear != null)
                _MetaBadge(
                  text: 'Debut ${widget.manga.startYear}',
                  bg: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  fg: colorScheme.onSurfaceVariant,
                ),
              if (widget.manga.chapters != null)
                _MetaBadge(
                  text: '${widget.manga.chapters} ch.',
                  bg: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                  fg: colorScheme.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedCrossFade(
                  duration: duration,
                  sizeCurve: ext?.defaultCurve ?? Curves.easeOutCubic,
                  crossFadeState: _isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Text(
                    widget.manga.description,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondChild: Text(
                    widget.manga.description,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      _isExpanded ? 'Voir moins' : 'Lire plus',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: colorScheme.primary,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/theme/app_theme.dart';

class SourceLanguageBar extends StatelessWidget {
  const SourceLanguageBar({
    super.key,
    required this.activeSourceId,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onFixMatch,
    this.availableSourceIds = const <String>[
      KumoDatabase.animeSamaSourceId,
      KumoDatabase.mangadexSourceId,
    ],
    this.onSourceChanged,
    this.matchedTitle,
    this.isLanguageFallback = false,
    this.isVerifiedAnilistId = false,
    this.onResetAssociation,
  });

  final String activeSourceId;
  final MangaLanguage selectedLanguage;
  final ValueChanged<MangaLanguage> onLanguageChanged;
  final VoidCallback onFixMatch;
  final List<String> availableSourceIds;
  final ValueChanged<String>? onSourceChanged;
  final String? matchedTitle;
  final bool isLanguageFallback;
  final bool isVerifiedAnilistId;
  final VoidCallback? onResetAssociation;

  static String _label(String id) => switch (id) {
    KumoDatabase.animeSamaSourceId => 'Anime-Sama',
    KumoDatabase.mangadexSourceId => 'MangaDex',
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppThemeExtension>();
    final tt = Theme.of(context).textTheme;
    final warn = ext?.warning ?? cs.secondary;
    final ok = ext?.success ?? cs.primary;
    final titleStyle = tt.labelLarge?.copyWith(
      color: cs.onSurface,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dns_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              if (availableSourceIds.length > 1 && onSourceChanged != null)
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('source-selector-dropdown'),
                    value: availableSourceIds.contains(activeSourceId)
                        ? activeSourceId
                        : availableSourceIds.first,
                    isDense: true,
                    style: titleStyle,
                    items: availableSourceIds
                        .map(
                          (id) => DropdownMenuItem(
                            value: id,
                            child: Text(_label(id)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (v) {
                      if (v != null && v != activeSourceId) onSourceChanged!(v);
                    },
                  ),
                )
              else
                Text(_label(activeSourceId), style: titleStyle),
              const Spacer(),
              SegmentedButton<MangaLanguage>(
                key: const ValueKey('source-language-segmented'),
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  minimumSize: WidgetStatePropertyAll(Size(48, 36)),
                ),
                segments: const [
                  ButtonSegment(value: MangaLanguage.vf, label: Text('VF')),
                  ButtonSegment(value: MangaLanguage.va, label: Text('VA')),
                ],
                selected: {selectedLanguage},
                onSelectionChanged: (s) {
                  if (s.isNotEmpty) onLanguageChanged(s.first);
                },
              ),
              if (onResetAssociation != null)
                IconButton(
                  key: const ValueKey('reset-source-association-button'),
                  tooltip: 'Réinitialiser l’association',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: Icon(
                    Icons.link_off_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                  onPressed: onResetAssociation,
                ),
              IconButton(
                key: const ValueKey('fix-source-match-button'),
                tooltip: 'Corriger la correspondance',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.tune_rounded, color: cs.primary),
                onPressed: onFixMatch,
              ),
            ],
          ),
          if (isLanguageFallback)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                key: const ValueKey('va-fallback-badge'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: warn.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.translate_rounded, size: 14, color: warn),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'VF indisponible · Lecture en VA',
                        style: tt.labelSmall?.copyWith(
                          color: warn,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (matchedTitle != null && matchedTitle!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  if (isVerifiedAnilistId) ...[
                    Icon(Icons.verified_rounded, size: 14, color: ok),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      'Associé à : $matchedTitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

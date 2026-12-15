import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/home_showcase.dart';
import 'package:manga_app/theme/app_theme.dart';

/// Pilules de portée rapide *Tout / En cours / Manga / Manhwa* (`S-02A`).
class HomeScopePillsBar extends StatelessWidget {
  const HomeScopePillsBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final HomeScope selected;
  final ValueChanged<HomeScope> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: HomeScope.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final scope = HomeScope.values[index];
          return _ScopePill(
            scope: scope,
            isSelected: scope == selected,
            onTap: () => onSelected(scope),
          );
        },
      ),
    );
  }
}

class _ScopePill extends StatelessWidget {
  const _ScopePill({
    required this.scope,
    required this.isSelected,
    required this.onTap,
  });

  final HomeScope scope;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppThemeExtension>();
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ext?.durationComponent ?? const Duration(milliseconds: 200);
    final curve = ext?.defaultCurve ?? Curves.easeOutCubic;
    final foreground = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Portée ${scope.label}',
      excludeSemantics: true,
      child: Center(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: duration,
              curve: curve,
              constraints: const BoxConstraints(minHeight: 40, minWidth: 48),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: curve,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: 0.1,
                ),
                child: Text(scope.label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

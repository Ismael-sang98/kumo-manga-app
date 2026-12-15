import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:manga_app/theme/app_theme.dart';

class GlassSurface extends StatelessWidget {
  final Widget child;
  final double? sigmaX;
  final double? sigmaY;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool borderTopOnly;

  const GlassSurface({
    super.key,
    required this.child,
    this.sigmaX,
    this.sigmaY,
    this.borderRadius,
    this.padding,
    this.margin,
    this.borderTopOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).extension<AppThemeExtension>();
    final radius = borderRadius ?? theme?.radiusCard ?? 12.0;
    final bx = sigmaX ?? theme?.blurNormal ?? 14.0;
    final by = sigmaY ?? theme?.blurNormal ?? 14.0;
    final glassColor =
        theme?.glassSurface ?? colorScheme.surface.withValues(alpha: 0.72);
    final borderColor =
        theme?.glassBorder ?? colorScheme.outlineVariant.withValues(alpha: 0.2);

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: glassColor,
        borderRadius: borderTopOnly ? null : BorderRadius.circular(radius),
        border: borderTopOnly
            ? Border(top: BorderSide(color: borderColor))
            : Border.all(color: borderColor),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );

    if (bx > 0 && by > 0) {
      content = RepaintBoundary(
        child: ClipRRect(
          borderRadius: borderTopOnly
              ? BorderRadius.zero
              : BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: bx, sigmaY: by),
            child: content,
          ),
        ),
      );
    }

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    return content;
  }
}

import 'package:flutter/material.dart';

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  // Surfaces
  final Color surfaceElevated;
  final Color glassSurface;
  final Color glassBorder;
  final Color primaryAccent;
  final Color secondaryText;

  // States
  final Color success;
  final Color warning;
  final Color error;
  final Color offline;

  // Blurs
  final double blurLight;
  final double blurNormal;
  final double blurHeavy;

  // Animations
  final Duration durationMicro;
  final Duration durationComponent;
  final Duration durationNavigation;
  final Curve defaultCurve;

  // Radii
  final double radiusCard;
  final double radiusModal;

  const AppThemeExtension({
    required this.surfaceElevated,
    required this.glassSurface,
    required this.glassBorder,
    required this.primaryAccent,
    required this.secondaryText,
    required this.success,
    required this.warning,
    required this.error,
    required this.offline,
    this.blurLight = 8.0,
    this.blurNormal = 14.0,
    this.blurHeavy = 20.0,
    this.durationMicro = const Duration(milliseconds: 150),
    this.durationComponent = const Duration(milliseconds: 200),
    this.durationNavigation = const Duration(milliseconds: 300),
    this.defaultCurve = Curves.easeOutCubic,
    this.radiusCard = 12.0,
    this.radiusModal = 20.0,
  });

  @override
  AppThemeExtension copyWith({
    Color? surfaceElevated,
    Color? glassSurface,
    Color? glassBorder,
    Color? primaryAccent,
    Color? secondaryText,
    Color? success,
    Color? warning,
    Color? error,
    Color? offline,
    double? blurLight,
    double? blurNormal,
    double? blurHeavy,
    Duration? durationMicro,
    Duration? durationComponent,
    Duration? durationNavigation,
    Curve? defaultCurve,
    double? radiusCard,
    double? radiusModal,
  }) {
    return AppThemeExtension(
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      secondaryText: secondaryText ?? this.secondaryText,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      offline: offline ?? this.offline,
      blurLight: blurLight ?? this.blurLight,
      blurNormal: blurNormal ?? this.blurNormal,
      blurHeavy: blurHeavy ?? this.blurHeavy,
      durationMicro: durationMicro ?? this.durationMicro,
      durationComponent: durationComponent ?? this.durationComponent,
      durationNavigation: durationNavigation ?? this.durationNavigation,
      defaultCurve: defaultCurve ?? this.defaultCurve,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusModal: radiusModal ?? this.radiusModal,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      offline: Color.lerp(offline, other.offline, t)!,
      blurLight: (blurLight + (other.blurLight - blurLight) * t),
      blurNormal: (blurNormal + (other.blurNormal - blurNormal) * t),
      blurHeavy: (blurHeavy + (other.blurHeavy - blurHeavy) * t),
      durationMicro:
          durationMicro, // duration is not easily lerpable without custom logic, keep original
      durationComponent: durationComponent,
      durationNavigation: durationNavigation,
      defaultCurve: defaultCurve,
      radiusCard: (radiusCard + (other.radiusCard - radiusCard) * t),
      radiusModal: (radiusModal + (other.radiusModal - radiusModal) * t),
    );
  }
}

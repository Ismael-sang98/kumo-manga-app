/// Verrouillage de l'application (ADR-0003).
library;

/// Issue normalisée d'une demande d'authentification au système Android.
enum AppLockAuthResult { success, canceled, failed, unavailable, lockedOut }

/// État courant du verrou.
enum AppLockState { unlocked, locked, authenticating }

/// Durée en arrière-plan au-delà de laquelle Kumo se reverrouille.
enum AppLockRelockDelay {
  immediate(Duration.zero, 'Immédiatement'),
  oneMinute(Duration(minutes: 1), 'Après 1 min'),
  fiveMinutes(Duration(minutes: 5), 'Après 5 min'),
  fifteenMinutes(Duration(minutes: 15), 'Après 15 min');

  const AppLockRelockDelay(this.duration, this.label);

  final Duration duration;
  final String label;

  static const AppLockRelockDelay defaultDelay = oneMinute;

  /// Valeur persistée `app_lock_relock_delay_seconds` ; inconnue → défaut.
  static AppLockRelockDelay fromSeconds(int? seconds) {
    for (final delay in values) {
      if (delay.duration.inSeconds == seconds) return delay;
    }
    return defaultDelay;
  }
}

/// Formule 7 (`01_PRD.md`) : reverrouillage au retour d'arrière-plan.
abstract final class AppLockPolicy {
  static bool shouldLockOnResume({
    required bool isEnabled,
    required DateTime? pausedAt,
    required DateTime now,
    required AppLockRelockDelay delay,
  }) {
    if (!isEnabled || pausedAt == null) return false;
    final away = now.difference(pausedAt);
    // Horloge reculée : on verrouille par sécurité.
    if (away.isNegative) return true;
    return away >= delay.duration;
  }
}

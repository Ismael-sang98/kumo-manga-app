import 'package:flutter/widgets.dart';
import 'package:manga_app/data/platform/biometric_auth_adapter.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/domain/models/app_lock.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verrouillage de l'application (ADR-0003) : état, cycle de vie Android et
/// persistance des réglages (`app_settings`, miroir `SharedPreferences`).
class AppLockController extends ChangeNotifier with WidgetsBindingObserver {
  AppLockController({
    required this.auth,
    required this.privacy,
    this.repository,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    WidgetsBinding.instance.addObserver(this);
    initialized = _load();
  }

  static const String enabledKey = 'app_lock_enabled';
  static const String relockDelayKey = 'app_lock_relock_delay_seconds';
  static const String promptShownKey = 'app_lock_prompt_shown';

  final BiometricAuthAdapter auth;
  final PrivacyScreenAdapter privacy;
  final SettingsRepository? repository;
  final DateTime Function() _clock;

  late final Future<void> initialized;
  SharedPreferences? _preferences;
  bool _disposed = false;

  bool _ready = false;
  bool _enabled = false;
  bool _promptShown = false;
  AppLockRelockDelay _delay = AppLockRelockDelay.defaultDelay;
  AppLockState _state = AppLockState.unlocked;
  AppLockAuthResult? _lastResult;
  DateTime? _pausedAt;
  bool _authInFlight = false;
  bool _nativeRecentsHidden = false;
  bool _privacyVeil = false;

  /// Faux tant que les réglages ne sont pas lus : l'interface reste masquée.
  bool get isReady => _ready;
  bool get isEnabled => _enabled;
  bool get promptShown => _promptShown;
  AppLockRelockDelay get relockDelay => _delay;
  AppLockState get state => _state;
  AppLockAuthResult? get lastResult => _lastResult;
  bool get isLocked => _state != AppLockState.unlocked;

  /// Voile des récentes quand Android ne sait pas masquer l'aperçu (< 13).
  bool get showPrivacyVeil => _privacyVeil;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _preferences = prefs;
    _enabled = prefs.getBool(enabledKey) ?? false;
    _promptShown = prefs.getBool(promptShownKey) ?? false;
    _delay = AppLockRelockDelay.fromSeconds(prefs.getInt(relockDelayKey));
    if (_enabled) {
      _state = AppLockState.locked;
      _nativeRecentsHidden = await privacy.setRecentsHidden(true);
    }
    _ready = true;
    _notify();
  }

  Future<bool> isAvailable() => auth.isAvailable();

  Future<AppLockAuthResult> _authenticate(String reason) async {
    _authInFlight = true;
    try {
      final result = await auth.authenticate(reason: reason);
      _lastResult = result;
      return result;
    } finally {
      _authInFlight = false;
    }
  }

  /// Demande au système de déverrouiller (empreinte, repli code du téléphone).
  Future<AppLockAuthResult> unlock() async {
    if (_state != AppLockState.locked) {
      return _lastResult ?? AppLockAuthResult.success;
    }
    _state = AppLockState.authenticating;
    _notify();
    final result = await _authenticate('Déverrouillez Kumo');
    _state = result == AppLockAuthResult.success
        ? AppLockState.unlocked
        : AppLockState.locked;
    _pausedAt = null;
    _notify();
    return result;
  }

  /// Activation : exige une authentification réussie.
  Future<AppLockAuthResult> enable() async {
    final result = await _authenticate('Confirmez pour verrouiller Kumo');
    if (result == AppLockAuthResult.success) {
      _enabled = true;
      await _persistBool(enabledKey, true);
      _nativeRecentsHidden = await privacy.setRecentsHidden(true);
      _notify();
    }
    return result;
  }

  /// Désactivation : authentification requise, sauf si le système a déclaré
  /// l'authentification indisponible (ADR-0003 §4).
  Future<AppLockAuthResult> disable() async {
    final systemLockGone =
        _lastResult == AppLockAuthResult.unavailable &&
        !await auth.isAvailable();
    final result = systemLockGone
        ? AppLockAuthResult.success
        : await _authenticate('Confirmez pour désactiver le verrouillage');
    if (result == AppLockAuthResult.success) {
      _enabled = false;
      _state = AppLockState.unlocked;
      _privacyVeil = false;
      await _persistBool(enabledKey, false);
      await privacy.setRecentsHidden(false);
      _nativeRecentsHidden = false;
      _notify();
    }
    return result;
  }

  Future<void> setRelockDelay(AppLockRelockDelay delay) async {
    _delay = delay;
    _notify();
    await _preferences?.setInt(relockDelayKey, delay.duration.inSeconds);
    await repository?.setString(relockDelayKey, '${delay.duration.inSeconds}');
  }

  Future<void> markPromptShown() async {
    if (_promptShown) return;
    _promptShown = true;
    await _persistBool(promptShownKey, true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Le dialogue biométrique / l'écran du code déclenchent eux-mêmes ces
    // transitions : on les ignore pendant une authentification.
    if (_authInFlight || !_enabled) return;
    switch (state) {
      case AppLifecycleState.inactive:
        if (!_nativeRecentsHidden && !_privacyVeil) {
          _privacyVeil = true;
          _notify();
        }
      case AppLifecycleState.paused:
        _pausedAt ??= _clock();
      case AppLifecycleState.resumed:
        final lock = AppLockPolicy.shouldLockOnResume(
          isEnabled: _enabled,
          pausedAt: _pausedAt,
          now: _clock(),
          delay: _delay,
        );
        _pausedAt = null;
        _privacyVeil = false;
        if (lock) _state = AppLockState.locked;
        _notify();
      case AppLifecycleState.hidden || AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _persistBool(String key, bool value) async {
    await _preferences?.setBool(key, value);
    await repository?.setString(key, '$value');
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

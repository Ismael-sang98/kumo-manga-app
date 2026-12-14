import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over legacy `SharedPreferences` storage so
/// `LegacyMigrationService` stays pure Dart and deterministically testable.
abstract interface class LegacyPreferencesStore {
  bool containsKey(String key);
  String? getString(String key);
  List<String>? getStringList(String key);
  bool? getBool(String key);
  int? getInt(String key);
  double? getDouble(String key);
  Future<bool> remove(String key);
}

class SharedPreferencesLegacyStore implements LegacyPreferencesStore {
  const SharedPreferencesLegacyStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  bool containsKey(String key) => _preferences.containsKey(key);

  @override
  String? getString(String key) => _preferences.getString(key);

  @override
  List<String>? getStringList(String key) => _preferences.getStringList(key);

  @override
  bool? getBool(String key) => _preferences.getBool(key);

  @override
  int? getInt(String key) => _preferences.getInt(key);

  @override
  double? getDouble(String key) => _preferences.getDouble(key);

  @override
  Future<bool> remove(String key) => _preferences.remove(key);
}

class MemoryLegacyPreferencesStore implements LegacyPreferencesStore {
  MemoryLegacyPreferencesStore([Map<String, Object>? initialValues])
    : _values = Map<String, Object>.of(initialValues ?? const {});

  final Map<String, Object> _values;

  Map<String, Object> get values => Map<String, Object>.unmodifiable(_values);

  @override
  bool containsKey(String key) => _values.containsKey(key);

  @override
  String? getString(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  @override
  List<String>? getStringList(String key) {
    final value = _values[key];
    if (value is List<String>) return List<String>.of(value);
    if (value is List<Object?>) {
      return value.whereType<String>().toList(growable: false);
    }
    return null;
  }

  @override
  bool? getBool(String key) {
    final value = _values[key];
    return value is bool ? value : null;
  }

  @override
  int? getInt(String key) {
    final value = _values[key];
    return value is int ? value : null;
  }

  @override
  double? getDouble(String key) {
    final value = _values[key];
    return value is num ? value.toDouble() : null;
  }

  @override
  Future<bool> remove(String key) async => _values.remove(key) != null;
}

import 'package:flutter/foundation.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef MangaSourceServiceFactory =
    MangaSamaProvider Function(MangaSourceConfiguration configuration);

enum MangaSourceFeedbackLevel { success, warning, error }

class MangaSourceFeedback {
  const MangaSourceFeedback({
    required this.level,
    required this.message,
    this.normalizedUri,
  });

  final MangaSourceFeedbackLevel level;
  final String message;
  final Uri? normalizedUri;
}

class MangaSourceProvider extends ChangeNotifier {
  MangaSourceProvider({MangaSourceServiceFactory? serviceFactory})
    : _serviceFactory =
          serviceFactory ??
          ((configuration) => MangaSamaProvider(configuration: configuration)) {
    initialized = _load();
  }

  static const preferencesKey = 'manga_source_base_url_v1';

  final MangaSourceServiceFactory _serviceFactory;

  late final Future<void> initialized;
  MangaSourceConfiguration _configuration = MangaSourceConfiguration.defaults();
  MangaSamaProvider? _service;
  MangaSourceFeedback? _feedback;
  bool _isInitialized = false;
  bool _isTesting = false;
  bool _isSaving = false;
  bool _disposed = false;
  int _serviceGeneration = 0;

  MangaSourceConfiguration get configuration => _configuration;
  Uri get activeBaseUri => _configuration.baseUri;
  MangaSamaProvider? get service => _service;
  MangaSourceFeedback? get feedback => _feedback;
  bool get isInitialized => _isInitialized;
  bool get isTesting => _isTesting;
  bool get isSaving => _isSaving;
  bool get isBusy => _isTesting || _isSaving;
  int get serviceGeneration => _serviceGeneration;

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedValue = preferences.getString(preferencesKey);
      final configuration = savedValue == null
          ? MangaSourceConfiguration.defaults()
          : MangaSourceConfiguration.fromInput(savedValue);
      _activate(configuration);
    } on MangaSourceValidationException catch (error) {
      _activate(MangaSourceConfiguration.defaults());
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.warning,
        message:
            'L’adresse enregistrée était invalide. La source par défaut est utilisée : ${error.message}',
        normalizedUri: _configuration.baseUri,
      );
    } catch (error) {
      _activate(MangaSourceConfiguration.defaults());
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.warning,
        message:
            'Impossible de charger la source enregistrée. La source par défaut est utilisée.',
        normalizedUri: _configuration.baseUri,
      );
      debugPrint('Manga source configuration load failed: $error');
    } finally {
      _isInitialized = true;
      _safeNotifyListeners();
    }
  }

  Future<MangaSourceTestResult?> testConnection(String input) async {
    if (isBusy) return null;

    final MangaSourceConfiguration candidate;
    try {
      candidate = MangaSourceConfiguration.fromInput(input);
    } on MangaSourceValidationException catch (error) {
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.error,
        message: error.message,
      );
      _safeNotifyListeners();
      return null;
    }

    _isTesting = true;
    _feedback = null;
    _safeNotifyListeners();
    MangaSamaProvider? temporaryService;
    try {
      temporaryService = _serviceFactory(candidate);
      final result = await temporaryService.testConnection();
      _feedback = MangaSourceFeedback(
        level: result.isSuccess
            ? MangaSourceFeedbackLevel.success
            : MangaSourceFeedbackLevel.warning,
        message: result.isSuccess
            ? result.message
            : '${result.message} Vous pouvez enregistrer quand même si cette panne est temporaire.',
        normalizedUri: result.normalizedUri,
      );
      return result;
    } catch (error) {
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.warning,
        message:
            'Le test a échoué de façon inattendue. Vous pouvez enregistrer quand même.',
        normalizedUri: candidate.baseUri,
      );
      debugPrint('Manga source test failed: $error');
      return null;
    } finally {
      temporaryService?.close();
      _isTesting = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> save(String input) async {
    if (isBusy) return false;

    final MangaSourceConfiguration candidate;
    try {
      candidate = MangaSourceConfiguration.fromInput(input);
    } on MangaSourceValidationException catch (error) {
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.error,
        message: error.message,
      );
      _safeNotifyListeners();
      return false;
    }

    _isSaving = true;
    _feedback = null;
    _safeNotifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        preferencesKey,
        candidate.baseUri.toString(),
      );
      if (!saved) throw StateError('SharedPreferences refused the write.');
      _activate(candidate);
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.success,
        message: 'Source active : ${candidate.baseUri}',
        normalizedUri: candidate.baseUri,
      );
      return true;
    } catch (error) {
      _feedback = const MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.error,
        message:
            'Impossible d’enregistrer cette adresse. La source précédente reste active.',
      );
      debugPrint('Manga source configuration save failed: $error');
      return false;
    } finally {
      _isSaving = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> restoreDefault() async {
    if (isBusy) return false;
    _isSaving = true;
    _feedback = null;
    _safeNotifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      final removed = await preferences.remove(preferencesKey);
      if (!removed && preferences.containsKey(preferencesKey)) {
        throw StateError('SharedPreferences refused the removal.');
      }
      final defaults = MangaSourceConfiguration.defaults();
      _activate(defaults);
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.success,
        message: 'Adresse par défaut restaurée : ${defaults.baseUri}',
        normalizedUri: defaults.baseUri,
      );
      return true;
    } catch (error) {
      _feedback = const MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.error,
        message:
            'Impossible de restaurer l’adresse. La source précédente reste active.',
      );
      debugPrint('Manga source default restore failed: $error');
      return false;
    } finally {
      _isSaving = false;
      _safeNotifyListeners();
    }
  }

  void _activate(MangaSourceConfiguration configuration) {
    final previousService = _service;
    final nextService = _serviceFactory(configuration);
    _configuration = configuration;
    _service = nextService;
    _serviceGeneration++;
    previousService?.close();
  }

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _service?.close();
    super.dispose();
  }
}

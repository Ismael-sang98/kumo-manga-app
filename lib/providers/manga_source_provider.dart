import 'package:flutter/foundation.dart';
import 'package:manga_app/config/manga_source_configuration.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/repositories/source_repository.dart';
import 'package:manga_app/data/sources/anime_sama_connector.dart';
import 'package:manga_app/data/sources/manga_source_connector.dart';
import 'package:manga_app/data/sources/mangadex_connector.dart';
import 'package:manga_app/domain/models/manual_association.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/domain/services/smart_source_matching_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef MangaSourceServiceFactory =
    MangaSamaProvider Function(MangaSourceConfiguration configuration);

typedef MangaDexConnectorFactory = MangaSourceConnector Function();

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

class ManagedSourceStatus {
  const ManagedSourceStatus({
    required this.sourceId,
    required this.displayName,
    required this.baseUri,
    required this.isEnabled,
    required this.priorityOrder,
    required this.supportsCustomBaseUrl,
  });

  final String sourceId;
  final String displayName;
  final Uri baseUri;
  final bool isEnabled;
  final int priorityOrder;
  final bool supportsCustomBaseUrl;
}

class MangaSourceProvider extends ChangeNotifier {
  MangaSourceProvider({
    MangaSourceServiceFactory? serviceFactory,
    MangaDexConnectorFactory? mangadexFactory,
    SourceRepository? sourceRepository,
    SettingsRepository? settingsRepository,
    SmartSourceMatchingService? matchingService,
  }) : _serviceFactory =
           serviceFactory ??
           ((configuration) => MangaSamaProvider(configuration: configuration)),
       _mangadexFactory = mangadexFactory ?? MangaDexConnector.new,
       // ignore: prefer_initializing_formals
       _sourceRepository = sourceRepository,
       // ignore: prefer_initializing_formals
       _settingsRepository = settingsRepository,
       _matchingService =
           matchingService ?? const SmartSourceMatchingService() {
    initialized = _load();
  }

  static const preferencesKey = 'manga_source_base_url_v1';
  static const _preferredLanguageKey = 'preferred_global_language';
  static const _mangadexEnabledKey = 'source_mangadex_enabled';
  static const _animeSamaEnabledKey = 'source_anime_sama_enabled';
  static const _primarySourceKey = 'primary_source_id';

  final MangaSourceServiceFactory _serviceFactory;
  final MangaDexConnectorFactory _mangadexFactory;
  final SourceRepository? _sourceRepository;
  final SettingsRepository? _settingsRepository;
  final SmartSourceMatchingService _matchingService;

  late final Future<void> initialized;
  MangaSourceConfiguration _configuration = MangaSourceConfiguration.defaults();
  MangaSamaProvider? _service;
  AnimeSamaConnector? _animeSamaConnector;
  MangaSourceConnector? _mangadexConnector;
  MangaSourceFeedback? _feedback;
  MangaLanguage _preferredLanguage = MangaLanguage.vf;
  bool _animeSamaEnabled = true;
  bool _mangadexEnabled = true;
  List<String> _priorityOrder = <String>[
    KumoDatabase.animeSamaSourceId,
    KumoDatabase.mangadexSourceId,
  ];
  bool _isInitialized = false;
  bool _isTesting = false;
  bool _isSaving = false;
  bool _disposed = false;
  int _serviceGeneration = 0;

  MangaSourceConfiguration get configuration => _configuration;
  Uri get activeBaseUri => _configuration.baseUri;
  MangaSamaProvider? get service => _service;
  MangaSourceFeedback? get feedback => _feedback;
  MangaLanguage get preferredLanguage => _preferredLanguage;
  bool get isAnimeSamaEnabled => _animeSamaEnabled;
  bool get isMangadexEnabled => _mangadexEnabled;
  String get primarySourceId => _priorityOrder.first;
  bool get isInitialized => _isInitialized;
  bool get isTesting => _isTesting;
  bool get isSaving => _isSaving;
  bool get isBusy => _isTesting || _isSaving;
  int get serviceGeneration => _serviceGeneration;

  List<MangaSourceConnector> get enabledConnectors {
    final ordered = <MangaSourceConnector>[];
    for (final id in _priorityOrder) {
      if (id == KumoDatabase.animeSamaSourceId &&
          _animeSamaEnabled &&
          _animeSamaConnector != null) {
        ordered.add(_animeSamaConnector!);
      } else if (id == KumoDatabase.mangadexSourceId &&
          _mangadexEnabled &&
          _mangadexConnector != null) {
        ordered.add(_mangadexConnector!);
      }
    }
    return List<MangaSourceConnector>.unmodifiable(ordered);
  }

  List<ManagedSourceStatus> get managedSources {
    final result = <ManagedSourceStatus>[];
    for (var i = 0; i < _priorityOrder.length; i++) {
      final id = _priorityOrder[i];
      if (id == KumoDatabase.animeSamaSourceId) {
        result.add(
          ManagedSourceStatus(
            sourceId: id,
            displayName: 'Anime-Sama',
            baseUri: _configuration.baseUri,
            isEnabled: _animeSamaEnabled,
            priorityOrder: i,
            supportsCustomBaseUrl: true,
          ),
        );
      } else if (id == KumoDatabase.mangadexSourceId) {
        result.add(
          ManagedSourceStatus(
            sourceId: id,
            displayName: 'MangaDex',
            baseUri: Uri.parse(KumoDatabase.defaultMangadexBaseUrl),
            isEnabled: _mangadexEnabled,
            priorityOrder: i,
            supportsCustomBaseUrl: false,
          ),
        );
      }
    }
    return List<ManagedSourceStatus>.unmodifiable(result);
  }

  MangaSourceConnector? connectorById(String sourceId) {
    if (sourceId == KumoDatabase.animeSamaSourceId) return _animeSamaConnector;
    if (sourceId == KumoDatabase.mangadexSourceId) return _mangadexConnector;
    return null;
  }

  Future<void> _load() async {
    try {
      _mangadexConnector ??= _mangadexFactory();

      if (_sourceRepository != null) {
        final configs = await _sourceRepository.getAllConfigurations();
        if (configs.isNotEmpty) {
          _priorityOrder = configs.map((c) => c.sourceId).toList();
          for (final config in configs) {
            if (config.sourceId == KumoDatabase.animeSamaSourceId) {
              _animeSamaEnabled = config.isEnabled;
              _activate(config.configuration);
            } else if (config.sourceId == KumoDatabase.mangadexSourceId) {
              _mangadexEnabled = config.isEnabled;
            }
          }
        }
        if (_settingsRepository != null) {
          _preferredLanguage = await _settingsRepository
              .getPreferredGlobalLanguage();
        }
        if (_service == null) {
          _activate(MangaSourceConfiguration.defaults());
        }
      } else {
        final preferences = await SharedPreferences.getInstance();
        final savedValue = preferences.getString(preferencesKey);
        final configuration = savedValue == null
            ? MangaSourceConfiguration.defaults()
            : MangaSourceConfiguration.fromInput(savedValue);
        _animeSamaEnabled = preferences.getBool(_animeSamaEnabledKey) ?? true;
        _mangadexEnabled = preferences.getBool(_mangadexEnabledKey) ?? true;
        final savedLang = preferences.getString(_preferredLanguageKey);
        _preferredLanguage = savedLang == 'va'
            ? MangaLanguage.va
            : MangaLanguage.vf;
        final savedPrimary = preferences.getString(_primarySourceKey);
        if (savedPrimary == KumoDatabase.mangadexSourceId) {
          _priorityOrder = <String>[
            KumoDatabase.mangadexSourceId,
            KumoDatabase.animeSamaSourceId,
          ];
        }
        _activate(configuration);
      }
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

  Future<SourceMatchResult> resolveManga({
    required AnilistManga manga,
    MangaLanguage? language,
    ManualAssociation? savedAssociation,
    String? preferredSourceId,
  }) async {
    await initialized;
    final connectors = _orderedConnectorsFor(preferredSourceId);
    final effectiveAssociation =
        savedAssociation ??
        await getSavedAssociation(manga.id, sourceId: preferredSourceId);
    return _matchingService.resolve(
      manga: manga,
      connectors: connectors,
      language: language ?? _preferredLanguage,
      savedAssociation: effectiveAssociation,
      preferFirstConnectorStrictly: preferredSourceId != null,
    );
  }

  Future<List<SourceMangaCandidate>> searchManual({
    required String query,
    required MangaLanguage language,
    String? sourceId,
  }) async {
    await initialized;
    final targets = sourceId != null
        ? [if (connectorById(sourceId) != null) connectorById(sourceId)!]
        : enabledConnectors;
    final results = <SourceMangaCandidate>[];
    for (final connector in targets) {
      try {
        results.addAll(
          await connector.search(query: query, language: language),
        );
      } catch (_) {
        // Isolate connector failure so other sources still return candidates.
      }
    }
    return List<SourceMangaCandidate>.unmodifiable(results);
  }

  Future<List<MangaChapter>> findChaptersForCandidate(
    SourceMangaCandidate candidate,
  ) async {
    await initialized;
    final connector = connectorById(candidate.sourceId);
    if (connector == null) {
      throw const MangaProviderException('Source introuvable.');
    }
    return connector.findChapters(candidate);
  }

  Future<ChapterPageBundle> fetchChapterPages(
    MangaChapter chapter, {
    bool forceRefresh = false,
  }) async {
    await initialized;
    final connector = connectorById(chapter.sourceId);
    if (connector == null) {
      return ChapterPageBundle(
        urls: chapter.pageUrls,
        headers: chapter.headers,
      );
    }
    return connector.fetchChapterPages(chapter, forceRefresh: forceRefresh);
  }

  Future<ManualAssociation?> getSavedAssociation(
    int mangaId, {
    String? sourceId,
  }) async {
    final repo = _sourceRepository;
    if (repo == null) return null;
    if (sourceId != null) {
      return repo.getAssociation(mangaId, sourceId);
    }
    final all = await repo.getAssociationsForManga(mangaId);
    return all.where((item) => item.isUserConfirmed).firstOrNull;
  }

  Future<void> saveAssociation(
    int mangaId,
    ManualAssociation association, {
    AnilistManga? manga,
  }) async {
    final repo = _sourceRepository;
    if (repo == null) return;
    await repo.upsertAssociation(
      mangaId: mangaId,
      association: association,
      manga: manga,
    );
  }

  Future<void> deleteAssociation(int mangaId, String sourceId) async {
    final repo = _sourceRepository;
    if (repo == null) return;
    await repo.deleteAssociation(mangaId, sourceId);
  }

  Future<void> deleteAllAssociationsForManga(int mangaId) async {
    final repo = _sourceRepository;
    if (repo == null) return;
    await repo.deleteAssociation(mangaId, KumoDatabase.animeSamaSourceId);
    await repo.deleteAssociation(mangaId, KumoDatabase.mangadexSourceId);
  }

  Future<void> setPreferredLanguage(MangaLanguage language) async {
    _preferredLanguage = language;
    _serviceGeneration++;
    _safeNotifyListeners();
    if (_settingsRepository != null) {
      await _settingsRepository.setPreferredGlobalLanguage(language);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_preferredLanguageKey, language.name);
    }
  }

  Future<void> setSourceEnabled(String sourceId, bool enabled) async {
    // Keep at least one active connector.
    if (!enabled) {
      final otherEnabled = sourceId == KumoDatabase.animeSamaSourceId
          ? _mangadexEnabled
          : _animeSamaEnabled;
      if (!otherEnabled) return;
    }

    if (sourceId == KumoDatabase.animeSamaSourceId) {
      _animeSamaEnabled = enabled;
    } else if (sourceId == KumoDatabase.mangadexSourceId) {
      _mangadexEnabled = enabled;
    } else {
      return;
    }

    _serviceGeneration++;
    _safeNotifyListeners();

    if (_sourceRepository != null) {
      await _sourceRepository.setSourceEnabled(sourceId, enabled);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(
        sourceId == KumoDatabase.animeSamaSourceId
            ? _animeSamaEnabledKey
            : _mangadexEnabledKey,
        enabled,
      );
    }
  }

  Future<void> setPrimarySource(String sourceId) async {
    if (!_priorityOrder.contains(sourceId)) return;
    _priorityOrder = <String>[
      sourceId,
      ..._priorityOrder.where((id) => id != sourceId),
    ];
    _serviceGeneration++;
    _safeNotifyListeners();

    if (_sourceRepository != null) {
      await _sourceRepository.updatePriorityOrder(_priorityOrder);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_primarySourceKey, sourceId);
    }
  }

  Future<MangaSourceTestResult?> testSourceById(String sourceId) async {
    if (isBusy) return null;
    final connector = connectorById(sourceId);
    if (connector == null) return null;

    _isTesting = true;
    _feedback = null;
    _safeNotifyListeners();
    try {
      final result = await connector.testConnection();
      _feedback = MangaSourceFeedback(
        level: result.isSuccess
            ? MangaSourceFeedbackLevel.success
            : MangaSourceFeedbackLevel.warning,
        message: result.message,
        normalizedUri: result.normalizedUri,
      );
      return result;
    } catch (error) {
      _feedback = MangaSourceFeedback(
        level: MangaSourceFeedbackLevel.warning,
        message: 'Le test de ${connector.displayName} a échoué.',
        normalizedUri: connector.configuration.baseUri,
      );
      debugPrint('Source test failed for $sourceId: $error');
      return null;
    } finally {
      _isTesting = false;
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
      if (_sourceRepository != null) {
        await _sourceRepository.updateBaseUrl(
          KumoDatabase.animeSamaSourceId,
          candidate.baseUri.toString(),
        );
      } else {
        final preferences = await SharedPreferences.getInstance();
        final saved = await preferences.setString(
          preferencesKey,
          candidate.baseUri.toString(),
        );
        if (!saved) throw StateError('SharedPreferences refused the write.');
      }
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
      final defaults = MangaSourceConfiguration.defaults();
      if (_sourceRepository != null) {
        await _sourceRepository.updateBaseUrl(
          KumoDatabase.animeSamaSourceId,
          defaults.baseUri.toString(),
        );
      } else {
        final preferences = await SharedPreferences.getInstance();
        final removed = await preferences.remove(preferencesKey);
        if (!removed && preferences.containsKey(preferencesKey)) {
          throw StateError('SharedPreferences refused the removal.');
        }
      }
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

  List<MangaSourceConnector> _orderedConnectorsFor(String? preferredSourceId) {
    final active = enabledConnectors;
    if (preferredSourceId == null) return active;
    final preferred = connectorById(preferredSourceId);
    if (preferred == null) return active;
    return <MangaSourceConnector>[
      preferred,
      ...active.where((c) => c.sourceId != preferredSourceId),
    ];
  }

  void _activate(MangaSourceConfiguration configuration) {
    final previousService = _service;
    final nextService = _serviceFactory(configuration);
    _configuration = configuration;
    _service = nextService;
    _animeSamaConnector = AnimeSamaConnector(provider: nextService);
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
    _mangadexConnector?.close();
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';
import 'package:manga_app/domain/models/taste_profile.dart';
import 'package:manga_app/domain/services/recommendation_engine_service.dart';
import 'package:manga_app/models/anilist_manga.dart';

/// Sources distantes des rails de suggestions (injectées en test).
abstract interface class SuggestionSource {
  /// Candidats populaires pour les genres dominants (vide = démarrage à
  /// froid : tendances).
  Future<List<AnilistManga>> candidatesFor(List<String> topGenres);

  /// Recommandations AniList d'une œuvre (*Parce que tu lis…*).
  Future<List<AnilistManga>> similarTo(int mangaId);
}

/// Rails *Recommandé pour toi* et *Parce que tu lis [Titre]* de l'Accueil.
class HomeSuggestionsProvider extends ChangeNotifier {
  HomeSuggestionsProvider({
    required this.source,
    this.engine = const RecommendationEngineService(),
  });

  static const int railLength = 10;

  final SuggestionSource source;
  final RecommendationEngineService engine;

  List<AnilistManga> _forYou = const <AnilistManga>[];
  List<AnilistManga> _becauseYouRead = const <AnilistManga>[];
  AnilistManga? _seed;
  int _generation = 0;
  bool _disposed = false;

  List<AnilistManga> get forYou => _forYou;
  List<AnilistManga> get becauseYouRead => _becauseYouRead;
  AnilistManga? get seed => _seed;

  /// Recalcule les deux rails ; chaque rail échoue indépendamment (masqué).
  Future<void> load(TasteProfile profile) async {
    final generation = ++_generation;
    final seed = profile.seed;
    final results = await Future.wait<List<AnilistManga>>([
      source
          .candidatesFor(profile.topGenres(2))
          .then(
            (candidates) =>
                engine.rankForYou(profile, candidates, limit: railLength),
          )
          .catchError((Object _) => const <AnilistManga>[]),
      if (seed != null)
        source
            .similarTo(seed.id)
            .then(
              (similar) =>
                  engine.excludeKnown(profile, similar, limit: railLength),
            )
            .catchError((Object _) => const <AnilistManga>[]),
    ]);
    if (generation != _generation || _disposed) return;
    _forYou = results.first;
    _becauseYouRead = results.length > 1 ? results[1] : const <AnilistManga>[];
    // Le rail « Parce que tu lis » ne doit jamais redoubler « Pour toi ».
    final forYouIds = _forYou.map((m) => m.id).toSet();
    _becauseYouRead = _becauseYouRead
        .where((m) => !forYouIds.contains(m.id))
        .toList(growable: false);
    _seed = _becauseYouRead.isEmpty ? null : seed;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

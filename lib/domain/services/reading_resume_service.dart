import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/utils/chapter_sort.dart';

/// Chapitres disponibles hors connexion pour un `mangaId`.
typedef OfflineChaptersLoader = List<MangaChapter> Function(String mangaId);

/// Résolution source (association confirmée prioritaire) d'un manga.
typedef SourceChaptersResolver =
    Future<SourceMatchResult> Function(AnilistManga manga);

/// Résultat d'une tentative de *Reprise 1-clic* depuis l'Accueil.
sealed class ResumeResolution {
  const ResumeResolution();
}

/// Le lecteur peut s'ouvrir directement sur [chapter].
final class ResumeReady extends ResumeResolution {
  const ResumeReady({required this.chapter, required this.chapters});

  final MangaChapter chapter;
  final List<MangaChapter> chapters;
}

/// Raison pour laquelle la reprise directe bascule vers la fiche manga.
enum ResumeFallbackReason {
  /// Aucune progression locale enregistrée.
  noProgress,

  /// Correspondance source non certifiée (`ambiguous` / `none`) : jamais
  /// d'ouverture silencieuse (Verrou 3, seuil `0.92`).
  uncertainMatch,

  /// Le chapitre mémorisé n'existe plus dans la source résolue.
  chapterNotFound,

  /// Source indisponible et chapitre absent des téléchargements.
  sourceUnavailable,
}

/// La reprise directe est impossible : ouvrir `MangaDetailsScreen`.
final class ResumeNeedsDetails extends ResumeResolution {
  const ResumeNeedsDetails(this.reason);

  final ResumeFallbackReason reason;
}

/// Résout le chapitre exact à rouvrir pour la *Reprise 1-clic* (`S-02A` →
/// `S-07`), en privilégiant les chapitres téléchargés (offline-first) et en
/// respectant strictement l'interdiction d'auto-sélection non certifiée.
class ReadingResumeService {
  const ReadingResumeService({
    required this.loadOfflineChapters,
    required this.resolveSource,
  });

  final OfflineChaptersLoader loadOfflineChapters;
  final SourceChaptersResolver resolveSource;

  Future<ResumeResolution> resolve({
    required AnilistManga manga,
    required String? lastChapterId,
    bool completed = false,
  }) async {
    if (lastChapterId == null || lastChapterId.isEmpty) {
      return const ResumeNeedsDetails(ResumeFallbackReason.noProgress);
    }
    final mangaId = manga.id.toString();
    final offline = loadOfflineChapters(mangaId);
    final offlineTarget = _pick(offline, lastChapterId, completed);
    // Chapitre en cours déjà sur disque : ouverture instantanée hors-ligne.
    if (offlineTarget != null && !completed) {
      return ResumeReady(chapter: offlineTarget, chapters: offline);
    }

    final SourceMatchResult result;
    try {
      result = await resolveSource(manga);
    } on Object {
      if (offlineTarget != null) {
        return ResumeReady(chapter: offlineTarget, chapters: offline);
      }
      return const ResumeNeedsDetails(ResumeFallbackReason.sourceUnavailable);
    }

    if (!result.isAutoResolved || result.chapters.isEmpty) {
      if (offlineTarget != null) {
        return ResumeReady(chapter: offlineTarget, chapters: offline);
      }
      return const ResumeNeedsDetails(ResumeFallbackReason.uncertainMatch);
    }
    final target = _pick(result.chapters, lastChapterId, completed);
    if (target == null) {
      return const ResumeNeedsDetails(ResumeFallbackReason.chapterNotFound);
    }
    return ResumeReady(chapter: target, chapters: result.chapters);
  }

  /// Chapitre mémorisé, ou le suivant (tri naturel) s'il a été terminé.
  MangaChapter? _pick(
    List<MangaChapter> chapters,
    String lastChapterId,
    bool completed,
  ) {
    if (chapters.isEmpty) return null;
    final current = _findChapter(chapters, lastChapterId);
    if (current == null || !completed) return current;
    final ordered = ChapterSort.sortChapters(
      chapters,
      ChapterSortOrder.ascending,
    );
    final index = ordered.indexWhere((chapter) => chapter.id == current.id);
    final hasNext = index >= 0 && index + 1 < ordered.length;
    return hasNext ? ordered[index + 1] : current;
  }

  static MangaChapter? _findChapter(
    List<MangaChapter> chapters,
    String chapterId,
  ) {
    const legacyPrefix = 'legacy_index:';
    if (chapterId.startsWith(legacyPrefix)) {
      final index = int.tryParse(chapterId.substring(legacyPrefix.length));
      if (index == null) return null;
      return chapters.where((c) => c.sourceIndex == index).firstOrNull;
    }
    return chapters.where((c) => c.id == chapterId).firstOrNull;
  }
}

/// Numéro de chapitre extrait d'un `chapterId` (même règle que
/// `MangaChapter.numericNumber`), `null` pour les identifiants hérités.
double? chapterNumberFromId(String? chapterId) {
  if (chapterId == null || chapterId.startsWith('legacy_index:')) return null;
  return double.tryParse(
    chapterId.replaceFirst(',', '.').replaceAll(RegExp(r'[^0-9.]'), ''),
  );
}

/// Badge `+N nouv.` : chapitres connus (`chapter_update_state`) au-delà du
/// dernier chapitre lu. `0` si l'information manque.
int newChapterCount({
  required String? lastReadChapterId,
  required double? latestKnownNumber,
}) {
  final read = chapterNumberFromId(lastReadChapterId);
  if (read == null || latestKnownNumber == null) return 0;
  final delta = latestKnownNumber.floor() - read.floor();
  return delta > 0 ? delta : 0;
}

/// Progression série affichée dans *Continuer la lecture* (`0.0..1.0`).
///
/// Référence : total AniList si connu, sinon dernier chapitre connu, sinon
/// progression intra-chapitre.
double seriesProgress({
  required String? lastReadChapterId,
  required double chapterProgress,
  int? totalChapters,
  double? latestKnownNumber,
}) {
  final read = chapterNumberFromId(lastReadChapterId);
  final total = (totalChapters != null && totalChapters > 0)
      ? totalChapters.toDouble()
      : latestKnownNumber;
  if (read == null || total == null || total <= 0) {
    return chapterProgress.clamp(0.0, 1.0);
  }
  return (read / total).clamp(0.0, 1.0);
}

/// *Chapitres à rattraper* en Bibliothèque : dernier chapitre sorti (veille
/// locale ou total AniList) moins le plus avancé des progrès local / AniList.
/// `0` si la série n'a pas été commencée ou si le dernier chapitre est inconnu.
int catchUpChapterCount({
  required String? lastReadChapterId,
  int? anilistProgress,
  double? latestKnownNumber,
  int? totalChapters,
}) {
  final local = chapterNumberFromId(lastReadChapterId)?.floor() ?? 0;
  final remote = anilistProgress ?? 0;
  final read = local > remote ? local : remote;
  final known = latestKnownNumber?.floor() ?? 0;
  final total = totalChapters ?? 0;
  final latest = known > total ? known : total;
  if (read <= 0 || latest <= 0) return 0;
  final delta = latest - read;
  return delta > 0 ? delta : 0;
}

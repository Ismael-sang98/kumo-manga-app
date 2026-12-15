import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/utils/chapter_sort.dart';

/// Filtre rapide de la liste de chapitres (séries longues).
enum ChapterListFilter {
  all('Tous'),
  unread('Non lus'),
  downloaded('Téléchargés');

  const ChapterListFilter(this.label);

  final String label;
}

/// Téléchargement par lot intelligent (remplace *Tout télécharger*).
enum ChapterBatchMode {
  nextFiveUnread('5 prochains non lus', 5),
  nextTenUnread('10 prochains non lus', 10),
  allUnread('Tous les non lus', null),
  all('Tous les chapitres', null);

  const ChapterBatchMode(this.label, this.limit);

  final String label;
  final int? limit;
}

typedef ChapterPredicate = bool Function(MangaChapter chapter);

/// Applique un filtre rapide en conservant l'ordre d'entrée.
List<MangaChapter> filterChapters(
  List<MangaChapter> chapters,
  ChapterListFilter filter, {
  required ChapterPredicate isRead,
  required ChapterPredicate isDownloaded,
}) {
  return switch (filter) {
    ChapterListFilter.all => chapters,
    ChapterListFilter.unread =>
      chapters.where((c) => !isRead(c)).toList(growable: false),
    ChapterListFilter.downloaded =>
      chapters.where(isDownloaded).toList(growable: false),
  };
}

/// Saut rapide : chapitre dont le numéro vaut [query] (ou, à défaut, le plus
/// proche numériquement). `null` si la saisie n'est pas un nombre.
MangaChapter? findChapterByNumber(List<MangaChapter> chapters, String query) {
  final target = double.tryParse(query.trim().replaceFirst(',', '.'));
  if (target == null || chapters.isEmpty) return null;
  MangaChapter? best;
  var bestDistance = double.infinity;
  for (final chapter in chapters) {
    final number = chapter.numericNumber;
    if (number == null) continue;
    final distance = (number - target).abs();
    if (distance < bestDistance) {
      best = chapter;
      bestDistance = distance;
    }
  }
  return best;
}

/// Chapitres à télécharger pour un lot, en ordre de lecture croissant, sans
/// les chapitres déjà téléchargés. Les modes *non lus* ignorent aussi les
/// chapitres lus.
List<MangaChapter> selectChapterBatch(
  List<MangaChapter> chapters,
  ChapterBatchMode mode, {
  required ChapterPredicate isRead,
  required ChapterPredicate isDownloaded,
}) {
  final ordered = ChapterSort.sortChapters(
    chapters,
    ChapterSortOrder.ascending,
  );
  final unreadOnly = mode != ChapterBatchMode.all;
  final pending = ordered.where(
    (chapter) => !isDownloaded(chapter) && (!unreadOnly || !isRead(chapter)),
  );
  final limit = mode.limit;
  return (limit == null ? pending : pending.take(limit)).toList(
    growable: false,
  );
}

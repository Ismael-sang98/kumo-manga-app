import 'package:manga_app/manga_sama_provider.dart';

final RegExp _chapterPrefix = RegExp(
  r'^\s*(chapitre|chapter|chap\.?|ch\.?)\s*[\w.]+\s*([-–—:·]\s*)?',
  caseSensitive: false,
);

/// Titre propre d'un chapitre, sans répéter « Chapitre N » déjà affiché par
/// le numéro (ADR-0004). `null` si la source ne fournit que le numéro.
String? chapterCleanTitle(MangaChapter chapter) {
  final raw = chapter.title.trim();
  if (raw.isEmpty) return null;
  final stripped = raw.replaceFirst(_chapterPrefix, '').trim();
  if (stripped == raw) return raw;
  return stripped.isEmpty ? null : stripped;
}

/// Libellé principal d'une ligne de chapitre : le titre propre, sinon
/// « Chapitre N ».
String chapterPrimaryLabel(MangaChapter chapter) =>
    chapterCleanTitle(chapter) ?? 'Chapitre ${chapter.id}';

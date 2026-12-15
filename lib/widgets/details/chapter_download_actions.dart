import 'package:flutter/material.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';

/// Actions de fin de ligne d'un chapitre : bouclier anti-éviction (si
/// téléchargé) et téléchargement / suppression, cibles `48 dp`.
class ChapterDownloadActions extends StatelessWidget {
  const ChapterDownloadActions({
    super.key,
    required this.manga,
    required this.chapter,
    required this.library,
    required this.downloadProvider,
  });

  final AnilistManga manga;
  final MangaChapter chapter;
  final LibraryProvider library;
  final DownloadProvider? downloadProvider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mangaId = manga.id.toString();
    final isDownloaded = library.isChapterDownloaded(mangaId, chapter);
    final isDownloading = library.isChapterDownloading(mangaId, chapter);
    final progress = library.chapterDownloadProgress(mangaId, chapter);
    final downloads = downloadProvider;
    final isProtected =
        downloads?.isChapterProtected(manga.id, chapter.id) ?? false;
    const target = BoxConstraints(minWidth: 48, minHeight: 48);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDownloaded && downloads != null)
          IconButton(
            key: ValueKey('protect-chapter-${chapter.id}'),
            tooltip: isProtected
                ? 'Protégé contre l’éviction'
                : 'Protéger contre l’éviction',
            constraints: target,
            icon: Icon(
              isProtected ? Icons.shield_rounded : Icons.shield_outlined,
              size: 20,
              color: isProtected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            onPressed: () =>
                downloads.toggleChapterProtected(manga.id, chapter.id),
          ),
        IconButton(
          tooltip: isDownloaded
              ? 'Supprimer le téléchargement'
              : 'Télécharger le chapitre',
          constraints: target,
          icon: isDownloading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: progress == null || progress <= 0 ? null : progress,
                  ),
                )
              : Icon(
                  isDownloaded
                      ? Icons.download_done_rounded
                      : Icons.download_outlined,
                  size: 22,
                  color: isDownloaded
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
          onPressed: () => _handle(context, isDownloaded, isDownloading),
        ),
      ],
    );
  }

  Future<void> _handle(
    BuildContext context,
    bool isDownloaded,
    bool isDownloading,
  ) async {
    final mangaId = manga.id.toString();
    if (!library.areDownloadsSupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Les téléchargements hors ligne ne sont pas disponibles sur le Web.',
          ),
        ),
      );
      return;
    }
    if (isDownloaded) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Supprimer le téléchargement ?'),
          content: Text(chapter.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Supprimer'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await library.deleteDownloadedChapter(mangaId, chapter);
      }
      return;
    }
    if (isDownloading) return;
    final success = await library.downloadChapter(
      manga: manga,
      chapter: chapter,
    );
    if (!context.mounted || success) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          library.chapterDownloadError(mangaId, chapter) ??
              'Téléchargement impossible.',
        ),
      ),
    );
  }
}

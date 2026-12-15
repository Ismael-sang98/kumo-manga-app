import 'package:flutter/material.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:provider/provider.dart';

class ChapterListTile extends StatelessWidget {
  const ChapterListTile({
    super.key,
    required this.manga,
    required this.chapter,
    required this.library,
    required this.onTap,
  });

  final AnilistManga manga;
  final MangaChapter chapter;
  final LibraryProvider library;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mangaId = manga.id.toString();
    final isRead = library.hasReadChapter(mangaId, chapter);
    final isDownloaded = library.isChapterDownloaded(mangaId, chapter);
    final isDownloading = library.isChapterDownloading(mangaId, chapter);
    final downloadProgress = library.chapterDownloadProgress(mangaId, chapter);
    DownloadProvider? downloadProvider;
    try {
      downloadProvider = context.watch<DownloadProvider>();
    } on ProviderNotFoundException {
      downloadProvider = null;
    }
    final isProtected =
        downloadProvider?.isChapterProtected(manga.id, chapter.id) ?? false;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer.withValues(
            alpha: isRead ? 0.2 : 0.6,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRead
                ? Colors.transparent
                : colorScheme.outlineVariant.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isRead ? Icons.check_circle : Icons.book,
                color: isRead
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                chapter.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isRead
                      ? colorScheme.onSurface.withValues(alpha: 0.5)
                      : colorScheme.onSurface,
                ),
              ),
            ),
            if (isDownloaded && downloadProvider != null)
              IconButton(
                key: ValueKey('protect-chapter-${chapter.id}'),
                tooltip: isProtected
                    ? 'Protégé contre l’éviction'
                    : 'Protéger contre l’éviction',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  isProtected ? Icons.shield : Icons.shield_outlined,
                  color: isProtected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                onPressed: () => downloadProvider!.toggleChapterProtected(
                  manga.id,
                  chapter.id,
                ),
              ),
            IconButton(
              tooltip: isDownloaded
                  ? 'Supprimer le téléchargement'
                  : 'Télécharger le chapitre',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: isDownloading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      isDownloaded
                          ? Icons.download_done
                          : Icons.download_outlined,
                      color: isDownloaded
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
              onPressed: () => _handleDownloadAction(
                context,
                mangaId: mangaId,
                isDownloaded: isDownloaded,
                isDownloading: isDownloading,
              ),
            ),
            if (isDownloading && downloadProgress != null)
              SizedBox(
                width: 38,
                child: Text(
                  '${(downloadProgress * 100).round()} %',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDownloadAction(
    BuildContext context, {
    required String mangaId,
    required bool isDownloaded,
    required bool isDownloading,
  }) async {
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
    if (!isDownloading) {
      final success = await library.downloadChapter(
        manga: manga,
        chapter: chapter,
      );
      if (!context.mounted) return;
      if (!success) {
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
  }
}

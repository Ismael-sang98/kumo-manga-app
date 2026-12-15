import 'package:flutter/material.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/utils/chapter_display.dart';
import 'package:manga_app/widgets/details/chapter_download_actions.dart';
import 'package:provider/provider.dart';

/// Ligne compacte de chapitre (ADR-0004, C1) : numéro tabulaire, titre propre,
/// état, actions. Le chapitre en cours est mis en avant (teinte, progression,
/// pastille *Reprendre*).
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mangaId = manga.id.toString();
    final isRead = library.hasReadChapter(mangaId, chapter);
    final isDownloaded = library.isChapterDownloaded(mangaId, chapter);
    final progress = library.getReadingProgress(mangaId);
    final isCurrent =
        !isRead &&
        progress != null &&
        progress.chapterId == chapter.id &&
        !progress.completed;
    DownloadProvider? downloadProvider;
    try {
      downloadProvider = context.watch<DownloadProvider>();
    } on ProviderNotFoundException {
      downloadProvider = null;
    }
    final isProtected =
        downloadProvider?.isChapterProtected(manga.id, chapter.id) ?? false;

    final status = <String>[
      if (isCurrent) 'Page ${progress.pageIndex}',
      if (isRead) 'Lu',
      if (isDownloaded) isProtected ? 'Téléchargé · protégé' : 'Téléchargé',
    ].join(' · ');
    final fraction = isCurrent && progress.chapterProgress > 0
        ? progress.chapterProgress.clamp(0.0, 1.0)
        : null;

    final muted = colorScheme.onSurfaceVariant;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              chapter.id,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isCurrent ? colorScheme.primary : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  chapterPrimaryLabel(chapter),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
                if (status.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        if (isRead) ...[
                          Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (isCurrent) const _ResumePill(),
          ChapterDownloadActions(
            manga: manga,
            chapter: chapter,
            library: library,
            downloadProvider: downloadProvider,
          ),
        ],
      ),
    );

    final content = Opacity(opacity: isRead ? 0.55 : 1, child: row);

    if (!isCurrent) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.12),
              ),
            ),
          ),
          child: content,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        key: ValueKey('current-chapter-${chapter.id}'),
        color: colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              content,
              LinearProgressIndicator(
                value: fraction ?? 0,
                minHeight: 3,
                color: colorScheme.primary,
                backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumePill extends StatelessWidget {
  const _ResumePill();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Reprendre',
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

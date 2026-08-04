import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/utils/chapter_sort.dart';

class ReaderChaptersSheet extends StatefulWidget {
  final String mangaId;
  final MangaChapter currentChapter;
  final List<MangaChapter> allChapters;
  final ValueChanged<MangaChapter> onChapterSelected;

  const ReaderChaptersSheet({
    super.key,
    required this.mangaId,
    required this.currentChapter,
    required this.allChapters,
    required this.onChapterSelected,
  });

  @override
  State<ReaderChaptersSheet> createState() => _ReaderChaptersSheetState();
}

class _ReaderChaptersSheetState extends State<ReaderChaptersSheet> {
  late ScrollController _scrollController;
  late List<MangaChapter> _sortedChapters;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Defer scrolling to current chapter
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final index = _sortedChapters.indexWhere(
          (c) => c.id == widget.currentChapter.id,
        );
        if (index != -1) {
          final extent = index * 56.0; // Approximation of item height
          _scrollController.jumpTo(
            extent.clamp(0.0, _scrollController.position.maxScrollExtent),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      builder: (context, sheetScrollController) {
        // Use the provided sheetScrollController but sync it or just use it directly.
        // Actually DraggableScrollableSheet provides its own controller. We can't jump easily on it
        // without replacing the controller, so we'll just use the one it gives us,
        // but jumping on it right after build is tricky.
        // Let's use our own controller inside a regular Container instead of DraggableScrollableSheet if we want precise control,
        // or just accept jumping on the sheet's controller.

        return Consumer<LibraryProvider>(
          builder: (context, library, child) {
            final isAscending = library.chapterSortOrder == 'ascending';
            _sortedChapters = ChapterSort.sortChapters(
              widget.allChapters,
              isAscending
                  ? ChapterSortOrder.ascending
                  : ChapterSortOrder.descending,
            );

            // Let's jump on the sheet's controller if possible
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (sheetScrollController.hasClients &&
                  sheetScrollController.position.pixels == 0) {
                final index = _sortedChapters.indexWhere(
                  (c) => c.id == widget.currentChapter.id,
                );
                if (index != -1) {
                  final extent = index * 56.0;
                  if (extent < sheetScrollController.position.maxScrollExtent) {
                    sheetScrollController.jumpTo(extent);
                  }
                }
              }
            });

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Text(
                        'Chapitres',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${widget.allChapters.length} chapitres',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      Tooltip(
                        message: isAscending
                            ? 'Du premier au dernier'
                            : 'Du dernier au premier',
                        child: IconButton(
                          icon: Icon(
                            isAscending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 20,
                          ),
                          onPressed: () {
                            library.setChapterSortOrder(
                              isAscending ? 'descending' : 'ascending',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: sheetScrollController,
                    itemCount: _sortedChapters.length,
                    itemBuilder: (context, index) {
                      final chapter = _sortedChapters[index];
                      final isCurrent = chapter.id == widget.currentChapter.id;
                      final isRead = library.hasReadChapter(
                        widget.mangaId,
                        chapter,
                      );
                      final isDownloaded = library.isChapterDownloaded(
                        widget.mangaId,
                        chapter,
                      );

                      return ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? colorScheme.primary
                                : colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isCurrent ? Icons.play_arrow : Icons.book_outlined,
                            color: isCurrent
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          chapter.title,
                          style: TextStyle(
                            fontWeight: isCurrent
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isCurrent
                                ? colorScheme.primary
                                : (isRead
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isDownloaded)
                              Icon(
                                Icons.download_done,
                                color: colorScheme.primary,
                                size: 16,
                              ),
                            if (isRead && !isCurrent)
                              Icon(
                                Icons.check,
                                color: colorScheme.onSurfaceVariant,
                                size: 16,
                              ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pop(context); // close bottom sheet
                          if (!isCurrent) {
                            widget.onChapterSelected(chapter);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

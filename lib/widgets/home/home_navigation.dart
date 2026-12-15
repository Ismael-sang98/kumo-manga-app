import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/reader/reader_route.dart';
import 'package:manga_app/domain/services/reading_resume_service.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/screens/reader_screen.dart';
import 'package:provider/provider.dart';

/// Navigation depuis l'Accueil : fiche manga (`S-06`) et Reprise 1-clic
/// directe vers le lecteur (`S-07`).
abstract final class HomeNavigation {
  static void openDetails(
    BuildContext context,
    AnilistManga manga,
    String heroTag,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MangaDetailsScreen(anilistManga: manga, heroTag: heroTag),
      ),
    );
  }

  /// Résout le chapitre mémorisé et ouvre directement `ReaderScreen`. Bascule
  /// sur la fiche (avec message clair) si la source n'est pas certifiée.
  static Future<void> resume(BuildContext context, AnilistManga manga) async {
    final heroTag = 'recent_${manga.id}';
    if (kIsWeb) {
      openDetails(context, manga, heroTag);
      return;
    }
    final library = context.read<LibraryProvider>();
    final mangaId = manga.id.toString();
    MangaSourceProvider? sources;
    try {
      sources = context.read<MangaSourceProvider>();
    } on ProviderNotFoundException {
      sources = null;
    }
    final service = ReadingResumeService(
      loadOfflineChapters: library.downloadedChaptersFor,
      resolveSource: (target) {
        final provider = sources;
        if (provider == null) {
          throw StateError('Aucune source configurée.');
        }
        return provider.resolveManga(
          manga: target,
          savedAssociation: library.getManualLink(mangaId),
        );
      },
    );
    final progress = library.getReadingProgress(mangaId);
    final resolution = await service.resolve(
      manga: manga,
      lastChapterId: progress?.chapterId,
      completed: progress?.completed ?? false,
    );
    if (!context.mounted) return;

    switch (resolution) {
      case ResumeReady(:final chapter, :final chapters):
        unawaited(library.saveRecentlyRead(manga));
        await Navigator.of(context).push(
          ReaderRoute<void>(
            builder: (_) => ReaderScreen(
              mangaId: mangaId,
              manga: manga,
              chapter: chapter,
              allChapters: chapters,
            ),
          ),
        );
      case ResumeNeedsDetails(:final reason):
        final message = fallbackMessage(reason);
        if (message != null) {
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(message)));
        }
        openDetails(context, manga, heroTag);
    }
  }

  /// Message français affiché lorsque la reprise directe bascule sur la fiche.
  static String? fallbackMessage(ResumeFallbackReason reason) =>
      switch (reason) {
        ResumeFallbackReason.noProgress => null,
        ResumeFallbackReason.uncertainMatch =>
          'Source à confirmer : choisissez la bonne correspondance.',
        ResumeFallbackReason.chapterNotFound =>
          'Chapitre introuvable dans la source. Choisissez un chapitre.',
        ResumeFallbackReason.sourceUnavailable =>
          'Source indisponible. Seuls les chapitres téléchargés sont lisibles.',
      };
}

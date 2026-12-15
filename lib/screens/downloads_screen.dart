import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/widgets/downloads/download_settings_sheet.dart';
import 'package:manga_app/widgets/downloads/storage_quota_card.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:provider/provider.dart';

export 'package:manga_app/widgets/downloads/download_settings_sheet.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();
    final downloadProvider = _maybeReadDownloadProvider(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Téléchargements'),
        actions: [
          IconButton(
            tooltip: 'Paramètres de téléchargement',
            icon: const Icon(Icons.settings),
            onPressed: () => _showDownloadSettings(context),
          ),
        ],
      ),
      body: Consumer<LibraryProvider>(
        builder: (context, library, _) {
          final mangas = library.downloadedMangas;
          final queue = library.downloadQueue;
          final usedBytes = library.offlineDownloads.values.fold<int>(
            0,
            (sum, d) => sum + d.totalSize,
          );
          final effectiveUsedBytes =
              (downloadProvider?.totalDownloadedBytes ?? 0) > usedBytes
              ? downloadProvider!.totalDownloadedBytes
              : usedBytes;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: StorageQuotaCard(
                    usedBytes: effectiveUsedBytes,
                    limitGb: settings.maxStorageLimitGB,
                    wifiOnly: settings.downloadWifiOnly,
                    quotaExceeded: downloadProvider?.quotaExceeded ?? false,
                  ),
                ),
              ),
              if (mangas.isEmpty && queue.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Aucun téléchargement en cours ou terminé.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              if (queue.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'En cours',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: queue.length,
                  itemBuilder: (context, index) {
                    final task = queue[index];
                    final isPausedOrFailed =
                        task.status == DownloadTaskStatus.paused ||
                        task.status == DownloadTaskStatus.failed;
                    return ListTile(
                      leading: _CoverThumb(url: task.manga.coverUrl),
                      title: Text(task.manga.bestTitle),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.chapter.title),
                          if (task.error != null)
                            Text(
                              task.error!,
                              style: TextStyle(
                                color: colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: task.progress),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: isPausedOrFailed
                                ? 'Reprendre'
                                : 'Mettre en pause',
                            icon: Icon(
                              isPausedOrFailed
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                            ),
                            onPressed: () {
                              if (isPausedOrFailed) {
                                library.resumeDownload(
                                  task.manga.id.toString(),
                                  task.chapter,
                                );
                              } else {
                                library.pauseDownload(
                                  task.manga.id.toString(),
                                  task.chapter,
                                );
                              }
                            },
                          ),
                          IconButton(
                            tooltip: 'Annuler',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => library.cancelDownload(
                              task.manga.id.toString(),
                              task.chapter,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
              if (mangas.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Mangas téléchargés',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: mangas.length,
                  itemBuilder: (context, index) {
                    final manga = mangas[index];
                    final download =
                        library.offlineDownloads[manga.id.toString()];
                    final chaptersCount = download?.chapters.length ?? 0;
                    final sizeMB = ((download?.totalSize ?? 0) / (1024 * 1024))
                        .toStringAsFixed(1);

                    return ListTile(
                      leading: _CoverThumb(url: manga.coverUrl),
                      title: Text(manga.bestTitle),
                      subtitle: Text('$chaptersCount chapitres • $sizeMB Mo'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                MangaDetailsScreen(anilistManga: manga),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
    );
  }

  DownloadProvider? _maybeReadDownloadProvider(BuildContext context) {
    try {
      return context.watch<DownloadProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _showDownloadSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => const GlassSurface(
        borderTopOnly: true,
        borderRadius: 20,
        child: DownloadSettingsSheet(),
      ),
    );
  }
}

class _CoverThumb extends StatelessWidget {
  const _CoverThumb({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url.isEmpty
          ? Container(
              width: 48,
              height: 48,
              color: colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.book_outlined, size: 20),
            )
          : CachedNetworkImage(
              fadeInDuration: kImageFadeIn,
              fadeOutDuration: kImageFadeOut,
              imageUrl: url,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              memCacheWidth: 200,
              placeholder: (_, _) => Container(
                width: 48,
                height: 48,
                color: colorScheme.surfaceContainerHighest,
              ),
              errorWidget: (_, _, _) => Container(
                width: 48,
                height: 48,
                color: colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.broken_image_outlined, size: 20),
              ),
            ),
    );
  }
}

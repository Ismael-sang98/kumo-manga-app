import 'package:flutter/material.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:provider/provider.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Téléchargements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showDownloadSettings(context),
          ),
        ],
      ),
      body: Consumer<LibraryProvider>(
        builder: (context, library, _) {
          final mangas = library.downloadedMangas;
          final queue = library.downloadQueue;

          if (mangas.isEmpty && queue.isEmpty) {
            return const Center(
              child: Text(
                'Aucun téléchargement en cours ou terminé.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              if (queue.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'En cours',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final task = queue[index];
                    return ListTile(
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: NetworkImage(task.manga.coverUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(task.manga.titleRomaji),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.chapter.title),
                          if (task.error != null)
                            Text(
                              task.error!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: task.progress),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          task.status == DownloadTaskStatus.paused
                              ? Icons.play_arrow
                              : Icons.pause,
                        ),
                        onPressed: () {
                          if (task.status == DownloadTaskStatus.paused) {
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
                    );
                  }, childCount: queue.length),
                ),
              ],
              if (mangas.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Mangas téléchargés',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final manga = mangas[index];
                    final download =
                        library.offlineDownloads[manga.id.toString()];
                    final chaptersCount = download?.chapters.length ?? 0;
                    final sizeMB = ((download?.totalSize ?? 0) / (1024 * 1024))
                        .toStringAsFixed(1);

                    return ListTile(
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: NetworkImage(manga.coverUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(manga.titleRomaji),
                      subtitle: Text('$chaptersCount chapitres • $sizeMB MB'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                MangaDetailsScreen(anilistManga: manga),
                          ),
                        );
                      },
                    );
                  }, childCount: mangas.length),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showDownloadSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const DownloadSettingsSheet(),
    );
  }
}

class DownloadSettingsSheet extends StatelessWidget {
  const DownloadSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Paramètres de téléchargement',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Nettoyage automatique'),
              subtitle: Text(
                settings.autoCleanupMode == 1 ? 'Après lecture' : 'Désactivé',
              ),
              onTap: () {
                settings.setAutoCleanupMode(
                  settings.autoCleanupMode == 1 ? 0 : 1,
                );
              },
              trailing: Switch(
                value: settings.autoCleanupMode == 1,
                onChanged: (val) {
                  settings.setAutoCleanupMode(val ? 1 : 0);
                },
              ),
            ),
            ListTile(
              title: const Text('Limite de stockage'),
              subtitle: Text(
                settings.maxStorageLimitGB == 0
                    ? 'Illimité'
                    : '${settings.maxStorageLimitGB} GB',
              ),
              onTap: () {
                // simple toggle between 0 and 5GB for MVP
                settings.setMaxStorageLimitGB(
                  settings.maxStorageLimitGB == 0 ? 5 : 0,
                );
              },
              trailing: Switch(
                value: settings.maxStorageLimitGB > 0,
                onChanged: (val) {
                  settings.setMaxStorageLimitGB(val ? 5 : 0);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

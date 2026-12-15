import 'package:flutter/material.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/downloads_screen.dart';
import 'package:manga_app/screens/library_screen.dart';
import 'package:manga_app/screens/search_screen.dart';
import 'package:manga_app/widgets/glass_surface.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    SearchScreen(),
    LibraryScreen(),
    DownloadsScreen(),
  ];

  int _activeDownloadCount(BuildContext context) {
    final libraryActive = context.select<LibraryProvider, int>(
      (lib) => lib.downloadQueue
          .where(
            (t) =>
                t.status == DownloadTaskStatus.pending ||
                t.status == DownloadTaskStatus.preparing ||
                t.status == DownloadTaskStatus.downloading,
          )
          .length,
    );
    var persistedActive = 0;
    try {
      persistedActive = context.select<DownloadProvider, int>(
        (dp) => dp.activeTaskCount,
      );
    } on ProviderNotFoundException {
      persistedActive = 0;
    }
    return persistedActive > libraryActive ? persistedActive : libraryActive;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeDownloads = _activeDownloadCount(context);

    Widget buildDownloadIcon(IconData icon) {
      if (activeDownloads <= 0) return Icon(icon);
      return Badge.count(count: activeDownloads, child: Icon(icon));
    }

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: GlassSurface(
        borderTopOnly: true,
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: colorScheme.primary.withValues(alpha: 0.2),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explorer',
            ),
            const NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books),
              label: 'Bibliothèque',
            ),
            NavigationDestination(
              icon: buildDownloadIcon(Icons.download_outlined),
              selectedIcon: buildDownloadIcon(Icons.download),
              label: 'Téléchargements',
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manga_app/models/download_task.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/screens/downloads_screen.dart';
import 'package:manga_app/screens/home_screen.dart';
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
    HomeScreen(),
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tabDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    Widget buildDownloadIcon(IconData icon) {
      if (activeDownloads <= 0) return Icon(icon);
      return Badge.count(count: activeDownloads, child: Icon(icon));
    }

    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: List<Widget>.generate(_screens.length, (index) {
          final isActive = index == _currentIndex;
          return Offstage(
            offstage: !isActive,
            child: TickerMode(
              enabled: isActive,
              child: AnimatedOpacity(
                opacity: isActive ? 1.0 : 0.0,
                duration: tabDuration,
                curve: Curves.easeOutCubic,
                // Fade-through Material : l'onglet entrant se pose (0,97 → 1).
                child: AnimatedScale(
                  scale: isActive ? 1.0 : 0.97,
                  duration: tabDuration,
                  curve: Curves.easeOutCubic,
                  child: RepaintBoundary(child: _screens[index]),
                ),
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: GlassSurface(
        borderTopOnly: true,
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            if (index == _currentIndex) return;
            HapticFeedback.selectionClick();
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: colorScheme.primary.withValues(alpha: 0.2),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Accueil',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Catalogue',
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

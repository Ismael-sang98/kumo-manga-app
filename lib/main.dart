import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manga_app/background/chapter_update_worker.dart';
import 'package:manga_app/data/database/kumo_database.dart';
import 'package:manga_app/data/platform/background_scheduler_adapter.dart';
import 'package:manga_app/data/platform/connectivity_adapter.dart';
import 'package:manga_app/data/platform/local_notification_adapter.dart';
import 'package:manga_app/data/repositories/download_repository.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/data/repositories/settings_repository.dart';
import 'package:manga_app/data/repositories/source_repository.dart';
import 'package:manga_app/domain/services/anilist_sync_queue_service.dart';
import 'package:manga_app/domain/services/download_orchestrator_service.dart';
import 'package:manga_app/providers/download_provider.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:manga_app/screens/main_screen.dart';
import 'package:manga_app/screens/manga_details_screen.dart';
import 'package:manga_app/services/download_storage.dart';
import 'package:manga_app/theme/app_theme.dart';
import 'package:manga_app/widgets/launch/kumo_launch_sequence.dart';
import 'package:manga_app/data/platform/biometric_auth_adapter.dart';
import 'package:manga_app/providers/app_lock_controller.dart';
import 'package:manga_app/widgets/lock/app_lock_gate.dart';
import 'package:manga_app/widgets/lock/app_lock_prompt_sheet.dart';

final GlobalKey<NavigatorState> kumoNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final KumoDatabase? database = kIsWeb ? null : KumoDatabase();
  final LibraryRepository? libraryRepository = database == null
      ? null
      : LibraryRepository(database);
  final SourceRepository? sourceRepository = database == null
      ? null
      : SourceRepository(database);
  final SettingsRepository? settingsRepository = database == null
      ? null
      : SettingsRepository(database);
  final AnilistSyncQueueService? syncQueueService = database == null
      ? null
      : AnilistSyncQueueService(database, libraryRepository: libraryRepository);
  final ConnectivityAdapter connectivityAdapter =
      createPlatformConnectivityAdapter();
  final DownloadRepository? downloadRepository = database == null
      ? null
      : DownloadRepository(database);
  final DownloadOrchestratorService? downloadOrchestrator =
      downloadRepository == null
      ? null
      : DownloadOrchestratorService(
          repository: downloadRepository,
          storage: const DownloadStorage(),
          connectivityAdapter: connectivityAdapter,
        );

  if (!kIsWeb) {
    final scheduler = createPlatformBackgroundSchedulerAdapter();
    unawaited(scheduler.initialize(kumoWorkmanagerDispatcher));
    final notifications = createPlatformLocalNotificationAdapter();
    unawaited(
      notifications.initialize(
        onNotificationTap: (mangaId) async {
          final manga = await libraryRepository?.getMangaById(mangaId);
          final nav = kumoNavigatorKey.currentState;
          if (manga != null && nav != null) {
            nav.push(
              MaterialPageRoute<void>(
                builder: (_) => MangaDetailsScreen(anilistManga: manga),
              ),
            );
          }
        },
      ),
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(libraryRepository: libraryRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => DownloadProvider(
            repository: downloadRepository,
            orchestrator: downloadOrchestrator,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AnilistProvider(
            libraryRepository: libraryRepository,
            syncQueueService: syncQueueService,
            connectivityAdapter: connectivityAdapter,
          ),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => MangaSourceProvider(
            sourceRepository: sourceRepository,
            settingsRepository: settingsRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(repository: settingsRepository),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => AppLockController(
            auth: createPlatformBiometricAuthAdapter(),
            privacy: createPlatformPrivacyScreenAdapter(),
            repository: settingsRepository,
          ),
        ),
      ],
      child: const MangaApp(),
    ),
  );
}

class MangaApp extends StatelessWidget {
  const MangaApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      navigatorKey: kumoNavigatorKey,
      title: 'Kumo',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      // Verrou (ADR-0003) au-dessus du Navigator : couvre toutes les routes.
      // Désactivé quand un `home` de test est injecté.
      builder: home == null
          ? (context, child) => AppLockGate(child: child ?? const SizedBox())
          : null,
      home:
          home ??
          KumoLaunchSequence(
            ready: () => Future.wait<void>([
              context.read<LibraryProvider>().initialized,
              context.read<SettingsProvider>().initialized,
            ]),
            onFinished: () {
              final navigatorContext = kumoNavigatorKey.currentContext;
              if (navigatorContext == null) return;
              unawaited(
                maybePromptAppLock(
                  navigatorContext,
                  context.read<AppLockController>(),
                ),
              );
            },
            child: const MainScreen(),
          ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF051424),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFd0bcff),
        onPrimary: Color(0xFF3c0091),
        primaryContainer: Color(0xFFa078ff),
        secondary: Color(0xFFffafd3),
        surface: Color(0xFF051424),
        onSurface: Color(0xFFd4e4fa),
        surfaceContainer: Color(0xFF122131),
        onSurfaceVariant: Color(0xFFcbc3d7),
        error: Color(0xFFCF6679),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: const Color(0xFFd0bcff),
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: Color(0xFFd0bcff)),
      ),
      extensions: [
        AppThemeExtension(
          surfaceElevated: const Color(0xFF122131),
          glassSurface: const Color(0xFF051424).withValues(alpha: 0.6),
          glassBorder: Colors.white.withValues(alpha: 0.1),
          primaryAccent: const Color(0xFFa078ff),
          secondaryText: const Color(0xFFcbc3d7),
          success: const Color(0xFF4CAF50),
          warning: const Color(0xFFFFC107),
          error: const Color(0xFFCF6679),
          offline: const Color(0xFF9E9E9E),
        ),
      ],
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F3FF),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF6750A4),
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFEADDFF),
        secondary: Color(0xFFE91E8C),
        surface: Color(0xFFF5F3FF),
        onSurface: Color(0xFF1C1B1F),
        surfaceContainer: Color(0xFFECE6F0),
        onSurfaceVariant: Color(0xFF49454F),
        error: Color(0xFFB3261E),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF6750A4),
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: Color(0xFF6750A4)),
      ),
      extensions: [
        AppThemeExtension(
          surfaceElevated: Colors.white,
          glassSurface: const Color(0xFFF5F3FF).withValues(alpha: 0.6),
          glassBorder: Colors.black.withValues(alpha: 0.05),
          primaryAccent: const Color(0xFF6750A4),
          secondaryText: const Color(0xFF49454F),
          success: const Color(0xFF2E7D32),
          warning: const Color(0xFFED6C02),
          error: const Color(0xFFB3261E),
          offline: const Color(0xFF757575),
        ),
      ],
    );
  }
}

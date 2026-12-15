import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/config/app_config.dart';
import 'package:provider/provider.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/screens/anilist_login_screen.dart';
import 'package:manga_app/services/anilist_oauth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:manga_app/widgets/manga_source_settings_section.dart';
import 'package:manga_app/widgets/profile/notifications_settings_card.dart';
import 'package:manga_app/widgets/profile/security_settings_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isConnecting = false;

  bool get _supportsEmbeddedAuth =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _startAuth() async {
    if (!_supportsEmbeddedAuth) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La connexion AniList est disponible sur Android, iOS et macOS.',
          ),
        ),
      );
      return;
    }
    const clientId = AppConfig.anilistClientId;
    if (!RegExp(r'^\d+$').hasMatch(clientId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La connexion AniList n’est pas configurée dans cette version de Kumo.',
          ),
        ),
      );
      return;
    }

    final result = await Navigator.push<AnilistOAuthResult?>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AnilistLoginScreen(clientId: clientId, state: _createOAuthState()),
      ),
    );

    if (!mounted) return;

    if (result?.isSuccess == true) {
      await _validateAndSaveToken(result!.token!);
    } else if (result?.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result!.error!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _validateAndSaveToken(String token) async {
    if (!mounted) return;
    setState(() => _isConnecting = true);

    final provider = context.read<AnilistProvider>();
    final isValid = await provider.verifyToken(token);

    if (!mounted) return;

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Token invalide ! La connexion a échoué.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      setState(() => _isConnecting = false);
      return;
    }

    await provider.setToken(token);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Connexion réussie ! Synchro activée.'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
    setState(() => _isConnecting = false);
  }

  Future<void> _disconnect() async {
    await context.read<AnilistProvider>().disconnect();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Déconnecté de AniList.')));
    }
  }

  Future<void> _syncMediaList() async {
    final provider = context.read<AnilistProvider>();
    final success = await provider.syncMediaList();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Liste AniList synchronisée.'
              : provider.mediaListSyncError ??
                    'La synchronisation est déjà en cours.',
        ),
        backgroundColor: success
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.error,
      ),
    );
  }

  String _createOAuthState() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final anilistProvider = context.watch<AnilistProvider>();
    final isAuth = anilistProvider.isAuthenticated;
    final user = anilistProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil et paramètres'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (anilistProvider.isLoadingAuthentication) ...[
              const Center(child: CircularProgressIndicator()),
            ] else if (isAuth && user != null) ...[
              // ---- Connected State with user info ----
              _buildUserHeader(user, colorScheme),
              const SizedBox(height: 24),
              _buildConnectedBadge(),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: anilistProvider.isSyncingMediaList
                    ? null
                    : _syncMediaList,
                icon: anilistProvider.isSyncingMediaList
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  anilistProvider.isSyncingMediaList
                      ? 'Synchronisation…'
                      : 'Synchroniser ma liste',
                ),
              ),
              if (anilistProvider.pendingSyncCount > 0 ||
                  anilistProvider.failedPermanentSyncCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  key: const ValueKey('anilist-pending-sync-banner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: anilistProvider.failedPermanentSyncCount > 0
                          ? colorScheme.error.withValues(alpha: 0.45)
                          : colorScheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        anilistProvider.failedPermanentSyncCount > 0
                            ? Icons.sync_problem_rounded
                            : Icons.cloud_upload_outlined,
                        color: anilistProvider.failedPermanentSyncCount > 0
                            ? colorScheme.error
                            : colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          anilistProvider.failedPermanentSyncCount > 0
                              ? '${anilistProvider.failedPermanentSyncCount} synchronisation(s) en échec'
                              : '${anilistProvider.pendingSyncCount} synchronisation(s) en attente',
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (anilistProvider.failedPermanentSyncCount > 0)
                        TextButton(
                          key: const ValueKey('retry-failed-sync-button'),
                          onPressed: anilistProvider.retryFailedSyncMutations,
                          child: const Text('Réessayer'),
                        )
                      else
                        TextButton(
                          onPressed: () => anilistProvider
                              .drainPendingMutations(ignoreBackoff: true),
                          child: const Text('Synchroniser'),
                        ),
                    ],
                  ),
                ),
              ],
              if (anilistProvider.mediaListSyncError != null) ...[
                const SizedBox(height: 8),
                Text(
                  anilistProvider.mediaListSyncError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _disconnect,
                icon: const Icon(Icons.logout),
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                label: const Text('Se déconnecter'),
              ),
            ] else if (isAuth) ...[
              Icon(Icons.warning_amber, size: 48, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                anilistProvider.authenticationError ??
                    'Le profil AniList n’a pas pu être chargé.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.error),
              ),
              const SizedBox(height: 24),
              _buildConnectedBadge(),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _disconnect,
                icon: const Icon(Icons.logout),
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                label: const Text('Se déconnecter'),
              ),
            ] else ...[
              // ---- Not Connected ----
              Icon(Icons.sync, size: 64, color: colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                'Synchronisation Automatique',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Connectez votre compte AniList pour synchroniser automatiquement votre progression.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isConnecting || !_supportsEmbeddedAuth
                    ? null
                    : _startAuth,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
                child: _isConnecting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        !_supportsEmbeddedAuth
                            ? 'Connexion disponible sur Android, iOS et macOS'
                            : 'Se connecter avec AniList',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 32),
              _buildPrivacyNotice(colorScheme),
            ],
            const SizedBox(height: 24),
            _buildThemeToggle(context),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const MangaSourceSettingsSection(),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const NotificationsSettingsCard(),
            const SizedBox(height: 16),
            const SecuritySettingsCard(),
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_rounded,
                    size: 28,
                    color: colorScheme.primary.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kumo v1.0.0',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(AnilistUser user, ColorScheme colorScheme) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: colorScheme.surfaceContainer,
          backgroundImage: user.avatarUrl != null
              ? CachedNetworkImageProvider(user.avatarUrl!)
              : null,
          child: user.avatarUrl == null
              ? Icon(
                  Icons.person,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                )
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'anilist.co/user/${user.name}',
          style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildConnectedBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 32),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Connecté à AniList\nLa synchronisation automatique est activée !',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            settings.isDark ? Icons.dark_mode : Icons.light_mode,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              settings.isDark ? 'Mode sombre' : 'Mode clair',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Switch(
            value: settings.isDark,
            onChanged: (_) => settings.toggleTheme(),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyNotice(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connexion sécurisée',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'AniList vous demandera d’autoriser Kumo. La synchronisation utilise '
            'uniquement les données du compte avec lequel vous vous connectez. '
            'Votre token reste stocké de façon sécurisée sur cet appareil.',
            style: TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}

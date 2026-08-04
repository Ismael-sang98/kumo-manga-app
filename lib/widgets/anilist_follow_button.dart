import 'package:flutter/material.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/models/anilist_media_list.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/screens/profile_screen.dart';
import 'package:provider/provider.dart';

enum AnilistFollowButtonStyle { full, compact }

enum _FollowMenuAction {
  current,
  repeating,
  planning,
  paused,
  completed,
  dropped,
  remove,
}

class AnilistFollowButton extends StatelessWidget {
  const AnilistFollowButton({
    super.key,
    required this.manga,
    this.style = AnilistFollowButtonStyle.full,
  });

  final AnilistManga manga;
  final AnilistFollowButtonStyle style;

  @override
  Widget build(BuildContext context) {
    return Consumer<AnilistProvider>(
      builder: (context, anilist, child) {
        final state = anilist.followStateFor(manga.id);
        if (style == AnilistFollowButtonStyle.compact) {
          return _buildCompact(context, anilist, state);
        }
        return _buildFull(context, anilist, state);
      },
    );
  }

  Widget _buildCompact(
    BuildContext context,
    AnilistProvider anilist,
    AnilistFollowState state,
  ) {
    if (manga.id <= 0) {
      return const IconButton(
        onPressed: null,
        tooltip: 'Ce manga n’a pas d’identifiant AniList fiable',
        icon: Icon(Icons.bookmark_border),
      );
    }
    if (state == AnilistFollowState.syncing) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final isFollowed = anilist.isMangaFollowed(manga.id);
    return IconButton(
      tooltip: switch (state) {
        AnilistFollowState.disconnected => 'Se connecter à AniList',
        AnilistFollowState.error =>
          anilist.followErrorFor(manga.id) ?? 'Réessayer',
        _ => isFollowed ? 'Ne plus suivre' : 'Suivre sur AniList',
      },
      icon: Icon(
        state == AnilistFollowState.error
            ? Icons.sync_problem
            : isFollowed
            ? Icons.bookmark
            : Icons.bookmark_border,
      ),
      color: state == AnilistFollowState.error
          ? Theme.of(context).colorScheme.error
          : isFollowed
          ? Theme.of(context).colorScheme.primary
          : null,
      onPressed: () => _handleCompactPress(context, anilist, state),
    );
  }

  Widget _buildFull(
    BuildContext context,
    AnilistProvider anilist,
    AnilistFollowState state,
  ) {
    if (manga.id <= 0) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.link_off),
        label: const Text('Suivi AniList indisponible'),
      );
    }
    if (state == AnilistFollowState.disconnected) {
      return OutlinedButton.icon(
        onPressed: () => _openLogin(context),
        icon: const Icon(Icons.login),
        label: const Text('Se connecter à AniList'),
      );
    }
    if (state == AnilistFollowState.syncing) {
      return FilledButton.icon(
        onPressed: null,
        icon: const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: const Text('Synchronisation…'),
      );
    }

    final entry = anilist.mediaListEntryFor(manga.id);
    if (entry == null) {
      return FilledButton.icon(
        onPressed: () => _follow(context, anilist),
        icon: Icon(
          state == AnilistFollowState.error
              ? Icons.sync_problem
              : Icons.bookmark_add_outlined,
        ),
        label: Text(state == AnilistFollowState.error ? 'Réessayer' : 'Suivre'),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<_FollowMenuAction>(
      tooltip: 'Modifier le statut AniList',
      onSelected: (action) => _handleMenuAction(context, anilist, action),
      itemBuilder: (context) => [
        for (final action in _FollowMenuAction.values.take(6))
          PopupMenuItem(
            value: action,
            child: Row(
              children: [
                Icon(
                  action.status == entry.status
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(action.status!.label),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: _FollowMenuAction.remove,
          child: Row(
            children: [
              Icon(Icons.delete_outline),
              SizedBox(width: 10),
              Text('Ne plus suivre'),
            ],
          ),
        ),
      ],
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: state == AnilistFollowState.error
                ? colorScheme.error
                : colorScheme.primary,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              state == AnilistFollowState.error
                  ? Icons.sync_problem
                  : Icons.bookmark_added,
              color: state == AnilistFollowState.error
                  ? colorScheme.error
                  : colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Suivi · ${entry.status.label}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: colorScheme.onPrimaryContainer),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCompactPress(
    BuildContext context,
    AnilistProvider anilist,
    AnilistFollowState state,
  ) async {
    if (state == AnilistFollowState.disconnected) {
      await _openLogin(context);
      return;
    }
    final success = anilist.isMangaFollowed(manga.id)
        ? await anilist.unfollowManga(manga.id)
        : await anilist.followManga(manga);
    if (!success && context.mounted) _showError(context, anilist);
  }

  Future<void> _follow(BuildContext context, AnilistProvider anilist) async {
    final success = await anilist.followManga(manga);
    if (!success && context.mounted) _showError(context, anilist);
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    AnilistProvider anilist,
    _FollowMenuAction action,
  ) async {
    final success = action == _FollowMenuAction.remove
        ? await anilist.unfollowManga(manga.id)
        : await anilist.setMediaListStatus(
            mediaId: manga.id,
            status: action.status!,
            manga: manga,
          );
    if (!success && context.mounted) _showError(context, anilist);
  }

  Future<void> _openLogin(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  void _showError(BuildContext context, AnilistProvider anilist) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          anilist.followErrorFor(manga.id) ??
              'Cette modification nécessite une connexion à AniList.',
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

extension on _FollowMenuAction {
  AnilistMediaListStatus? get status => switch (this) {
    _FollowMenuAction.current => AnilistMediaListStatus.current,
    _FollowMenuAction.repeating => AnilistMediaListStatus.repeating,
    _FollowMenuAction.planning => AnilistMediaListStatus.planning,
    _FollowMenuAction.paused => AnilistMediaListStatus.paused,
    _FollowMenuAction.completed => AnilistMediaListStatus.completed,
    _FollowMenuAction.dropped => AnilistMediaListStatus.dropped,
    _FollowMenuAction.remove => null,
  };
}

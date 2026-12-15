import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/screens/profile_screen.dart';
import 'package:provider/provider.dart';

/// Accès Profil (`S-08`) : avatar AniList si connecté, sinon icône neutre.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final avatarUrl = context.select<AnilistProvider, String?>(
      (anilist) => anilist.currentUser?.avatarUrl,
    );
    return IconButton(
      tooltip: 'Profil et paramètres',
      icon: avatarUrl != null
          ? CircleAvatar(
              backgroundImage: CachedNetworkImageProvider(
                avatarUrl,
                maxWidth: 96,
              ),
              radius: 16,
            )
          : const Icon(Icons.person),
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen())),
    );
  }
}

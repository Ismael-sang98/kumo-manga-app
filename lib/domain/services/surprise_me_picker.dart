import 'dart:math';

import 'package:manga_app/models/anilist_manga.dart';

/// Nombre de pages AniList explorées au hasard par *Surprends-moi*.
const int surpriseMaxPage = 5;

/// Page aléatoire `1..surpriseMaxPage` à interroger.
int pickSurprisePage(Random random) => 1 + random.nextInt(surpriseMaxPage);

/// Tire un manga au hasard en évitant ceux déjà connus de l'utilisateur
/// ([excludedIds] : bibliothèque, déjà proposés). Repli sur tout le lot si
/// tous sont exclus ; `null` si [candidates] est vide.
AnilistManga? pickSurprise(
  List<AnilistManga> candidates,
  Random random, {
  Set<int> excludedIds = const <int>{},
}) {
  if (candidates.isEmpty) return null;
  final fresh = candidates
      .where((manga) => !excludedIds.contains(manga.id))
      .toList(growable: false);
  final pool = fresh.isEmpty ? candidates : fresh;
  return pool[random.nextInt(pool.length)];
}

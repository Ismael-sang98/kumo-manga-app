# Kumo — Matrice de Rôles, États d'Accès & Permissions (`RBAC_PERMISSIONS`)

Kumo est une application mobile **local-first sans serveur propriétaire**. Le modèle de contrôle d'accès combine :
1. **Les états d'authentification applicatifs** (Invité hors-ligne, Invité en ligne, Utilisateur authentifié AniList, Session expirée, Tâche de fond WorkManager) ;
2. **Les permissions système Android** ;
3. **Les règles d'isolation stricte par compte AniList (`anilist_user_id`) et par domaine réseau**.

---

## 1. Hiérarchie des États d'Accès (Rôles Applicatifs)

| Rôle / État | Identifiant Canonique | Description |
| :--- | :--- | :--- |
| **Invité Hors-Ligne** | `GUEST_OFFLINE` | Aucun compte AniList, aucune connectivité réseau. Accès complet aux données locales et aux chapitres téléchargés. |
| **Invité En Ligne** | `GUEST_ONLINE` | Aucun compte AniList, réseau actif. Peut explorer le catalogue public AniList, lire en streaming et télécharger. |
| **Authentifié AniList** | `ANILIST_AUTHENTICATED` | Token Bearer OAuth valide dans `flutter_secure_storage` et `currentUser != null`. Accès complet incluant mutations et sync AniList (en ligne ou via queue offline). |
| **Session Expirée** | `ANILIST_SESSION_EXPIRED` | Token révoqué / HTTP `401`. Token purgé immédiatement ; rétrocédé en lecture locale jusqu'à reconnexion OAuth explicite. |
| **Worker Arrière-Plan** | `BACKGROUND_WORKER` | Isolate Android `WorkManager`. Accès lecture base Drift + réseau lecture seule vers les sources + écriture `chapter_update_state` + notifications locales. Interdiction de modifier les favoris, le token ou de lancer des mutations AniList destructives. |

---

## 2. Matrice CRUD & Actions par Ressource

Légende : `✅` Autorisé · `❌` Interdit / Désactivé · `⏳` Mis en file hors-ligne (`pending_sync_mutations`) · `🔒` Limité au compte propriétaire (`anilist_user_id == currentUser.id`).

| Ressource / Action | `GUEST_OFFLINE` | `GUEST_ONLINE` | `ANILIST_AUTHENTICATED` | `ANILIST_SESSION_EXPIRED` | `BACKGROUND_WORKER` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Catalogue public AniList** (Tendances, Populaires, Recherche) | ❌ (UI Offline) | ✅ | ✅ | ✅ (public) | ❌ |
| **Profil AniList (`ViewerQuery`)** | ❌ | ❌ | ✅ `🔒` | ❌ (Reconnexion) | ❌ |
| **Lire liste AniList en cache local** | ❌ | ❌ | ✅ `🔒` | ❌ (Purgé) | ✅ `🔒` (lecture seule) |
| **Suivre / Changer statut / Retirer sur AniList** | ❌ | ❌ | ✅ / `⏳` si offline `🔒` | ❌ | ❌ |
| **Synchroniser progression sur AniList** | ❌ | ❌ | ✅ / `⏳` si offline `🔒` | ❌ | ❌ |
| **Gérer Favoris locaux (`favorites`)** | ✅ | ✅ | ✅ | ✅ | ❌ (lecture seule) |
| **Lire progression & historique locaux** | ✅ | ✅ | ✅ | ✅ | ✅ (lecture seule) |
| **Écrire progression & marquer chapitre lu** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **Consulter chapitres téléchargés (lecture offline)** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **Mettre en file / Pause / Reprise / Annuler téléchargement** | ✅ (en attente réseau) | ✅ | ✅ | ✅ | ❌ |
| **Épingler (`isProtected`) / Supprimer téléchargement** | ✅ | ✅ | ✅ | ✅ | ✅ (nettoyage différé uniquement, jamais `isProtected`) |
| **Configurer sources (URL HTTPS, priorité, VF/VA)** | ✅ (local) | ✅ | ✅ | ✅ | ❌ (lecture seule) |
| **Tester connectivité d'une source** | ❌ | ✅ | ✅ | ✅ | ❌ |
| **Créer / Modifier / Supprimer `ManualAssociation`** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **Changer thème (Clair / Sombre) & réglages lecteur** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **Vérifier nouveaux chapitres & notifier localement** | ❌ | ✅ (manuel) | ✅ (manuel) | ✅ (manuel) | ✅ (périodique) |

---

## 3. Matrice des Permissions Système Android

| Permission Android | Déclaration Manifest | Mode d'Octroi | Justification Minimale | Comportement si Refusée |
| :--- | :---: | :--- | :--- | :--- |
| `android.permission.INTERNET` | Obligatoire | Install-time | Requêtes HTTPS AniList et sources configurées. | Indispensable au réseau. |
| `android.permission.ACCESS_NETWORK_STATE` | Obligatoire | Install-time | Détection Wi-Fi vs cellulaire (`downloadWifiOnly`) et reconnexion sync. | Repli sûr : suppose connecté sans distinction Wi-Fi. |
| `android.permission.POST_NOTIFICATIONS` | Android 13+ (API 33+) | **Runtime (Opt-in)** | Afficher les alertes de nouveaux chapitres. **Jamais demandée au 1er lancement** : demandée uniquement quand l'utilisateur active la veille dans les paramètres. | L'app fonctionne à 100 % sans notifications ; la veille en arrière-plan reste désactivée. |
| `READ/WRITE_EXTERNAL_STORAGE` | **INTERDITE** | — | Tous les téléchargements vivent dans le stockage privé de l'application (`getApplicationSupportDirectory`). Zéro accès au stockage partagé requis. | N/A |

---

## 4. Règles d'Isolation des Données & Prévention des Fuites

1. **Isolation Stricte par Compte AniList (Anti-Cross-Account Bleed)** :
   - Chaque ligne de `anilist_media_list_cache` porte `anilist_user_id`.
   - Lors de la restauration de session ou d'une nouvelle connexion avec un compte différent (`cachedUserId != viewer.id`), toutes les lignes dont `anilist_user_id != viewer.id` ainsi que toute la table `pending_sync_mutations` sont immédiatement purgées avant chargement du nouveau compte.
   - À la déconnexion (`disconnect()`) ou sur HTTP `401`, le token `flutter_secure_storage`, `anilist_media_list_cache`, `pending_sync_mutations` et `anilist_user_profile_json` sont effacés de manière atomique. Les favoris locaux, l'historique local et les chapitres téléchargés restent préservés sur l'appareil.
2. **Isolation Réseau WebView & SSRF** :
   - La WebView OAuth n'a accès à aucun pont JavaScript vers le stockage local ou le token (`JavaScriptChannel` interdit).
   - Les `headers` HTTP (ex. `Referer`) d'une source ne sont **jamais** envoyés à un autre domaine ni à AniList.
   - Le token `Authorization: Bearer <token>` est envoyé **exclusivement** à `https://graphql.anilist.co` — jamais aux connecteurs de scans (`AnimeSamaConnector`, `MangaDexConnector`) ni aux requêtes d'images.
3. **Zéro Exfiltration / Confidentialité** :
   - Les données locales (`favorites`, `reading_progress`, `source_associations`) ne quittent jamais l'appareil (seule la progression numérique entière `anilistProgress` et le statut AniList sont envoyés à AniList si l'utilisateur a explicitement connecté son compte).

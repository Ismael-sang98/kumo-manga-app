# Kumo — Catalogue d'Erreurs Structurées (`ERROR_CATALOG`)

> **Règle absolue** : Aucune stack trace brute, exception technique Dart ou message HTML/SQL ne doit être affiché tel quel dans l'interface utilisateur. Toute erreur traversant une frontière de service est convertie par `ErrorHandler.handle(error)` en `AppError` utilisant un code canonique de ce catalogue.

---

## 1. Enveloppe Standard d'Erreur (`AppError`)

```dart
class AppError implements Exception {
  const AppError({
    required this.code,          // Ex: 'ERR_ANILIST_RATE_LIMIT'
    required this.type,          // Enum ErrorType canonique
    required this.userMessage,   // Message localisé FR affichable à l'utilisateur
    this.httpStatus,             // Code HTTP optionnel (ex: 401, 403, 429, 503)
    this.isRetryable = false,    // Indique si l'UI doit afficher un bouton « Réessayer »
    this.technicalDetails,       // Réservé au debug (JAMAIS affiché, JAMAIS de token/PII)
  });

  final String code;
  final ErrorType type;
  final String userMessage;
  final int? httpStatus;
  final bool isRetryable;
  final String? technicalDetails;
}
```

**Hygiène de journalisation** : `technicalDetails` ne doit **jamais** contenir `Authorization`, `access_token`, `state` OAuth, cookies ou données sensibles.

---

## 2. Registre Catégorisé des Erreurs

### 2.1 Réseau & Transport (`ERR_NET_*`)

| Error Code | HTTP / Statut | Message Utilisateur (FR) | Déclencheur & Action de Récupération |
| :--- | :---: | :--- | :--- |
| `ERR_NET_OFFLINE` | — | *Pas de connexion internet. Vérifiez votre réseau.* | `SocketException` / connectivité `none`. Bascule automatique vers les données locales/hors-ligne et bouton *Réessayer*. |
| `ERR_NET_TIMEOUT` | `408` / Timeout | *Le serveur met trop de temps à répondre. Réessayez plus tard.* | `TimeoutException` (`15 s` API/Source, `20 s` page image). Réessayable (`isRetryable = true`). |
| `ERR_NET_TLS_INVALID` | TLS | *Problème de sécurité (certificat HTTPS invalide) avec le serveur.* | `HandshakeException` / `CertificateException`. Blocage strict — ne jamais contourner la validation TLS. |
| `ERR_NET_HTTP_UNEXPECTED` | `4xx` / `5xx` | *Erreur du serveur (Code {statusCode}).* | Statut HTTP inattendu hors cas spécialisés (`401`, `403`, `429`). Réessayable si `5xx`. |

### 2.2 Authentification & API AniList (`ERR_AUTH_*` / `ERR_ANILIST_*`)

| Error Code | HTTP / Statut | Message Utilisateur (FR) | Déclencheur & Action de Récupération |
| :--- | :---: | :--- | :--- |
| `ERR_AUTH_UNSUPPORTED_PLATFORM` | — | *La connexion AniList est disponible sur Android, iOS et macOS.* | Tentative de connexion WebView sur Web/Linux/Windows. Désactivation du bouton. |
| `ERR_AUTH_CLIENT_NOT_CONFIGURED` | — | *La connexion AniList n'est pas configurée dans cette version de Kumo.* | `AppConfig.anilistClientId` vide ou non numérique (`^\d+$`). |
| `ERR_AUTH_OAUTH_DENIED` | OAuth | *AniList a refusé la connexion : {reason}.* | Paramètre `error` ou `error_description` dans `mangaapp://callback`. |
| `ERR_AUTH_CSRF_STATE_MISMATCH` | OAuth | *La réponse AniList ne correspond pas à cette demande de connexion.* | `parameters['state'] != expectedState` dans `parseAnilistCallback`. Rejet immédiat, nouvelle tentative requise. |
| `ERR_AUTH_MISSING_TOKEN` | OAuth | *AniList n'a renvoyé aucun token. Vérifiez la Redirect URL du client (`mangaapp://callback`).* | Fragment/query sans `access_token`. |
| `ERR_AUTH_INVALID_TOKEN` | `401` | *Token invalide ! La connexion a échoué.* | `ViewerVerification` échoue juste après callback OAuth. |
| `ERR_ANILIST_SESSION_EXPIRED` | `401` | *Votre session AniList a expiré. Veuillez vous reconnecter.* | Toute requête GraphQL authentifiée retourne HTTP `401`. Purge immédiate du token sécurisé, du cache de liste et de la file de sync. |
| `ERR_ANILIST_RATE_LIMIT` | `429` | *Trop de requêtes vers AniList. Veuillez patienter quelques instants.* | HTTP `429` sur `graphql.anilist.co`. Mise en backoff exponentiel (respect de `Retry-After`) ; mutations mises en file `pending_sync_mutations`. |
| `ERR_ANILIST_INVALID_PAYLOAD` | `200` / Format | *Les données reçues d'AniList sont incomplètes ou illisibles.* | Réponse JSON malformée, absence de `data.Page` ou `data.Viewer`. |
| `ERR_ANILIST_SYNC_DEFERRED` | Offline | *Modification enregistrée localement. Elle sera synchronisée dès le retour d'internet.* | Échec réseau lors de `updateProgress`/`setStatus`/`unfollow`. Mutation persistée dans `pending_sync_mutations` (notification non bloquante). |

### 2.3 Sources de Scans & Validation Anti-SSRF (`ERR_SOURCE_*`)

| Error Code | HTTP / Statut | Message Utilisateur (FR) | Déclencheur & Action de Récupération |
| :--- | :---: | :--- | :--- |
| `ERR_SOURCE_INVALID_URL` | Validation | *Saisissez une URL HTTPS absolue avec un nom de domaine valide.* | URL non absolue, schéma != `https`, domaine vide, `userInfo`, `query` ou `fragment` présent. |
| `ERR_SOURCE_SSRF_BLOCKED` | Validation | *Les adresses locales, privées ou de boucle locale sont interdites.* | Hôte `localhost`, `.local`, IPv4/IPv6 privée, loopback, link-local ou CGNAT. Rejet strict. |
| `ERR_SOURCE_UNTRUSTED_REDIRECT` | Sécurité | *URL de source non autorisée.* | Lien scrapé ou redirection pointant hors du domaine autorisé de la source active. |
| `ERR_SOURCE_UNREACHABLE` | Socket | *Le domaine de la source est actuellement inaccessible.* | DNS/connexion refusée. Proposition de basculer sur un autre connecteur actif ou de modifier l'URL. |
| `ERR_SOURCE_BLOCKED_CHALLENGE` | `403` / `503` | *La source refuse temporairement l'accès (protection anti-bot ou maintenance).* | HTTP `403`/`503` sur la source (ex. Cloudflare). Aucun contournement ; proposer le connecteur alternatif (ex. MangaDex). |
| `ERR_SOURCE_UNRECOGNIZED_STRUCTURE` | `200` / HTML | *Connexion établie, mais la structure du site n'est pas reconnue.* | Sélecteurs HTML (`.asn-search-result`, `#titreOeuvre`) ou JSON attendus absents. |
| `ERR_SOURCE_RATE_LIMIT` | `429` | *La source limite temporairement les requêtes. Réessayez dans un instant.* | HTTP `429` (notamment MangaDex > 5 req/s). Lecture `Retry-After` + backoff. |
| `ERR_SOURCE_AT_HOME_EXPIRED` | `403` | *Le lien temporaire des pages a expiré. Rechargement en cours…* | Expiration TTL `15 min` MangaDex@Home. Rafraîchissement automatique unique de `fetchChapterPages`. |

### 2.4 Correspondance Intelligente & Chapitres (`ERR_MATCH_*`)

| Error Code | HTTP / Statut | Message Utilisateur (FR) | Déclencheur & Action de Récupération |
| :--- | :---: | :--- | :--- |
| `ERR_MATCH_AMBIGUOUS` | Domaine | *Plusieurs mangas correspondent sur cette source. Sélectionnez le bon titre.* | `MatchConfidenceTier.ambiguous` (`0.50 <= score < 0.80` ou écart `< 0.08`). Affiche le sélecteur de candidats inline. |
| `ERR_MATCH_NOT_FOUND` | Domaine | *Aucune correspondance fiable trouvée sur cette source.* | `MatchConfidenceTier.none` (`score < 0.50` ou 0 résultat). Ouvre l'option de recherche manuelle ou de bascule vers une autre source. |
| `ERR_MATCH_NO_CHAPTERS` | Domaine | *Aucun chapitre disponible dans la langue choisie sur cette source.* | Liste de chapitres vide après filtrage VF/VA et exclusion des chapitres externes MangaDex. Proposer l'autre langue (`VF`/`VA`) ou une autre source. |

### 2.5 Téléchargements, Stockage & Base Locale (`ERR_DOWNLOAD_*` / `ERR_STORAGE_*`)

| Error Code | HTTP / Statut | Message Utilisateur (FR) | Déclencheur & Action de Récupération |
| :--- | :---: | :--- | :--- |
| `ERR_DOWNLOAD_UNSUPPORTED_PLATFORM` | — | *Les téléchargements hors-ligne sont disponibles uniquement sur l'application native.* | Appel téléchargement sur cible Web (`DownloadStorageStub.isSupported == false`). |
| `ERR_DOWNLOAD_EMPTY_CHAPTER` | Validation | *Ce chapitre ne contient aucune page téléchargeable.* | `pageUrls.isEmpty` au démarrage de la tâche. |
| `ERR_DOWNLOAD_WIFI_REQUIRED` | Réseau | *Téléchargement en attente d'une connexion Wi-Fi.* | `downloadWifiOnly == true` et connectivité cellulaire/absente. Tâche passée en `paused` (`waitingForWifi`), reprise auto dès retour Wi-Fi. |
| `ERR_DOWNLOAD_PAGE_FAILED` | HTTP / IO | *Impossible de télécharger une page du chapitre ({statusCode}).* | Page HTTP non-2xx ou timeout. Conserve les pages déjà validées (`.img`), passe en `failed` avec reprise incrémentale. |
| `ERR_STORAGE_QUOTA_EXCEEDED` | Quota | *Limite de stockage hors-ligne atteinte. Libérez de l'espace ou augmentez la limite.* | `currentBytes > limitBytes` après éviction de tous les chapitres lus non protégés. Bloque de nouveaux téléchargements sans effacer les chapitres protégés/non lus. |
| `ERR_STORAGE_DISK_FULL` | IO | *Espace insuffisant sur l'appareil pour enregistrer les pages.* | `FileSystemException` (ENOSPC). Nettoie le `.part` en cours, passe la tâche en `failed`. |
| `ERR_STORAGE_CORRUPT_MANIFEST` | Intégrité | *Ce chapitre hors-ligne est incomplet et doit être retéléchargé.* | Divergence `presentPages != expectedPages` ou fichier `.img` manquant à la lecture. Marque `ManifestStatus.incomplete`. |
| `ERR_DB_MIGRATION_PARTIAL` | Persistance | *Certaines anciennes données locales corrompues ont été ignorées lors de la mise à jour.* | Entrée JSON legacy illisible lors de `LegacyMigrationService`. Les autres entrées valides sont préservées. |
| `ERR_LOCK_UNAVAILABLE` | Appareil | *Aucun verrouillage d'écran n'est configuré sur ce téléphone. Le verrouillage de Kumo ne peut pas fonctionner.* | `AppLockAuthResult.unavailable` (pas de PIN/schéma/biométrie). Proposer *Désactiver le verrouillage* (ADR-0003 §4). |
| `ERR_LOCK_LOCKED_OUT` | Appareil | *Trop de tentatives. Réessayez dans un instant ou utilisez le code du téléphone.* | `AppLockAuthResult.lockedOut` (`temporaryLockout` / `biometricLockout`). Bouton *Déverrouiller* reste disponible. |
| `ERR_LOCK_AUTH_FAILED` | Appareil | *Déverrouillage impossible. Réessayez.* | `AppLockAuthResult.failed` (erreur système inattendue). Réessayable. |
| `ERR_UNKNOWN` | — | *Une erreur inattendue est survenue.* | Catch-all ultime, journalisé en mode debug uniquement. |

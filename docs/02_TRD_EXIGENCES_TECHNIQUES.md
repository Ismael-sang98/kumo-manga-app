# Kumo — Exigences Techniques & Spécification d'Architecture (TRD)

**Version** : 2.0  
**Références** : [ADR-0001](adr/0001-stack-and-architecture.md) · [01_PRD.md](01_PRD.md) · [04_DATABASE_SCHEMA.md](04_DATABASE_SCHEMA.md) · [ERROR_CATALOG.md](ERROR_CATALOG.md) · [09_RBAC_PERMISSIONS.md](09_RBAC_PERMISSIONS.md)

---

## 1. Architecture Système & Matrice de Stack

### 1.1 Matrice Technologique Verrouillée

| Couche | Technologie / Package | Rôle Exact | Contrainte / Version |
| :--- | :--- | :--- | :--- |
| **Framework & Langage** | Flutter / Dart | Application mobile Android (+ compilation Web/CI) | Dart `^3.12.2` / Flutter `3.44.2` |
| **Gestion d'état** | `provider` (`^6.1.5+1`) | Adaptateurs réactifs `ChangeNotifier` | Couche présentation uniquement |
| **Base locale** | `drift` + `sqlite3_flutter_libs` (+ `drift_dev`) | Persistance structurée ACID SQLite (WAL) | Injection `NativeDatabase.memory()` en tests |
| **Préférences légères / Migration** | `shared_preferences` (`^2.5.5`) | Lecture unique des clés legacy pour migration vers Drift | Plus de stockage JSON massif en v2 |
| **Stockage sécurisé** | `flutter_secure_storage` (`^10.3.1`) | Stockage chiffré du `AnilistAccessToken` (Android Keystore) | Jamais en SQLite/SharedPreferences |
| **Fichiers hors-ligne** | `path_provider` (`^2.1.6`) + `path` (`^1.9.1`) | Planches `.img` atomiques & `manifest.json` | Isolation `_io.dart` / `_stub.dart` |
| **Réseau & Parsing** | `http` (`^1.6.0`), `html` (`^0.15.6`) | GraphQL AniList, Scraping Anime-Sama, REST MangaDex | Client HTTP injectable partout |
| **Authentification WebView** | `webview_flutter` (`^4.14.1`) | Flux OAuth 2.0 Implicit AniList (`mangaapp://callback`) | Navigation verrouillée sur `*.anilist.co` |
| **Verrouillage biométrique** | `local_auth` (`^3.0.3`) | Empreinte / visage avec repli code du téléphone (`BiometricPrompt`) — `AppLock` (ADR-0003) | Isolation `_io.dart` / `_stub.dart` ; `FlutterFragmentActivity` + `USE_BIOMETRIC` + `LaunchTheme` AppCompat |
| **Connectivité** | `connectivity_plus` | Détection Wi-Fi / Cellulaire / Hors-ligne | Garde `downloadWifiOnly` & drain sync |
| **Arrière-plan & Notifications** | `workmanager` + `flutter_local_notifications` | Veille périodique nouveaux chapitres + notifications locales Android | Isolé derrière interfaces injectables |
| **UI & Images** | `google_fonts` (`^8.2.1`), `cached_network_image` (`^3.4.1`) | Typographie Inter, cache disque/mémoire images | `memCacheWidth` borné pour 60 FPS |
| **Distribution** | GitHub Actions + GitHub Releases | CI (`format`, `analyze`, `test`, `build apk`) & APK signé | Zéro serveur backend Kumo |

### 1.2 Diagramme d'Architecture Globale

```mermaid
flowchart TD
    subgraph UI["Couche Présentation (lib/screens, lib/widgets)"]
        S1["SearchScreen / MangaListScreen"]
        S2["LibraryScreen"]
        S3["MangaDetailsScreen"]
        S4["ReaderScreen"]
        S5["DownloadsScreen / ProfileScreen"]
    end

    subgraph STATE["Couche État (lib/providers — ChangeNotifier minces)"]
        P1["AnilistProvider"]
        P2["LibraryProvider"]
        P3["MangaSourceProvider"]
        P4["DownloadProvider"]
        P5["SettingsProvider"]
    end

    subgraph DOMAIN["Couche Domaine (lib/domain/services — Dart pur)"]
        D1["SmartSourceMatchingService"]
        D2["AnilistSyncQueueService"]
        D3["DownloadOrchestratorService"]
        D4["StorageEvictionService"]
        D5["ChapterUpdateCheckerService"]
        D6["LegacyMigrationService"]
    end

    subgraph DATA["Couche Données (lib/data)"]
        R1["KumoDatabase (Drift SQLite WAL)"]
        R2["DownloadStorage (IO / Stub)"]
        R3["TokenStorage (flutter_secure_storage)"]
        R4["AnilistGraphQlClient"]
        R5["AnimeSamaConnector"]
        R6["MangaDexConnector"]
        R7["Connectivity & Notification Adapters"]
    end

    subgraph EXT["Services Externes (HTTPS uniquement)"]
        E1["AniList GraphQL & OAuth"]
        E2["Source Anime-Sama (URL configurable)"]
        E3["MangaDex API v5 & At-Home CDN"]
    end

    UI --> STATE
    STATE --> DOMAIN
    DOMAIN --> DATA
    R4 --> E1
    R5 --> E2
    R6 --> E3
```

---

## 2. Architecture Authentification, Session & Sécurité

### 2.1 Flux OAuth 2.0 Implicit AniList
1. **Paramètres** : `ANILIST_CLIENT_ID` (public, injecté via `--dart-define=ANILIST_CLIENT_ID=<id>`, valeur par défaut `47683` dans `AppConfig`), `response_type=token`, `state` généré via `Random.secure()` (32 octets = 64 caractères hexadécimaux).
2. **Restriction WebView (`AnilistLoginScreen`)** :
   - Autorise uniquement `uri.scheme == 'https'` avec `uri.host == 'anilist.co'` ou `uri.host.endsWith('.anilist.co')`.
   - Intercepte `mangaapp://callback` (`isAnilistCallback`) et bloque toute autre navigation externe (`NavigationDecision.prevent`).
3. **Validation Callback (`parseAnilistCallback`)** :
   - Vérifie `scheme == 'mangaapp' && host == 'callback'`.
   - Fusionne `queryParameters` et `fragment` (`Uri.splitQueryString`).
   - Vérifie `parameters['state'] == expectedState` (protection CSRF stricte).
   - Vérifie `access_token` non vide, puis valide le token via la requête GraphQL `ViewerVerification` (`Viewer { id }`) avant tout enregistrement.
4. **Stockage & Révocation** :
   - Persisté uniquement via `SecureTokenStorage` (`flutter_secure_storage`, clé `anilist_access_token`).
   - Migration unique et suppression immédiate de l'ancienne clé `SharedPreferences('anilist_token')`.
   - Sur HTTP `401` ou déconnexion utilisateur : suppression atomique du token (`tokenStorage.delete()`), vidage des tables `anilist_media_list_cache` et `pending_sync_mutations`, réinitialisation de l'état mémoire.

### 2.2 Sécurité Réseau, Anti-SSRF & Protection Path Traversal
- **Validation URL de Source (`MangaSourceConfiguration.normalizeBaseUri`)** :
  - Schéma `https` obligatoire (HTTP en clair rejeté → `ERR_SOURCE_INVALID_URL`).
  - Hôte non vide, sans `userInfo`, sans `query`, sans `fragment`.
  - Blocage strict IPv4 : `0.0.0.0/8`, `10.0.0.0/8`, `100.64.0.0/10` (CGNAT), `127.0.0.0/8`, `169.254.0.0/16` (link-local / cloud metadata), `172.16.0.0/12`, `192.168.0.0/16`, `198.18.0.0/15`, `>= 224.0.0.0/4`.
  - Blocage strict IPv6 : `::`, `::1`, `fc00::/7`, `fe80::/10`, et adresses IPv4-mapped privées.
  - Blocage noms réservés : `localhost`, `*.localhost`, `local`, `*.local`.
- **Contrôle de Domaine des Requêtes (`_requireTrustedUrl`)** :
  - Pour `AnimeSamaConnector` : toutes les URLs scrapées (fiche, lecteur, API chapitres, images) doivent appartenir à `baseUri.host` ou `*.baseUri.host` en `https`.
  - Pour `MangaDexConnector` : les requêtes API doivent cibler `api.mangadex.org` en `https` ; les URLs de nœuds `MangaDex@Home` (`baseUrl`) doivent passer la validation `https` + anti-SSRF (interdiction IP privées/locales/userInfo).
- **Protection Path Traversal Disque (`DownloadStorage`)** :
  - Tous les segments `mangaId` et `chapterId` sont encodés en `base64Url` sans padding (`=`) puis filtrés par `p.basename(...)` sous `getApplicationSupportDirectory()/downloads/<safeManga>/<safeChapter>/`.
- **Rate Limiting Client & Politesse Réseau** :
  - AniList : timeout `15 s` ; sur HTTP `429`, lecture de `Retry-After` (défaut `60 s`) et backoff exponentiel sur la file de sync.
  - MangaDex : limiteur applicatif `<= 4 req/s` (marge de sécurité sous le plafond de `5 req/s`), `User-Agent` officiel non usurpé `Kumo/2.0 (Android; +https://github.com/Ismael-sang98/kumo-manga-app)`, respect strict de `Retry-After` / `x-ratelimit-retry-after` sur HTTP `429`.
  - Veille nouveaux chapitres : cadence bornée à `1` requête manga / `2 s`.

---

### 2.3 Verrouillage de l'Application (`AppLock`, ADR-0003)

- **`BiometricAuthAdapter`** (`lib/data/platform/biometric_auth_adapter.dart` + `_io.dart` / `_stub.dart`) :
  - `Future<bool> isAvailable()` → `LocalAuthentication.isDeviceSupported()` (verrouillage d'écran ou biométrie enrôlée).
  - `Future<AppLockAuthResult> authenticate({required String reason})` → `authenticate(localizedReason, biometricOnly: false, persistAcrossBackgrounding: true)`. Correspondance des `LocalAuthExceptionCode` : `userCanceled`/`systemCanceled`/`timeout`/`userRequestedFallback` → `canceled` ; `temporaryLockout`/`biometricLockout` → `lockedOut` ; `noCredentialsSet`/`noBiometricHardware`/`biometricHardwareTemporarilyUnavailable`/`uiUnavailable` → `unavailable` ; autres → `failed`. Jamais d'exception vers les couches supérieures.
  - `_stub` (Web) : `isAvailable() == false`, `authenticate() == unavailable`.
- **`PrivacyScreenAdapter`** (canal `MethodChannel('kumo/privacy')`, méthode `setRecentsHidden(bool)`) → `Activity.setRecentsScreenshotEnabled(!hidden)` sur Android 13+ (API 33) ; no-op ailleurs et sur Web.
- **`AppLockController`** (`ChangeNotifier`, `WidgetsBindingObserver`) : `AppLockState` ∈ `{unlocked, locked, authenticating}` ; `pausedAt` sur `paused` ; voile de confidentialité sur `inactive` ; un seul `authenticate` à la fois (`authInProgress` impossible).
- **Android** : `MainActivity : FlutterFragmentActivity()`, `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`, `LaunchTheme`/`NormalTheme` parents `Theme.AppCompat.(Light.)NoActionBar`.

## 3. Contrats API, Connecteurs & Services

### 3.1 Contrat AniList GraphQL (`https://graphql.anilist.co`)

| Opération | Type & Auth | Variables & Validation | Réponse Succès | Erreurs (`ERROR_CATALOG.md`) |
| :--- | :--- | :--- | :--- | :--- |
| `ViewerQuery` | `Query` · Bearer requis | `{}` | `{ Viewer: { id, name, avatar { large medium } } }` | `ERR_ANILIST_SESSION_EXPIRED`, `ERR_NET_TIMEOUT`, `ERR_ANILIST_INVALID_PAYLOAD` |
| `TrendingManga` | `Query` · Public | `page >= 1`, `perPage = 20` | `Page { pageInfo { hasNextPage }, media { id, title { romaji english native }, synonyms, countryOfOrigin, coverImage { extraLarge large }, bannerImage, description, genres, averageScore, status, chapters, format, startDate { year } } }` (cache 10 min) | `ERR_NET_OFFLINE`, `ERR_ANILIST_RATE_LIMIT`, `ERR_ANILIST_HTTP` |
| `PopularManga` | `Query` · Public | `page >= 1`, `perPage = 20` | Identique `TrendingManga` (tri `POPULARITY_DESC`, cache 10 min) | Idem |
| `SearchManga` | `Query` · Public | `search?` (trim), `genre?` (dans liste 14 genres), `page >= 1`, `perPage = 20` | Identique `TrendingManga` | Idem |
| `MangaListSync` | `Query` · Bearer requis | `userId > 0`, `page >= 1`, `perPage = 50` (paginé jusqu'à `!hasNextPage`) | `Page { pageInfo, mediaList { id, mediaId, status, progress, repeat, updatedAt, media { ... + synonyms } } }` | `ERR_ANILIST_SESSION_EXPIRED`, `ERR_ANILIST_RATE_LIMIT` |
| `SaveMangaFollow` | `Mutation` · Bearer requis | `entryId?`, `mediaId > 0`, `status` dans `AnilistMediaListStatus` | `SaveMediaListEntry { id, mediaId, status, progress, repeat, updatedAt, media { ... } }` | `ERR_ANILIST_SESSION_EXPIRED`, `ERR_ANILIST_MUTATION_FAILED` |
| `RemoveMangaFollow` | `Mutation` · Bearer requis | `entryId > 0` | `DeleteMediaListEntry { deleted: true }` | `ERR_ANILIST_SESSION_EXPIRED`, `ERR_ANILIST_MUTATION_FAILED` |
| `CurrentProgress` + `SaveProgress` | `Query` + `Mutation` · Bearer requis | `mediaId > 0`, `progress >= 1` | Lecture `remoteProgress`, écriture `max(progress, remoteProgress)` ; retourne `SaveMediaListEntry` | `ERR_ANILIST_SESSION_EXPIRED`, `ERR_ANILIST_RATE_LIMIT`, `ERR_ANILIST_MUTATION_FAILED` |

> **Changement clé v2** : Toutes les requêtes AniList incluent désormais `synonyms` et `countryOfOrigin` dans la projection `media` afin d'alimenter `SmartSourceMatchingService`.

### 3.2 Contrat Abstrait Multi-Sources (`MangaSourceConnector`)

```dart
abstract interface class MangaSourceConnector {
  String get sourceId; // 'anime_sama' | 'mangadex'
  String get displayName;
  Set<MangaLanguage> get supportedLanguages;
  bool get supportsCustomBaseUrl;
  MangaSourceConfiguration get configuration;

  Future<MangaSourceTestResult> testConnection();
  Future<List<SourceMangaCandidate>> search({
    required String query,
    required MangaLanguage language,
  });
  Future<List<MangaChapter>> findChapters(SourceMangaCandidate candidate);
  Future<ChapterPageBundle> fetchChapterPages(MangaChapter chapter);
  void close();
}
```

#### A. Connecteur `AnimeSamaConnector` (`sourceId = 'anime_sama'`)
- **Base par défaut** : `https://anime-sama.to/` (personnalisable HTTPS via `MangaSourceConfiguration`).
- **Test de connexion** : `POST /template-php/defaut/fetch.php` (`query=one piece`) → vérifie présence du sélecteur `.asn-search-result`.
- **Recherche** : `POST /template-php/defaut/fetch.php` (`application/x-www-form-urlencoded`, champ `query`), extraction `.asn-search-result` (`href`, `h3`, sous-titres alternatifs `p`, miniature `img[src]` validée HTTPS), puis inspection en lots de `4` des pages fiche pour extraire `#titreAlter` (ajouté à `altTitles`) et `panneauScan("label", "path")` filtré par `language` (`vf`/`va`).
- **Chapitres** : `GET <readerUrl>` → extraction `#titreOeuvre`, puis `GET /s2/scans/get_nb_chap_et_img.php?oeuvre=<workName>` → map JSON ordonnée `{ "<chapterId>": <pageCount> }` → génération déterministe des URLs `/s2/scans/<workName>/<dirIndex>/<page>.jpg` (`dirIndex = index + 1` séquentiel retourné par le serveur Anime-Sama) avec en-têtes `{ User-Agent, Referer: readerUrl }`.
- **`fetchChapterPages`** : retourne immédiatement `ChapterPageBundle(urls: chapter.pageUrls, headers: chapter.headers, expiresAt: null)`.

#### B. Connecteur `MangaDexConnector` (`sourceId = 'mangadex'`)
- **Base officielle** : `https://api.mangadex.org/` (`supportsCustomBaseUrl = false`).
- **En-tête obligatoire** : `User-Agent: Kumo/2.0 (Android; +https://github.com/Ismael-sang98/kumo-manga-app)` et `Accept: application/json`.
- **Mapping langue** : `MangaLanguage.vf -> 'fr'`, `MangaLanguage.va -> 'en'`.
- **Test de connexion** : `GET https://api.mangadex.org/ping` → attend HTTP `200` + corps `"pong"`.
- **Recherche & Pont ID AniList (`links.al`)** : `GET /manga?title=<query>&limit=15&contentRating[]=safe&contentRating[]=suggestive&includes[]=cover_art` (sans restreindre `availableTranslatedLanguage[]` dès la recherche de métadonnées afin de toujours pouvoir récupérer le pont `attributes.links.al` et les titres `altTitles.fr`, même si seuls des chapitres VA ou Anime-Sama VF existent). Extrait `id` (UUID), `linkedAnilistId` (`int.tryParse(attributes.links['al'])`), `frenchAltTitles` (`altTitles` de clé `'fr'`), tous les titres (`attributes.title` + `attributes.altTitles[]`) et la couverture `coverUrl`.
- **Chapitres** : `GET /manga/{uuid}/feed?translatedLanguage[]=<lang>&order[chapter]=desc&limit=500&offset=<n>&contentRating[]=safe&contentRating[]=suggestive&includeEmptyPages=0&includeExternalUrl=0`. Filtre strictement les entrées où `attributes.pages > 0` et `attributes.externalUrl == null`. Déduplique les chapitres par numéro en privilégiant le groupe ayant le plus de pages / date la plus récente.
- **Pages (Lazy Resolution & TTL 15 min)** : `fetchChapterPages(chapter)` appelle `GET /at-home/server/{chapterUuid}`, valide le `baseUrl` contre les règles HTTPS + anti-SSRF, construit `${baseUrl}/data/${hash}/${filename}` (ou `data-saver` si mode économie activé), et retourne `ChapterPageBundle(urls, headers, expiresAt: now + 14 min)`. Si une image renvoie HTTP `403` ou que `now >= expiresAt`, le lecteur / téléchargeur rafraîchit automatiquement `fetchChapterPages` une fois avant d'échouer.

### 3.3 Contrat `SmartSourceMatchingService` (« 4 Verrous » v3)
- **Entrée** : `AnilistManga manga`, `List<MangaSourceConnector> connectors`, `MangaLanguage language`, `ManualAssociation? savedAssociation`.
- **Sortie** : `SourceMatchResult`:
  - `confidence`: `MatchConfidenceTier` (`exact` | `high` | `ambiguous` | `none`)
  - `selectedCandidate`: `SourceMangaCandidate?` (non nul uniquement pour `exact` / `high`)
  - `candidates`: `List<ScoredMangaCandidate>` (triés par score décroissant, top 5, avec miniatures et indicateur `isVerifiedAnilistId`)
  - `matchedViaManualAssociation`: `bool`
  - `resolvedLanguage`: `MangaLanguage` (`vf` ou `va`)
  - `isLanguageFallback`: `bool` (`true` lors d'une bascule automatique `VF -> VA` vérifiée)
  - `alternativeVerifiedResults`: `List<VerifiedSourceOption>` (permettant de basculer en 1 tap entre sources certifiées)
- **Algorithme** : implémente strictement le moteur 4 Verrous de [01_PRD.md](01_PRD.md) (pont `links.al == manga.id`, injection `frenchAltTitles` vers Anime-Sama, toutes variantes `titleVariants`, garde suite/spin-off, seuil `0.92` / marge `0.08`, cohérence chapitres AniList, arbitrage meilleure VF par chapitre max, et repli automatique VA vérifié).

---

## 4. Algorithmes Transactionnels & Concurrence (ACID)

Toute mutation touchant `>= 2` tables Drift ou combinant disque + base est encapsulée dans une transaction ACID `db.transaction(() async { ... })` :

### 4.1 Migration Unique `SharedPreferences -> Drift` (`LegacyMigrationService`)
- Exécutée une seule fois au démarrage si `app_settings['legacy_migration_v1_done'] != 'true'`.
- Dans une **unique transaction Drift** :
  1. Importe `favorites_v2` → `mangas` + `favorites`.
  2. Importe `recently_read` → `mangas` + `recently_read`.
  3. Importe `reading_history_v3` (ou fallback `v2`/legacy) → `read_chapters`.
  4. Importe `last_read_data_v5` (ou fallback `v4`/`v3`/legacy) → `reading_progress`.
  5. Importe `manual_links` → `source_associations` (`sourceId = 'anime_sama'`, `isUserConfirmed = true`).
  6. Importe `offline_download_manifest_v1` → `mangas` + `downloaded_chapters`.
  7. Importe `anilist_media_list_v1` → `mangas` + `anilist_media_list_cache`.
  8. Importe les réglages (`is_dark_mode`, `reading_direction`, `image_fit`, `webtoon_spacing`, `immersive_mode`, `auto_cleanup_mode`, `keep_last_chapters`, `download_wifi_only`, `max_storage_limit_gb`, `chapter_sort_order`, `manga_source_base_url_v1`) → `app_settings` + `source_configurations`.
  9. Écrit `legacy_migration_v1_done = 'true'`.
- **Invariants** : une entrée JSON corrompue individuelle est ignorée avec log sans annuler la migration des entrées valides ; en cas d'échec SQL, la transaction rollback intégralement et réessayera au prochain lancement. Les anciennes clés `SharedPreferences` ne sont purgées qu'après commit réussi (sauf `anilist_token` déjà supprimé immédiatement par `AnilistProvider`).

### 4.2 Complétion d'un Chapitre (`markChapterRead`)
1. **Transaction Drift #1** :
   - Upsert `read_chapters(mangaId, chapterId, readAt = nowUtc)`.
   - Upsert `reading_progress(mangaId, chapterId, pageIndex = totalPages, pageOffsetFraction = 0.0, chapterProgress = 1.0, completed = true, updatedAt = nowUtc)`.
   - Si utilisateur connecté AniList et `chapter.anilistProgress != null` : upsert `pending_sync_mutations(mangaId, type = updateProgress, payloadProgress = max(existing, chapter.anilistProgress), status = pending)`.
2. **Effets de bord post-commit** :
   - Déclenchement asynchrone non bloquant du drain `AnilistSyncQueueService.drain()`.
   - Si `autoCleanupMode == afterRead` : évaluation de `StorageEvictionService.cleanupAfterRead(mangaId, chapterId)` (respectant `isProtected` et `keepLastChapters`).

### 4.3 Finalisation d'un Téléchargement & Éviction Quota
1. Écriture disque atomique de chaque page (`page_<i>.part` → `page_<i>.img`), reprise incrémentale si `page_<i>.img` existe déjà avec taille `> 0`.
2. Écriture de `manifest.json` sur disque (`status = completed`, `totalSizeBytes`).
3. **Transaction Drift** :
   - Upsert `mangas` (métadonnées complètes).
   - Upsert `downloaded_chapters` (`manifestStatus = completed`, `totalSizeBytes`, `downloadDate = nowUtc`, `lastAccessedAt = nowUtc`, `isProtected`).
   - Suppression de la tâche terminée dans `download_tasks`.
4. **Évaluation du Quota (`StorageEvictionService.enforceQuota`)** :
   - Calcule `SUM(totalSizeBytes)` des chapitres `completed`.
   - Si `> maxStorageLimitGB * 1_073_741_824` : sélectionne les chapitres `isProtected == false` présents dans `read_chapters`, ordonnés par `lastAccessedAt ASC, downloadDate ASC`.
   - Pour chaque chapitre évincé : suppression disque (`downloadStorage.deleteChapter`) puis suppression ligne Drift dans une transaction par chapitre.
   - Si quota toujours dépassé avec `0` chapitre éligible : marque `quotaBlocked = true` et met les tâches `pending` en pause avec erreur `ERR_STORAGE_QUOTA_EXCEEDED`.

### 4.4 Suppression d'un Chapitre ou Manga Téléchargé
- Ordre sûr **DB-first ou Disque-puis-DB réconciliable** :
  1. Suppression des fichiers disque (`deleteChapter` / `deleteAllForManga`).
  2. Transaction Drift : suppression dans `downloaded_chapters` et annulation éventuelle des `download_tasks` associées.
  3. Au démarrage, `reconcileDownloads()` détecte toute divergence disque ↔ DB et nettoie les `.part` > 24 h.

---

## 5. Tâches de Fond, Sync Hors-Ligne & Stockage

### 5.1 File de Synchronisation AniList (`AnilistSyncQueueService`)
- **Stockage** : table `pending_sync_mutations` (Drift).
- **Coalescing / Idempotence** :
  - Une seule entrée active par `(mangaId, mutationType)`.
  - Pour `updateProgress`, toute nouvelle valeur remplace l'ancienne uniquement par `max(oldProgress, newProgress)`.
- **Déclencheurs de drain** :
  1. Démarrage de l'application (après restauration du token sécurisé).
  2. Changement de connectivité (`connectivity_plus` : transition `none -> wifi|mobile`).
  3. Fin de lecture d'un chapitre / clic manuel « Synchroniser ma liste ».
- **Politique de Retry** :
  - Backoff exponentiel : `5 s`, `15 s`, `45 s`, `180 s`, `600 s` (max `10` tentatives avant statut `failedPermanent` affiché dans Profil avec bouton *Réessayer*).
  - HTTP `401` stoppe le drain et déclenche la révocation locale de session.
  - HTTP `429` respecte `Retry-After` sans incrémenter `retryCount`.

### 5.2 Gestionnaire de Téléchargement Persisté (`DownloadOrchestratorService`)
- **Concurrence** : `maxConcurrentDownloads = 3` (configurable `1..5`).
- **Persistance** : chaque ajout, changement d'état (`pending`, `preparing`, `downloading`, `paused`, `failed`) et progression de pages est persisté dans `download_tasks` (throttling DB toutes les `3` pages ou sur transition d'état).
- **Garde Wi-Fi (`downloadWifiOnly`)** :
  - Abonnement au flux `connectivity_plus`.
  - Si `downloadWifiOnly == true` et réseau != Wi-Fi : pause automatique (`pauseReason = waitingForWifi`) ; reprise automatique dès reconnexion Wi-Fi.
- **Nettoyage Différé (`autoCleanupMode == delayed`)** :
  - Évalué au démarrage et lors de la tâche périodique : supprime les chapitres `completed` avec `isProtected == false`, hors `keepLastChapters`, dont `read_chapters.readAt <= nowUtc - 24h`.

### 5.3 Veille Nouveaux Chapitres (`WorkManager` + `flutter_local_notifications`)
- **Tâche Android** : `Workmanager().registerPeriodicTask("kumo_chapter_update_check", "chapterUpdateCheck", frequency: Duration(hours: intervalHours))` avec `intervalHours ∈ {6, 12, 24}` (ou annulée si désactivée).
- **Contraintes WorkManager** : `networkType: downloadWifiOnly ? NetworkType.unmetered : NetworkType.connected`, `requiresBatteryNotLow: true`.
- **Exécution dans l'Isolate background** :
  1. Ouvre `KumoDatabase`, charge les mangas suivis (`favorites` ∪ `anilist_media_list_cache` où `status ∈ {CURRENT, REPEATING}` et `notificationsEnabled == true`).
  2. Pour chaque manga (délai `2 s` entre requêtes, timeout global `8 min`) : résout uniquement via son association existante (ou dernière source connue), appelle `findChapters()`, compare le plus grand `numericNumber` (et les nouveaux `chapterId`) à `chapter_update_state.lastKnownChapterId`.
  3. Met à jour `chapter_update_state` et émet une notification locale Android sur le canal `kumo_new_chapters` (avec payload `mangaId` permettant d'ouvrir directement `MangaDetailsScreen` au tap).

---

## 6. Spécification des Variables d'Environnement & Build (`--dart-define`)

Ces variables sont synchronisées **1:1** avec le fichier racine `.env.example` (généré en Phase 4) et injectées au build Flutter via `--dart-define` ou `--dart-define-from-file=.env` :

| Variable | Requis | Défaut | Sensibilité | Usage |
| :--- | :---: | :--- | :--- | :--- |
| `ANILIST_CLIENT_ID` | Non | `47683` | Publique (OAuth Implicit) | Identifiant client public AniList dans `AppConfig.anilistClientId` |
| `DEFAULT_ANIME_SAMA_URL` | Non | `https://anime-sama.to/` | Publique | URL HTTPS par défaut du connecteur `AnimeSamaConnector` (validée anti-SSRF) |
| `MANGADEX_API_BASE_URL` | Non | `https://api.mangadex.org/` | Publique | Base HTTPS de l'API officielle MangaDex v5 |
| `APP_ENV` | Non | `development` | Publique | Environnement (`development`, `staging`, `production`) — contrôle le niveau de logs debug |
| `KEYSTORE_STORE_FILE` | Release uniquement | — | **Secret CI** | Chemin keystore Android pour `flutter build apk --release` (jamais commité) |
| `KEYSTORE_STORE_PASSWORD` | Release uniquement | — | **Secret CI** | Mot de passe du keystore Android (GitHub Secrets uniquement) |
| `KEYSTORE_KEY_ALIAS` | Release uniquement | — | **Secret CI** | Alias de clé de signature Android |
| `KEYSTORE_KEY_PASSWORD` | Release uniquement | — | **Secret CI** | Mot de passe de la clé de signature Android |

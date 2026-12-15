# Kumo — Glossaire & Langage Ubiquitaire (DDD)

> **Règle d'or (Ubiquitous Language)** : Chaque classe, variable, table SQLite/Drift, colonne, clé JSON, champ d'état Provider et paramètre de service dans le codebase **DOIT** utiliser exactement l'**Identifiant Canonique Code / DB (English)** défini dans ce document. Les synonymes listés dans la colonne *Synonymes Interdits* sont proscrits dans le code, les commentaires techniques et les schémas de données afin d'éliminer toute dérive sémantique.

---

## 1. Dictionnaire des Concepts Métier

| Terme Métier (Français) | Identifiant Canonique Code / DB (English) | Synonymes Interdits | Définition Métier Stricte |
| :--- | :--- | :--- | :--- |
| **Manga (Catalogue AniList)** | `AnilistManga` (`manga_id` / `anilist_manga_id`) | `Book`, `Comic`, `Series`, `Work` | Œuvre référencée par son identifiant entier unique AniList (`id > 0`), contenant métadonnées, titres (`romaji`, `english`, `native`), synonymes, couverture, bannière, genres, score moyen, statut de parution et format. |
| **Variantes de Titre** | `titleVariants` | `names`, `aliases_only`, `searchTerms` | Liste ordonnée et dédupliquée de toutes les appellations connues d'un `AnilistManga` utilisées pour la recherche sur une source : `titleEnglish`, `titleRomaji`, `synonyms[]` (AniList), `titleNative`. |
| **Source de Scans (Connecteur)** | `MangaSourceConnector` (`source_id`) | `Scraper`, `Website`, `Host`, `Plugin` | Module on-device implémentant le contrat standard de recherche, résolution de chapitres et extraction d'URLs de pages depuis un site externe compatible HTTPS (ex. `anime_sama`). |
| **Configuration de Source** | `MangaSourceConfiguration` | `SourceSettings`, `EndpointConfig`, `DomainConfig` | Objet valeur immuable encapsulant l'URL de base HTTPS normalisée (`baseUri`), la langue préférée et l'état d'activation d'un `MangaSourceConnector`, validé contre les règles SSRF. |
| **Candidat de Source** | `SourceMangaCandidate` (`source_manga_id`) | `SearchHit`, `RawResult`, `ScrapedItem` | Résultat brut renvoyé par un `MangaSourceConnector` lors d'une recherche (titre source, titres alternatifs `altTitles`, titres français `frenchAltTitles`, identifiant AniList croisé `linkedAnilistId`, URL de fiche `catalogueUrl`, URL de lecteur `readerUrl`, couverture `coverUrl`, langue, `sourceId`) avant ou après scoring. |
| **Résultat de Correspondance** | `SourceMatchResult` | `BestMatch`, `MatchGuess`, `LinkResult` | Évaluation déterministe associant un `AnilistManga` à un ou plusieurs `SourceMangaCandidate`, portant un score normalisé `matchScore` (`0.0` à `1.0`), un niveau de confiance (`MatchConfidenceTier`), un indicateur de repli linguistique `isLanguageFallback` (`VF -> VA`) et la liste ordonnée des candidats alternatifs. |
| **Profil de Goûts (Suggestions)** | `TasteProfile` (`RecommendationEngineService`) | `UserAlgo`, `AiPrefs`, `LikeVector` | Agrégat calculé localement à partir des favoris, de l'historique de lecture et de la liste AniList (poids des genres, formats/origines préférés et ensemble d'exclusion `excludedMangaIds`) alimentant les rails « Recommandé pour toi » et « Parce que tu lis… ». |
| **Filtres Catalogue** | `CatalogueFilterOptions` | `SearchParams`, `QueryBag` | Objet valeur immuable regroupant les filtres multi-critères de l'onglet Catalogue (`searchQuery`, `status`, `countryOfOrigin`, `format`, `genres`, `minScore`, `startYear`, `sort`). |
| **Association Manuelle (ou Validée)** | `ManualAssociation` (`source_associations`) | `CustomLink`, `Override`, `BookmarkLink` | Lien persistant par paire `(mangaId, sourceId)` liant explicitement un `AnilistManga` à un `SourceMangaCandidate` précis (`sourceTitle`, `cataloguePath`, `readerPath`, `language`, `isUserConfirmed`), contournant la recherche heuristique. |
| **Chapitre** | `MangaChapter` (`chapter_id`) | `Episode`, `Issue`, `VolumePart` | Unité de lecture appartenant à un manga sur une source donnée, identifiée de manière stable par `chapterId` (ex. `"1042"`, `"12.5"`), portant son titre, son `sourceIndex` hérité, sa liste ordonnée d'URLs de pages (`pageUrls`) et les en-têtes HTTP requis (`headers`). |
| **Numéro Numérique de Chapitre** | `numericNumber` | `chapterFloat`, `seqNum`, `index` | Valeur flottante (`double?`) extraite du `chapterId` (virgule normalisée en point) utilisée pour le calcul de progression AniList et les comparaisons numériques. |
| **Progression de Lecture Locale** | `ChapterReadingProgress` (`reading_progress`) | `Bookmark`, `Cursor`, `LastPosition` | État exact de reprise pour un `mangaId` : `chapterId`, `pageIndex` (base 1), `pageOffsetFraction` (`0.0` à `1.0`), `chapterProgress` (`0.0` à `1.0`), `completed` (`bool`) et `updatedAt` (UTC). |
| **Historique des Chapitres Lus** | `ReadChapterRecord` (`read_chapters`) | `VisitedChapters`, `DoneList`, `HistoryLog` | Ensemble persistant des paires `(mangaId, chapterId)` marquées comme lues (avec horodatage `readAt` UTC et prise en charge descendante des identifiants `legacy_index:<n>`). |
| **Entrée de Bibliothèque Unifiée** | `LibraryEntry` | `LibraryItem`, `SavedManga`, `CollectionRow` | Vue agrégée en lecture combinant pour un `AnilistManga` ses indicateurs `isLocalFavorite`, `isAnilistFollowed`, `hasDownloads`, son statut/progression AniList, sa progression locale, `lastReadAt`, `addedAt` et `downloadedBytes`. |
| **Favori Local** | `LocalFavorite` (`favorites`) | `Starred`, `Liked`, `PinnedManga` | `AnilistManga` enregistré localement sur l'appareil indépendamment de tout compte AniList, avec date d'ajout `addedAt` (UTC). |
| **Lecture Récente** | `RecentlyReadEntry` (`recently_read`) | `RecentHistory`, `ResumeList` | Entrée de la file « Continuer la lecture » (plafonnée aux 10 derniers mangas ouverts/lus), ordonnée par `lastOpenedAt` décroissant. |
| **Entrée de Liste AniList** | `AnilistMediaListEntry` (`anilist_media_list_cache`) | `TrackerEntry`, `CloudRow`, `FollowRecord` | Enregistrement synchronisé depuis l'API GraphQL AniList (`entryId`, `mediaId`, `status`, `progress`, `repeat`, `updatedAt`) avec cache local hors-ligne. |
| **File de Synchronisation Différée** | `PendingAnilistSyncMutation` (`pending_sync_mutations`) | `OfflineQueue`, `SyncJob`, `RetryBuffer` | Mutation AniList (`updateProgress`, `setStatus`, `unfollow`) enregistrée en base locale lorsqu'une action survient hors-ligne ou échoue temporairement, rejouée de manière idempotente dès le retour du réseau. |
| **Tâche de Téléchargement** | `DownloadTask` (`download_tasks`) | `DownloadJob`, `FetchWorker`, `QueueItem` | Unité persistée dans la file de téléchargement représentant le téléchargement d'un `MangaChapter` pour un `AnilistManga` (statut, pages téléchargées/attendues, progression `0.0..1.0`, erreur, `queuedAt`, `isProtected`). |
| **Manifeste de Chapitre Téléchargé** | `DownloadManifest` (`manifest.json` + `downloaded_chapters`) | `ChapterMeta`, `OfflineReceipt` | Preuve d'intégrité d'un chapitre stocké sur disque (`mangaId`, `chapterId`, `title`, `expectedPages`, `presentPages`, `totalSizeBytes`, `downloadDate`, `lastAccessedAt`, `isProtected`, `status`, `version`). |
| **Téléchargement Hors-Ligne (Manga)** | `OfflineMangaDownload` | `CachedManga`, `LocalBundle` | Agrégat des chapitres téléchargés disponibles hors-ligne pour un `AnilistManga`, incluant leur taille cumulée exacte en octets (`totalSizeBytes`) et la date de dernière lecture. |
| **Quota de Stockage Hors-Ligne** | `maxStorageLimitGB` (`maxStorageLimitBytes`) | `CacheCap`, `DiskLimit`, `SpaceBudget` | Plafond de stockage en gigaoctets (`0` = illimité) appliqué aux chapitres téléchargés. Un dépassement déclenche la politique d'éviction LRU protégée. |
| **Écriture Atomique de Page** | `AtomicPageWrite` (`.part` -> `.img`) | `DirectSave`, `RawWrite` | Procédure d'écriture sur disque où chaque page image est écrite dans `page_<n>.part` avec `flush: true`, puis renommée atomiquement en `page_<n>.img` afin d'éviter toute corruption en cas d'arrêt brutal. |
| **Vérification de Nouveaux Chapitres** | `ChapterUpdateCheck` (`chapter_update_state`) | `Poller`, `FeedRefresh`, `CronPing` | Tâche périodique ou manuelle comparant le dernier `chapterId` / `numericNumber` connu localement pour un manga suivi/favori au dernier chapitre exposé par sa source active, afin d'émettre une notification locale. |
| **Jeton d'Accès AniList** | `AnilistAccessToken` (`anilist_access_token`) | `AuthCookie`, `ApiKey`, `SessionSecret` | Jeton OAuth 2.0 Bearer obtenu via le flux Implicit AniList (`mangaapp://callback`), stocké exclusivement dans `flutter_secure_storage` (Keystore Android / Keychain), jamais dans `SharedPreferences` ni en clair dans les logs. |
| **Erreur Applicative Structurée** | `AppError` (`ErrorType`) | `GenericException`, `ErrorString` | Enveloppe d'erreur typée traduisant toute exception technique (HTTP, GraphQL, TLS, Timeout, Parsing, Stockage, SSRF) en code canonique et message utilisateur français localisé. |
| **Verrouillage de l'Application** | `AppLock` (`AppLockController`, `AppLockState`) | `PinLock`, `Passcode`, `SecurityGate` | Barrière d'accès locale à l'interface de Kumo (ADR-0003), déverrouillée par la biométrie ou le code du téléphone via le système Android ; états `unlocked`, `locked`, `authenticating`. |
| **Délai de Reverrouillage** | `AppLockRelockDelay` (`app_lock_relock_delay_seconds`) | `Timeout`, `GracePeriod`, `LockTimer` | Durée minimale passée en arrière-plan au-delà de laquelle Kumo se reverrouille au retour : `immediate` (`0 s`), `oneMinute` (`60 s`, défaut), `fiveMinutes` (`300 s`), `fifteenMinutes` (`900 s`). |
| **Résultat d'Authentification** | `AppLockAuthResult` | `BioResult`, `AuthStatus` | Issue normalisée d'une demande au système : `success`, `canceled`, `failed`, `unavailable`, `lockedOut`. |

---

## 2. Énumérations Canoniques du Domaine

Toutes les valeurs d'énumérations persistées en base ou échangées en interne utilisent ces identifiants exacts :

### 2.1 `MangaLanguage`
Langue cible des scans sur les sources compatibles.
- `vf` — Version Française (défaut produit).
- `va` — Version Anglaise / Américaine.

### 2.2 `MatchConfidenceTier`
Niveau de certitude renvoyé par le moteur de correspondance intelligente « 4 Verrous » (`SourceMatchResult`).
- `exact` — Identifiant externe AniList vérifié (`linkedAnilistId == manga.id`), correspondance normalisée exacte (`score == 1.0`, sans conflit suite/spin-off) ou association manuelle confirmée (`ManualAssociation`).
- `high` — Correspondance automatique sûre (`score >= 0.92`, écart au 2e candidat de la même source `>= 0.08`, cohérence suite/spin-off et cohérence nombre de chapitres validées).
- `ambiguous` — Correspondance incertaine (`0.50 <= score < 0.92`, écart `< 0.08`, suspicion de suite/spin-off ou incohérence de chapitres) : **sélection utilisateur via comparateur visuel à couvertures requise**.
- `none` — Aucune correspondance fiable (`score < 0.50` ou liste vide) : **recherche manuelle requise**.

### 2.3 `AnilistMediaListStatus`
Statut de lecture d'un manga sur AniList (valeur API GraphQL + priorité d'affichage).
- `current` (`CURRENT`, priorité `0`) — En cours de lecture.
- `repeating` (`REPEATING`, priorité `1`) — Relecture.
- `planning` (`PLANNING`, priorité `2`) — À lire.
- `paused` (`PAUSED`, priorité `3`) — En pause.
- `completed` (`COMPLETED`, priorité `4`) — Terminé.
- `dropped` (`DROPPED`, priorité `4`) — Abandonné.

### 2.4 `AnilistFollowState`
État UI réactif du bouton de suivi AniList pour un `mediaId`.
- `disconnected` — Aucun compte AniList connecté.
- `notFollowed` — Connecté, manga absent de la liste AniList.
- `syncing` — Mutation GraphQL en cours (`SaveMediaListEntry` ou `DeleteMediaListEntry`).
- `followed` — Présent dans la liste AniList.
- `error` — Échec de la dernière mutation (message disponible via `followErrorFor(mediaId)`).

### 2.5 `ReadingDirection`
Mode d'affichage et sens de lecture dans `ReaderScreen`.
- `rtl` — Paginé de droite à gauche (sens japonais traditionnel, défaut).
- `ltr` — Paginé de gauche à droite.
- `webtoon` — Défilement vertical continu sans rupture de page.

### 2.6 `ImageFitMode`
Mode d'ajustement des planches dans le lecteur.
- `contain` — Adapte la planche entière dans le viewport (défaut).
- `width` — Ajuste sur la largeur de l'écran.
- `height` — Ajuste sur la hauteur de l'écran.
- `original` — Taille native de l'image (zoom/pan libre).

### 2.7 `ChapterSortOrder`
Ordre d'affichage des chapitres dans la fiche manga et le tiroir du lecteur.
- `descending` — Du plus récent au plus ancien (défaut fiche manga).
- `ascending` — Du chapitre 1 au plus récent (défaut navigation séquentielle lecteur).

### 2.8 `MainLibraryTab`
Onglets principaux de `LibraryScreen`.
- `anilist` — Mangas suivis sur AniList (avec sous-filtres par `AniListStatusCategory`).
- `favorites` — Favoris locaux enregistrés sur l'appareil.
- `downloaded` — Mangas ayant au moins un chapitre téléchargé complet.

### 2.9 `LibrarySortBy`
Critères de tri de `LibraryScreen` (tous fonctionnels, sans repli silencieux).
- `lastRead` — Date de dernière lecture locale décroissante (`ChapterReadingProgress.updatedAt`).
- `lastUpdated` — Date de dernière mise à jour AniList ou locale décroissante.
- `alphabeticalAsc` — Titre normalisé A → Z.
- `alphabeticalDesc` — Titre normalisé Z → A.
- `progress` — Dernier numéro de chapitre lu décroissant (local ou AniList).
- `score` — Note moyenne AniList décroissante (`averageScore`).
- `dateAdded` — Date d'ajout en favoris / bibliothèque décroissante (`addedAt`).
- `downloadSize` — Espace disque total téléchargé décroissant (`totalSizeBytes`).

### 2.10 `DownloadTaskStatus`
États de la machine à états d'une tâche dans la file de téléchargement persistée.
- `pending` — En attente d'un slot libre (ou en attente de Wi-Fi si `downloadWifiOnly == true`).
- `preparing` — Préparation du répertoire disque et validation des métadonnées.
- `downloading` — Téléchargement actif page par page.
- `paused` — Mis en pause par l'utilisateur ou automatiquement suite à la perte du Wi-Fi.
- `completed` — Toutes les pages téléchargées, manifeste écrit et vérifié.
- `incomplete` — Chapitre partiellement présent sur disque (détecté au démarrage ou reprise partielle).
- `failed` — Échec réseau/HTTP/stockage (reprise manuelle possible).
- `canceled` — Annulé par l'utilisateur (fichiers temporaires purgés).

### 2.11 `ManifestStatus`
État d'intégrité persisté dans `manifest.json` et en base Drift.
- `completed` — `presentPages == expectedPages` et tous les fichiers `.img` existent.
- `incomplete` — Pages manquantes ou écriture interrompue.
- `failed` — Échec définitif lors de l'écriture ou corruption détectée.

### 2.12 `AutoCleanupMode`
Politique de nettoyage automatique des chapitres téléchargés après lecture.
- `disabled` (`0`) — Aucun nettoyage automatique (défaut).
- `afterRead` (`1`) — Suppression immédiate dès que le chapitre est marqué lu (sauf si `isProtected == true` ou couvert par `keepLastChapters`).
- `delayed` (`2`) — Suppression différée 24 h après la complétion de lecture (évaluée au démarrage et en arrière-plan, respectant `isProtected` et `keepLastChapters`).

### 2.13 `SyncMutationType` & `SyncQueueStatus`
File de synchronisation AniList hors-ligne.
- `SyncMutationType` : `updateProgress`, `setStatus`, `unfollow`.
- `SyncQueueStatus` : `pending`, `inFlight`, `failedPermanent`.

### 2.14 `SourceHealthStatus`
Résultat du diagnostic de santé d'un `MangaSourceConnector`.
- `healthy` — Connexion HTTPS OK et structure HTML/JSON reconnue.
- `unreachable` — Domaine injoignable ou erreur DNS/socket.
- `timeout` — Délai dépassé (`15 s`).
- `invalidCertificate` — Certificat TLS invalide ou expiré.
- `unexpectedStatus` — Code HTTP hors `200..299` (ex. 403 Cloudflare, 502, 503).
- `unrecognizedStructure` — HTTP 200 mais sélecteurs/format attendus absents.

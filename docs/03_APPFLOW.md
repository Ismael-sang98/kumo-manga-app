# Kumo — Flux Utilisateurs, Navigation & Machines à États (`APPFLOW`)

**Version** : 2.0  
**Références** : [01_PRD.md](01_PRD.md) · [02_TRD_EXIGENCES_TECHNIQUES.md](02_TRD_EXIGENCES_TECHNIQUES.md) · [09_RBAC_PERMISSIONS.md](09_RBAC_PERMISSIONS.md)

---

## 1. Cartographie Complète des Écrans, Modales & Points d'Entrée

### 1.1 Arborescence de Navigation Principale

```mermaid
flowchart TD
    LAUNCH["Lancement App (Splash + Migration Drift)"] --> MAIN["MainScreen (Bottom Navigation Glassmorphism)"]
    NOTIF["Notification Locale (Nouveau Chapitre)"] --> DETAILS["MangaDetailsScreen (/manga/:id)"]
    OAUTH_CB["Deep-Link mangaapp://callback"] --> LOGIN["AnilistLoginScreen (/auth/anilist)"]

    MAIN --> TAB0["Tab 0: HomeScreen — Accueil (/home)"]
    MAIN --> TAB_CAT["Tab 1: SearchScreen — Catalogue (/explore)"]
    MAIN --> TAB1["Tab 2: LibraryScreen — Bibliothèque (/library)"]
    MAIN --> TAB2["Tab 3: DownloadsScreen — Téléchargements (/downloads)"]

    TAB0 --> PROFILE["ProfileScreen — Profil & Paramètres (/profile)"]
    TAB0 --> LIST["MangaListScreen — Voir plus (/explore/list/:category)"]
    TAB0 --> DETAILS
    TAB0 --> READER
    TAB_CAT --> DETAILS
    TAB_CAT --> QUICK_PREVIEW["Sheet: QuickPreviewSheet (Appui long)"]
    TAB_CAT --> CAT_FILTER["Sheet: CatalogueFilterSheet"]
    LIST --> DETAILS

    TAB1 --> DETAILS
    TAB1 --> FILTER_SHEET["Sheet: LibraryFilterSheet"]
    TAB1 --> CTX_SHEET["Sheet: Menu Contextuel Bibliothèque"]

    TAB2 --> DETAILS
    TAB2 --> DL_SETTINGS["Sheet: DownloadSettingsSheet"]

    DETAILS --> MATCH_SHEET["Sheet: Sélecteur de Candidats / Recherche Manuelle"]
    DETAILS --> STATUS_SHEET["Sheet: Statut AniList"]
    DETAILS --> READER["ReaderScreen — Lecteur Immersif (/manga/:id/read/:chapterId)"]

    READER --> READER_SET["Sheet: ReaderSettingsSheet"]
    READER --> READER_CHAP["Sheet: ReaderChaptersSheet"]

    PROFILE --> LOGIN
    PROFILE --> SOURCE_CFG["Section / Sheet: Gestion Multi-Sources & Notifications"]
```

### 1.2 Registre Exhaustif des Routes & Écrans

| Screen ID | Route / Identifiant | Accès Requis | Rôle Fonctionnel | Transitions Entrantes | Transitions Sortantes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `S-01` | `MainScreen` (`/`) | Tous | Shell principal avec 4 onglets (*Accueil*, *Catalogue*, *Bibliothèque*, *Téléchargements*) + barre inférieure Glassmorphism. | Démarrage App | Bascule onglets `S-02A`, `S-02`, `S-03`, `S-04` |
| `S-02A` | `HomeScreen` (`/home`) | Tous (mode dégradé si `GUEST_OFFLINE`) | Vitrine éditoriale *MANGA Plus / WEBTOON* : pilules rapides (*Tout / En cours / Manga / Manhwa*), bannière Hero *À la une*, *Continuer la lecture 1-clic* (vers `ReaderScreen`), *Suggestions Pour toi & Parce que tu lis…*, *Top 10 numéroté*, rails *En cours de diffusion*, *Nouvelles séries*, *Manhwa*, *Mieux notés*. | Tab 0 | `S-05` (*Voir plus*), `S-06` (Fiche Manga), `S-07` (Reprise directe Lecteur), `S-08` (Profil) |
| `S-02` | `SearchScreen` (`/explore`) | Tous (mode dégradé si `GUEST_OFFLINE`) | Onglet *Catalogue* complet : recherche debounced `600 ms`, panneau de filtres multi-critères (Statut *En cours/Terminé*, *Manga/Manhwa/Manhua*, Multi-genres FR, Tri), bouton *Surprends-moi*, grille infinie dense avec *Aperçu rapide* au maintien. | Tab 1 | `S-06` (Fiche Manga), `M-08` (Filtres Catalogue), `M-09` (QuickPreviewSheet) |
| `S-03` | `LibraryScreen` (`/library`) | Tous | Bibliothèque unifiée 3 onglets (*AniList*, *Favoris locaux*, *Téléchargés*), sous-filtres statut AniList, recherche locale, 8 tris réels, vue Grille/Liste, menu contextuel fonctionnel. | Tab 1, raccourci hors-ligne `S-02` | `S-06` (Fiche Manga), `M-01` (Filtres), `M-02` (Menu contextuel + suppression téléchargements) |
| `S-04` | `DownloadsScreen` (`/downloads`) | Tous | File de téléchargement persistée (En cours / En attente / Pause / Erreur / Wi-Fi) + liste des mangas téléchargés avec taille en Mo/Go, jauge quota stockage et accès réglages téléchargement. | Tab 2 | `S-06` (Fiche Manga), `M-03` (DownloadSettingsSheet) |
| `S-05` | `MangaListScreen` (`/explore/list/:category`) | `GUEST_ONLINE` / `ANILIST_AUTHENTICATED` | Grille paginée infinie pour *Tendances actuelles* ou *Les plus populaires* avec bannière de connexion instable. | *Voir plus* depuis `S-02` | `S-06` (Fiche Manga), Retour `S-02` |
| `S-06` | `MangaDetailsScreen` (`/manga/:id`) | Tous (offline-first) | Fiche complète : bannière, couverture Hero, synopsis dépliable, genres, badges, bouton Favori, bouton Suivi AniList, sélecteur Source + Langue VF/VA, bandeau de correspondance ambiguë, bouton *Reprendre / Commencer*, liste chapitres (tri naturel, statut lu, téléchargement, protection `isProtected`). | `S-02`, `S-03`, `S-04`, `S-05`, Tap Notification locale | `S-07` (Lecteur), `M-04` (Sélecteur Candidats / Association Manuelle), `M-05` (Statut AniList) |
| `S-07` | `ReaderScreen` (`/manga/:id/read/:chapterId`) | Tous (local-first) | Lecteur plein écran immersif (`RTL` / `LTR` / `Webtoon`), zoom/pan, préchargement 3 pages, HUD auto-masqué `4 s`, barre de progression page, chapitre précédent/suivant, sauvegarde auto `500 ms`. | Chapitre ou *Reprendre* depuis `S-06`, changement chapitre `M-07` | `M-06` (ReaderSettingsSheet), `M-07` (ReaderChaptersSheet), Retour `S-06` |
| `S-08` | `ProfileScreen` (`/profile`) | Tous | Compte AniList (connexion/déconnexion, sync manuelle, compteur mutations différées), **bascule thème Clair/Sombre toujours visible**, gestion Multi-Sources (priorité, URL HTTPS, test connexion, langue VF/VA par défaut), réglages Veille & Notifications, version / confidentialité. | Avatar/Icône AppBar `S-02` | `S-09` (AnilistLoginScreen), Retour `S-02` |
| `S-10` | `AppLockScreen` (superposition `AppLockGate`, hors pile `Navigator`) | Verrou activé (`AppLockState.locked`) | Écran opaque reprenant le nuage du splash : déclenche automatiquement le dialogue système (empreinte, repli code du téléphone), bouton *Déverrouiller*, messages d'erreur, désactivation si `ERR_LOCK_UNAVAILABLE`. | Lancement à froid, retour d'arrière-plan après `relockDelay` | Route sous-jacente intacte (fondu `200 ms`) |
| `M-10` | `AppLockPromptSheet` | Premier lancement, appareil compatible, `app_lock_prompt_shown == false` | Feuille *Protéger Kumo* : *Activer le verrouillage* (authentification requise) ou *Plus tard*. Affichée une seule fois. | Fin de `KumoLaunchSequence` | `S-01` |
| `S-09` | `AnilistLoginScreen` (`/auth/anilist`) | `GUEST_ONLINE` / `ANILIST_SESSION_EXPIRED` | WebView OAuth verrouillée sur `*.anilist.co` interceptant `mangaapp://callback` avec contrôle CSRF `state`. | Bouton *Se connecter avec AniList* depuis `S-08` | Retour `S-08` avec `AnilistOAuthResult` |

---

## 2. Machines à États Finis (FSM)

### 2.1 Cycle de Résolution de Source (`SmartSourceMatchingService`)

```mermaid
stateDiagram-v2
    [*] --> CHECK_MANUAL : Ouverture Fiche Manga
    CHECK_MANUAL --> RESOLVED_CONFIRMED : Association manuelle active (isUserConfirmed = true)
    CHECK_MANUAL --> SEARCHING_PRIMARY : Aucune association manuelle
    SEARCHING_PRIMARY --> RESOLVED_AUTO : score = 1.0 (exact) OU score >= 0.80 & marge >= 0.08
    SEARCHING_PRIMARY --> AMBIGUOUS_PICKER : 0.50 <= score < 0.80 OU marge < 0.08
    SEARCHING_PRIMARY --> TRY_FALLBACK_SOURCE : score < 0.50 ou 0 candidat & autre source active
    SEARCHING_PRIMARY --> NO_MATCH : score < 0.50 & aucune autre source
    TRY_FALLBACK_SOURCE --> RESOLVED_AUTO : Candidat exact/high sur source secondaire
    TRY_FALLBACK_SOURCE --> AMBIGUOUS_PICKER : Candidats ambigus agrégés
    TRY_FALLBACK_SOURCE --> NO_MATCH : Aucun candidat fiable
    RESOLVED_AUTO --> AMBIGUOUS_PICKER : findChapters() renvoie 0 chapitre
    RESOLVED_AUTO --> CHAPTERS_READY : findChapters() >= 1 chapitre
    RESOLVED_CONFIRMED --> CHAPTERS_READY : findChapters() >= 1 chapitre
    RESOLVED_CONFIRMED --> MANUAL_SEARCH : Source cassée / utilisateur dissocie
    AMBIGUOUS_PICKER --> RESOLVED_CONFIRMED : Utilisateur choisit un candidat (sauvé ManualAssociation)
    AMBIGUOUS_PICKER --> MANUAL_SEARCH : Utilisateur clique "Rechercher autrement"
    NO_MATCH --> MANUAL_SEARCH : Utilisateur lance recherche manuelle
    MANUAL_SEARCH --> RESOLVED_CONFIRMED : Utilisateur sélectionne un résultat
    CHAPTERS_READY --> MANUAL_SEARCH : Utilisateur clique "Changer de source / corriger"
```

- **Transitions strictement interdites** :
  - `SEARCHING_PRIMARY -> CHAPTERS_READY` lorsque le candidat n'est pas vérifié par ID AniList (`linkedAnilistId != manga.id`) ET que `score < 0.92` ou `(score >= 0.92 && margin < 0.08 && score < 1.0)` ou en cas de divergence suite/spin-off / incohérence chapitres (zéro ouverture silencieuse d'un faux positif).
  - `NO_MATCH -> RESOLVED_AUTO` (jamais d'auto-sélection sur un candidat `< 0.50`).
  - Lorsqu'aucun chapitre `VF` n'est disponible mais qu'une source certifiée possède des chapitres `VA`, transition contrôlée vers `CHAPTERS_READY` avec `isLanguageFallback = true` et badge *« VF indisponible · Lecture en VA »*.

### 2.2 Cycle de Vie d'une Tâche de Téléchargement (`DownloadTaskStatus`)

```mermaid
stateDiagram-v2
    [*] --> pending : enqueueDownload()
    pending --> preparing : Slot libre (< 3) & réseau OK (Wi-Fi si requis)
    pending --> paused : Perte Wi-Fi (downloadWifiOnly) OU pauseDownload()
    pending --> canceled : cancelDownload()
    preparing --> downloading : Répertoire prêt & pages > 0
    preparing --> failed : 0 page OU erreur IO
    downloading --> paused : pauseDownload() OU perte Wi-Fi (conserve pages .img déjà écrites)
    downloading --> canceled : cancelDownload() (purge fichiers)
    downloading --> failed : Timeout / HTTP non-2xx / ENOSPC (conserve .img si retryable)
    downloading --> completed : Toutes pages écrites + manifest.json + commit Drift
    paused --> pending : resumeDownload() OU retour Wi-Fi
    paused --> canceled : cancelDownload() (purge fichiers)
    failed --> pending : resumeDownload() / retry (reprise incrémentale)
    failed --> canceled : cancelDownload() (purge fichiers)
    incomplete --> pending : Retéléchargement des pages manquantes
    completed --> [*] : Retiré de download_tasks (déplacé dans downloaded_chapters)
    canceled --> [*] : Supprimé de download_tasks
```

- **Transitions strictement interdites** :
  - `completed -> downloading` ou `completed -> paused` (un chapitre complété est immuable jusqu'à suppression explicite ou éviction).
  - `downloading -> completed` tant que `presentPages < expectedPages` ou `manifest.json` non écrit.
  - `pending -> downloading` lorsque `downloadWifiOnly == true` et réseau != Wi-Fi, ou lorsque `quotaBlocked == true`.

### 2.3 Cycle de Session AniList & File de Synchronisation Différée

```mermaid
stateDiagram-v2
    [*] --> DISCONNECTED : Aucun token en flutter_secure_storage
    [*] --> RESTORING : Token présent au démarrage
    DISCONNECTED --> AUTHENTICATING : Clic "Se connecter avec AniList"
    AUTHENTICATING --> VERIFYING_TOKEN : Callback mangaapp://callback valide (CSRF state OK)
    AUTHENTICATING --> DISCONNECTED : Annulé / Erreur OAuth / CSRF invalide
    VERIFYING_TOKEN --> AUTHENTICATED : ViewerVerification OK + écriture SecureTokenStorage
    VERIFYING_TOKEN --> DISCONNECTED : Token invalide
    RESTORING --> AUTHENTICATED : Session cache restaurée + ViewerQuery OK (ou mode offline)
    RESTORING --> SESSION_EXPIRED : HTTP 401
    AUTHENTICATED --> SESSION_EXPIRED : HTTP 401 sur toute requête GraphQL
    AUTHENTICATED --> DISCONNECTED : disconnect() (purge atomique token + cache + queue)
    SESSION_EXPIRED --> DISCONNECTED : Purge atomique effectuée
```

- **Cycle `PendingAnilistSyncMutation`** : `pending -> inFlight -> (supprimée sur succès | pending avec nextRetryAt backoff sur erreur réseau/429 | failedPermanent après 10 échecs)`. **Interdit** : rejouer une mutation lorsque l'état session est `DISCONNECTED` ou `SESSION_EXPIRED`.

---

### 2.4 Cycle du Verrouillage (`AppLockState`, ADR-0003)

```mermaid
stateDiagram-v2
    [*] --> locked : lancement et isEnabled
    [*] --> unlocked : lancement et !isEnabled
    locked --> authenticating : affichage S-10 / bouton Déverrouiller
    authenticating --> unlocked : success
    authenticating --> locked : canceled / failed / lockedOut / unavailable
    unlocked --> unlocked : paused puis resumed avant relockDelay
    unlocked --> locked : resumed et (now - pausedAt) >= relockDelay
    unlocked --> unlocked : désactivation (authentification réussie)
```

## 3. Diagrammes de Séquence Critiques (End-to-End)

### 3.1 Ouverture Fiche Manga & Correspondance Intelligente Multi-Sources

```mermaid
sequenceDiagram
    actor U as Utilisateur
    participant UI as MangaDetailsScreen
    participant LP as LibraryProvider / Drift
    participant MS as SmartSourceMatchingService
    participant AS as AnimeSamaConnector
    participant MD as MangaDexConnector

    U->>UI: Ouvre la fiche d'un AnilistManga
    par Affichage Hors-Ligne Immédiat
        UI->>LP: getDownloadedChapters(mangaId)
        LP-->>UI: Chapitres locaux immédiats (si présents)
    and Résolution Source Réseau
        UI->>MS: resolve(manga, activeSources, preferredLang)
        MS->>LP: getManualAssociation(mangaId, sourceId)
        alt Association manuelle existante
            MS->>AS: findChapters(savedCandidate)
            AS-->>MS: List<MangaChapter>
            MS-->>UI: SourceMatchResult(exact, chapters)
        else Pas d'association manuelle
            MS->>AS: search(titleVariants + synonyms, lang)
            AS-->>MS: List<SourceMangaCandidate>
            MS->>MS: Calcule S_final (Jaccard+Levenshtein+Containment * 0.85^d)
            alt score >= 0.80 et marge >= 0.08
                MS->>AS: findChapters(bestCandidate)
                AS-->>MS: List<MangaChapter>
                MS-->>UI: SourceMatchResult(high, chapters)
            else score < 0.50 (échec source primaire)
                MS->>MD: search(titleVariants + synonyms, lang)
                MD-->>MS: List<SourceMangaCandidate>
                MS-->>UI: SourceMatchResult(high / ambiguous / none)
            else 0.50 <= score < 0.80 (ambigu)
                MS-->>UI: SourceMatchResult(ambiguous, top5Candidates)
                UI->>U: Affiche Bandeau + Bottom Sheet 5 candidats
                U->>UI: Sélectionne le bon candidat
                UI->>LP: saveManualAssociation(isUserConfirmed: true)
                UI->>AS: findChapters(selectedCandidate)
                AS-->>UI: List<MangaChapter>
            end
        end
    end
```

### 3.2 Lecture Hors-Ligne → Complétion → File de Sync Différée & Reconnexion

```mermaid
sequenceDiagram
    actor U as Utilisateur (Connecté AniList, Hors-Ligne)
    participant R as ReaderScreen
    participant DB as KumoDatabase (Drift ACID)
    participant EV as StorageEvictionService
    participant SQ as AnilistSyncQueueService
    participant AL as AniList GraphQL API

    U->>R: Atteint dernière page du Chapitre 42
    R->>DB: transaction: upsert read_chapters + reading_progress(completed=1) + upsert pending_sync_mutations(progress=42)
    DB-->>R: Commit OK
    opt autoCleanupMode == afterRead & !isProtected
        R->>EV: cleanupAfterRead(mangaId, "42")
        EV->>DB: Supprime fichiers + ligne downloaded_chapters
    end
    R->>SQ: triggerDrain()
    SQ-->>R: Hors-ligne détecté — mutation conservée (pending)
    Note over SQ: Plus tard — connectivity_plus signale Wi-Fi / 4G
    SQ->>DB: Lit pending_sync_mutations éligibles
    SQ->>AL: Query CurrentProgress(mediaId, userId)
    AL-->>SQ: remoteProgress = 38
    SQ->>SQ: safeProgress = max(42, 38) = 42
    SQ->>AL: Mutation SaveProgress(progress: 42)
    AL-->>SQ: OK (entry mise à jour)
    SQ->>DB: Supprime mutation + met à jour anilist_media_list_cache
```

### 3.3 Veille Nouveaux Chapitres (`WorkManager`) → Notification Locale

```mermaid
sequenceDiagram
    participant WM as Android WorkManager
    participant UC as ChapterUpdateCheckerService
    participant DB as KumoDatabase (Drift)
    participant SRC as MangaSourceConnector
    participant NOTIF as LocalNotificationService
    actor U as Utilisateur

    WM->>UC: Déclenchement périodique (réseau & batterie OK)
    UC->>DB: Charge mangas suivis (favorites + AniList CURRENT/REPEATING)
    loop Pour chaque manga (cadence max 1 req / 2 s)
        UC->>SRC: findChapters(associatedCandidate)
        SRC-->>UC: Chapitres triés
        UC->>DB: Compare avec chapter_update_state.lastKnownChapterId
        alt Nouveaux chapitres détectés
            UC->>DB: Met à jour chapter_update_state + lastNotifiedAt
            UC->>NOTIF: showNewChaptersNotification(mangaId, title, newCount)
        end
    end
    U->>NOTIF: Tape sur la notification
    NOTIF-->>U: Ouvre Kumo directement sur MangaDetailsScreen(/manga/:id)
```

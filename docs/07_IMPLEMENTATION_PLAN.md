# Kumo — Plan d'Implémentation par Tranches Verticales (`IMPLEMENTATION_PLAN`)

> **LOI D'EXÉCUTION SÉQUENTIELLE STRICTE** : Les tranches verticales ci-dessous s'exécutent dans l'ordre exact (`Slice 0 → Slice 6`). **La tranche `N + 1` ne peut pas démarrer tant que la tranche `N` n'a pas 100 % de ses cases cochées `[x]`, tous ses tests verts, la commande `./scripts/verify.sh` verte et ses critères d'acceptation validés.**

---

## Slice 0 — Fondation Clean Architecture, Qualité Stricte & Base SQLite / Drift

**Objectif** : Mettre en place l'outillage qualité strict, la base de données SQLite/Drift (13 tables WAL) et la migration ascendante unique sans perte depuis `SharedPreferences`, tout en maintenant 100 % des 19 suites de tests existantes au vert.

- [x] **Outillage & Analyse Stricte** :
  - [x] Activer `strict-casts`, `strict-inference`, `strict-raw-types` dans `analysis_options.yaml` et corriger les éventuels avertissements existants.
  - [x] Créer `scripts/verify.sh` exécutable (`dart format --output=none --set-exit-if-changed lib test && flutter analyze --fatal-infos --fatal-warnings && flutter test`) et aligner `.github/workflows/ci.yml`.
  - [x] Ajouter `drift`, `sqlite3_flutter_libs`, `drift_dev`, `build_runner` dans `pubspec.yaml` + `flutter pub get`.
- [x] **Schéma Base de Données (`04_DATABASE_SCHEMA.md`)** :
  - [x] Implémenter `lib/data/database/kumo_database.dart` (13 tables, `PRAGMA foreign_keys = ON`, `WAL`, 9 index, seed idempotent `anime_sama` + `mangadex`, `schemaVersion = 1`).
  - [x] Implémenter l'ouverture conditionnelle `database_connection_io.dart` / `database_connection_stub.dart` (compatibilité `flutter build web`).
  - [x] Générer `kumo_database.g.dart` via `dart run build_runner build --delete-conflicting-outputs`.
- [x] **Migration Unique ACID (`LegacyMigrationService`)** :
  - [x] Implémenter `lib/domain/services/legacy_migration_service.dart` transférant dans une transaction unique : favoris, récents, historique, progression, associations manuelles, manifestes offline, cache AniList et réglages (`legacy_migration_v1_done`).
  - [x] Implémenter les repositories de base (`LibraryRepository`, `SettingsRepository`, `SourceRepository`, `DownloadRepository`) branchés sur `KumoDatabase`.
- [x] **Tests Unitaires & Intégration** :
  - [x] Créer les factories de test dans `test/fixtures/test_factories.dart` et `test/fixtures/test_database.dart`.
  - [x] Tester le schéma Drift (`inMemory`), les contraintes `CHECK`/FK/cascades, le seed idempotent et la migration complète + partiellement corrompue + idempotente.
- [x] **Porte de Sortie Slice 0** :
  - [x] `./scripts/verify.sh` 100 % vert + `flutter build web` + `flutter build apk --debug` verts.

---

## Slice 1 — Architecture Multi-Sources & Moteur de Correspondance Intelligente (Anti-Faux Positifs)

**Objectif** : Éliminer les faux positifs de scraping en enrichissant AniList avec `synonyms`, en introduisant l'interface `MangaSourceConnector` (`AnimeSamaConnector` + `MangaDexConnector`) et `SmartSourceMatchingService` avec sélecteur de candidats UI.

- [x] **Modèles & Validation** :
  - [x] Enrichir `AnilistManga` (`synonyms`, `countryOfOrigin`, `titleVariants` complet) et mettre à jour toutes les requêtes GraphQL AniList dans `AnilistProvider` / `AnilistRepository`.
  - [x] Créer les modèles immutables `SourceMangaCandidate`, `ScoredMangaCandidate`, `SourceMatchResult`, `MatchConfidenceTier`, `ChapterPageBundle`.
  - [x] Étendre la validation anti-SSRF (`SourceUrlGuard`) pour couvrir aussi les nœuds CDN `MangaDex@Home`.
- [x] **Connecteurs Multi-Sources (`02_TRD`)** :
  - [x] Définir l'interface `lib/data/sources/manga_source_connector.dart`.
  - [x] Refactoriser `MangaSamaProvider` en `lib/data/sources/anime_sama_connector.dart` (en préservant la rétrocompatibilité des tests existants ou en les migrant proprement).
  - [x] Implémenter `lib/data/sources/mangadex_connector.dart` (`/ping`, `/manga`, `/manga/{id}/feed` filtrant `externalUrl == null` & `pages > 0`, `/at-home/server/{id}` avec TTL `14 min` et auto-refresh `403`, `User-Agent` officiel Kumo, gestion `429 Retry-After`).
- [x] **Service Domaine (`SmartSourceMatchingService` — Formule 1)** :
  - [x] Implémenter `normalizeTitle` (accents, ligatures, tags éditoriaux, équivalences phonétiques romaji, ponctuation).
  - [x] Implémenter le scoring exact `S_final = max(0.45*J + 0.30*L + 0.25*C) * 0.85^d`, le repli borné `>= 2` mots, la garde mono-mot (`<= 0.79`) et la décision `exact` / `high` / `ambiguous` / `none`.
  - [x] Implémenter l'orchestration multi-sources (association confirmée → source prioritaire → fallback source secondaire → agrégation candidats).
- [x] **Persistance & État** :
  - [x] Persister `source_configurations` (priorité, activation, URL, langue globale) et `source_associations` (par `(mangaId, sourceId)`, `isUserConfirmed`, `matchScore`) dans Drift via `MangaSourceProvider`.
- [x] **Intégration UI (`05_UI_UX_DESIGN.md`)** :
  - [x] Créer `SourceLanguageBar` (sélection rapide source + `VF/VA` + bouton *Corriger la correspondance*).
  - [x] Créer `SourceCandidatePickerSheet` (Glassmorphism, top 5 candidats avec badge pertinence % et recherche manuelle multi-sources).
  - [x] Mettre à jour `MangaDetailsScreen` pour ne **jamais** ouvrir silencieusement un candidat `< 0.80` et afficher le bandeau/sheet ambigu ; mettre à jour `ReaderScreen` pour utiliser `fetchChapterPages()` avec rafraîchissement transparent sur expiration MangaDex.
  - [x] Enrichir la section Multi-Sources dans `ProfileScreen` (Anime-Sama URL + MangaDex + priorité + langue par défaut).
- [x] **Tests Unitaires & Widgets** :
  - [x] Tester 100 % des cas de la Formule 1 (dont `"Solo Leveling"` vs `"Solo Bug Player"`, synonyme `"L'Attaque des Titans"`, garde mono-mot `"Kingdom"`, écart `< 0.08`, fallback MangaDex).
  - [x] Tester `MangaDexConnector` avec `MockClient` (`User-Agent`, filtrage externes, At-Home TTL & refresh `403`, `429`).
  - [x] Tests widgets : `SourceCandidatePickerSheet` (sélection -> sauvegarde `ManualAssociation`), `SourceLanguageBar`.
- [x] **Porte de Sortie Slice 1** :
  - [x] `./scripts/verify.sh` 100 % vert et critères anti-faux positifs validés.

---

## Slice 2 — Stabilisation UI, Bibliothèque Unifiée (8 Tris Réels) & Découpage Modulaire

**Objectif** : Corriger tous les défauts UI/fonctionnels audités dans l'existant et ramener les écrans monolithiques sous le plafond de modularité `<= 200` lignes.

- [x] **Persistance & Modèles Bibliothèque** :
  - [x] Enrichir `LibraryEntry` avec `lastReadAt`, `lastUpdatedAt`, `addedAt`, `downloadedBytes`.
  - [x] Implémenter les requêtes Drift dans `LibraryRepository` alimentant les **8 critères réels** de `LibrarySortBy` (`lastRead`, `lastUpdated`, `alphabeticalAsc`, `alphabeticalDesc`, `progress`, `score`, `dateAdded`, `downloadSize`).
- [x] **Corrections Fonctionnelles & UI (`05_UI_UX_DESIGN.md`)** :
  - [x] Corriger le menu contextuel de `LibraryScreen` : navigation directe vers `MangaDetailsScreen` (suppression de la route nommée cassée) et câblage complet de « Supprimer les téléchargements » avec boîte de dialogue de confirmation + suppression disque & Drift.
  - [x] Corriger le clipping du texte des `FilterChip` genres sur `SearchScreen` (`GenreFilterChip` avec padding généreux et cible `>= 48 dp`).
  - [x] Ajouter le dégradé bas sur `AppMangaCard` pour le contraste du score étoile et encapsuler `GlassSurface` dans `RepaintBoundary`.
  - [x] Rendre la carte *Apparence (Mode sombre / clair)* visible dans `ProfileScreen` **même lorsque l'utilisateur est déconnecté**.
  - [x] Réutiliser `AppMangaCard` dans `MangaListScreen`.
- [x] **Refactorisation Modulaire (`<= 200` lignes/fichier)** :
  - [x] Découper `SearchScreen` (`1 029` lignes) en sous-widgets sous `lib/widgets/explore/` (`ExploreSearchBar`, `GenreChipsBar`, `ContinueReadingCarousel`, `MangaHorizontalSection`, `OfflineStateCard`).
  - [x] Découper `MangaDetailsScreen` (`1 363` lignes) en sous-widgets sous `lib/widgets/details/` (`MangaHeaderSliver`, `MangaActionBar`, `MangaSynopsisSection`, `ChapterListSection`, `ChapterListTile`).
- [x] **Tests Unitaires & Widgets** :
  - [x] Tests unitaires des 8 tris réels `LibrarySortBy`.
  - [x] Tests widgets : menu contextuel Bibliothèque (ouverture fiche & suppression téléchargements), toggle thème en mode déconnecté sur `ProfileScreen`, non-troncature des chips genres.
- [x] **Porte de Sortie Slice 2** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 3 — Synchronisation AniList Hors-Ligne & Isolation Compte

**Objectif** : Garantir zéro perte de progression lors de la lecture hors-ligne grâce à `pending_sync_mutations` (Drift), au drain automatique sur reconnexion et à l'isolation stricte par `anilist_user_id`.

- [x] **Adaptateur Connectivité** :
  - [x] Ajouter `connectivity_plus` dans `pubspec.yaml` et créer `ConnectivityAdapter` (`_io.dart` / `_stub.dart` + fake testable).
- [x] **Service Domaine (`AnilistSyncQueueService`)** :
  - [x] Brancher `anilist_media_list_cache` sur Drift (remplacement du cache `SharedPreferences`) avec vérification stricte `anilist_user_id`.
  - [x] Implémenter l'enregistrement ACID dans `pending_sync_mutations` lors d'un échec réseau/429 sur `updateProgress`, `setMediaListStatus` et `unfollowManga` (coalescing avec `max(progress)`).
  - [x] Implémenter le drain automatique (démarrage, retour connectivité, sync manuelle) avec respect strict de la Formule 2 (`max(local, remote)`), backoff exponentiel (`5s..600s`, max 10 essais), respect `429 Retry-After` et purge atomique sur `401`.
- [x] **Intégration UI** :
  - [x] Afficher dans `ProfileScreen` le badge discret du nombre de mutations en attente (`pendingCount`) + bouton *Réessayer* en cas de `failedPermanent`.
  - [x] Afficher un retour non bloquant (`ERR_ANILIST_SYNC_DEFERRED`) lors d'une action AniList hors-ligne.
- [x] **Tests Unitaires & Intégration** :
  - [x] Simuler lecture hors-ligne ch.42 -> mise en file -> reconnexion (`FakeConnectivityAdapter`) -> vérification `max(42, 38) = 42` et suppression de la file.
  - [x] Tester coalescing `ch.40` puis `ch.45` -> une seule mutation `45`.
  - [x] Tester isolation inter-comptes (`userId 1` -> `userId 2` purge le cache et la queue) et révocation `401`.
- [x] **Porte de Sortie Slice 3** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 4 — Téléchargements Persistés, Reprise Incrémentale, Wi-Fi Only & Éviction LRU Protégée

**Objectif** : Remplacer `DownloadManagerMixin` en mémoire par un orchestrateur persisté sur Drift avec reprise page-par-page, garde Wi-Fi, nettoyage différé 24h, `keepLastChapters`, protection `isProtected` et éviction LRU sous quota.

- [x] **Services Domaine (`DownloadOrchestratorService` & `StorageEvictionService`)** :
  - [x] Migrer la file de téléchargement dans `download_tasks` (Drift) et les chapitres terminés dans `downloaded_chapters` (avec `last_accessed_at` mis à jour à chaque ouverture dans `ReaderScreen`).
  - [x] Implémenter la reprise incrémentale : sauter les fichiers `page_<i>.img` déjà présents et non vides lors de la reprise d'une tâche `paused` / `failed` ou après redémarrage app.
  - [x] Câbler `downloadWifiOnly` avec `ConnectivityAdapter` (pause automatique `waitingForWifi` sur passage en cellulaire, reprise automatique dès retour Wi-Fi).
  - [x] Implémenter `StorageEvictionService` (Formule 5) :
    - Éviction LRU des chapitres **lus et non protégés** (`!isProtected && isRead`, `lastAccessedAt ASC`) jusqu'à `currentBytes <= limitBytes`.
    - Protection absolue des chapitres `isProtected == true` et non lus ; émission de `ERR_STORAGE_QUOTA_EXCEEDED` si quota toujours dépassé.
    - Nettoyage `afterRead` et `delayed` (`>= 24 h` après `readAt`) respectant `keepLastChapters` et `isProtected`.
  - [x] Implémenter la réconciliation démarrage (`cleanOrphans` + détection chapitres `incomplete`).
- [x] **Provider & UI (`DownloadsScreen` & `MangaDetailsScreen`)** :
  - [x] Créer `DownloadProvider` (désengorgeant `LibraryProvider`) + badge compteur actif sur l'onglet *Téléchargements* de `MainScreen`.
  - [x] Créer `StorageQuotaCard` et moderniser `DownloadsScreen` (remplacement `NetworkImage` par `CachedNetworkImage`, boutons pause/reprise/annuler/retry, indicateur *En attente de Wi-Fi*, bandeau `ERR_STORAGE_QUOTA_EXCEEDED`).
  - [x] Compléter `DownloadSettingsSheet` (`Wi-Fi uniquement`, sélecteur `Nettoyage auto: Désactivé / Après lecture / Différé 24h`, `Conserver N derniers chapitres`, sélecteur `Quota: Illimité / 1 / 2 / 5 / 10 Go`).
  - [x] Ajouter le bouton bouclier *Protéger contre l'éviction* (`isProtected`) sur les chapitres téléchargés dans `MangaDetailsScreen`.
- [x] **Tests Unitaires, Intégration & Widgets** :
  - [x] Tester la Formule 5 sur l'exemple numérique exact (`1 GB`, protégé, non lu, LRU) + cas `ERR_STORAGE_QUOTA_EXCEEDED`.
  - [x] Tester la persistance de file après recréation du service, la reprise incrémentale sans retélécharger les `.img` existants, la bascule Wi-Fi/cellulaire, `delayed 24h` et `keepLastChapters`.
  - [x] Tests widgets `DownloadsScreen` et `DownloadSettingsSheet`.
- [x] **Porte de Sortie Slice 4** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 5 — Veille Nouveaux Chapitres & Notifications Locales Android

**Objectif** : Détecter périodiquement les nouveaux chapitres pour les mangas suivis/favoris en arrière-plan Android et notifier l'utilisateur sans serveur intermédiaire.

- [ ] **Dépendances & Configuration Android** :
  - [ ] Ajouter `workmanager` et `flutter_local_notifications` dans `pubspec.yaml`.
  - [ ] Déclarer `ACCESS_NETWORK_STATE` et `POST_NOTIFICATIONS` (Android 13+) dans `android/app/src/main/AndroidManifest.xml` (zéro permission stockage externe).
  - [ ] Créer les adaptateurs injectables `BackgroundSchedulerAdapter` et `LocalNotificationAdapter` (`_io.dart` / `_stub.dart`).
- [ ] **Service Domaine (`ChapterUpdateCheckerService`)** :
  - [ ] Implémenter la vérification des mangas surveillés (`favorites` avec `notificationsEnabled = 1` ∪ `anilist_media_list_cache` `CURRENT`/`REPEATING`), cadence bornée `1 req / 2 s`, comparaison avec `chapter_update_state` (numéro max + nouveaux `chapterId`), mise à jour snapshot et déclenchement notification groupée.
  - [ ] Câbler le callback top-level `WorkManager` ouvrant `KumoDatabase` proprement dans l'Isolate background.
  - [ ] Câbler le tap sur notification pour ouvrir `MangaDetailsScreen` directement sur le `mangaId` concerné.
- [ ] **Intégration UI** :
  - [ ] Ajouter la section *Veille & Notifications* dans `ProfileScreen` : activation opt-in (demande `POST_NOTIFICATIONS` uniquement à cet instant), fréquence (`Désactivé`, `6 h`, `12 h`, `24 h`), bouton *Vérifier maintenant*.
  - [ ] Ajouter l'option d'exclusion individuelle des notifications par manga dans la fiche / menu favori.
- [ ] **Tests Unitaires & Widgets** :
  - [ ] Tester détection nouveau chapitre, zéro fausse alerte sur réordonnancement, respect `notificationsEnabled = false`, respect cadence et gestion d'erreur source isolée par manga.
  - [ ] Test widget de la section *Veille & Notifications* (demande permission uniquement sur toggle ON).
- [ ] **Porte de Sortie Slice 5** :
  - [ ] `./scripts/verify.sh` 100 % vert.

---

## Slice 6 — Identité Visuelle Originale Kumo & Durcissement Pré-Release (`PROD_CONFIG`)

**Objectif** : Remplacer définitivement les assets tiers par l'identité originale Kumo, passer l'audit complet `PROD_CONFIG.md` et livrer un pipeline APK signé prêt pour GitHub Releases.

- [ ] **Identité Visuelle Originale Kumo** :
  - [ ] Créer et intégrer le nouveau logo original nuage géométrique Kumo (`#D0BCFF → #A078FF` sur `#051424`) en remplacement de `asset/logo.png` (suppression définitive de l'illustration Naruto).
  - [ ] Régénérer les icônes adaptatives Android (`flutter_launcher_icons`) et le splash screen natif (`flutter_native_splash`).
  - [ ] Mettre à jour `README.md` avec captures actualisées et stack réelle (Drift + Multi-Sources + Smart Matching).
- [ ] **Audit Pré-Production (`docs/PROD_CONFIG.md`)** :
  - [ ] Configurer `android/app/build.gradle.kts` pour la signature release via variables d'environnement (`KEYSTORE_*`, jamais de clés commitées), `isMinifyEnabled = true`, `isShrinkResources = true` et règles ProGuard/R8 préservant Drift/WebView/WorkManager.
  - [ ] Ajouter un workflow GitHub Actions de release APK taguée (`v*.*.*`) publiant l'APK signé + checksum SHA-256 sur GitHub Releases.
  - [ ] Exécuter et valider 100 % des points de contrôle `docs/PROD_CONFIG.md` et l'audit sécurité TestForge (`test-security`).
- [ ] **Porte de Sortie Finale Slice 6** :
  - [ ] `./scripts/verify.sh` 100 % vert, `flutter build web`, `flutter build apk --release` (vérifié), et zéro erreur statique ou vulnérabilité `P0`/`P1`.

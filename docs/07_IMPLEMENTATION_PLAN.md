# Kumo — Plan d'Implémentation par Tranches Verticales (`IMPLEMENTATION_PLAN`)

> **LOI D'EXÉCUTION SÉQUENTIELLE STRICTE** : Les tranches verticales ci-dessous s'exécutent dans l'ordre exact (`Slice 0 → Slice 10`). **La tranche `N + 1` ne peut pas démarrer tant que la tranche `N` n'a pas 100 % de ses cases cochées `[x]`, tous ses tests verts, la commande `./scripts/verify.sh` verte et ses critères d'acceptation validés.**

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

- [x] **Dépendances & Configuration Android** :
  - [x] Ajouter `workmanager` et `flutter_local_notifications` dans `pubspec.yaml`.
  - [x] Déclarer `ACCESS_NETWORK_STATE` et `POST_NOTIFICATIONS` (Android 13+) dans `android/app/src/main/AndroidManifest.xml` (zéro permission stockage externe).
  - [x] Créer les adaptateurs injectables `BackgroundSchedulerAdapter` et `LocalNotificationAdapter` (`_io.dart` / `_stub.dart`).
- [x] **Service Domaine (`ChapterUpdateCheckerService`)** :
  - [x] Implémenter la vérification des mangas surveillés (`favorites` avec `notificationsEnabled = 1` ∪ `anilist_media_list_cache` `CURRENT`/`REPEATING`), cadence bornée `1 req / 2 s`, comparaison avec `chapter_update_state` (numéro max + nouveaux `chapterId`), mise à jour snapshot et déclenchement notification groupée.
  - [x] Câbler le callback top-level `WorkManager` ouvrant `KumoDatabase` proprement dans l'Isolate background.
  - [x] Câbler le tap sur notification pour ouvrir `MangaDetailsScreen` directement sur le `mangaId` concerné.
- [x] **Intégration UI** :
  - [x] Ajouter la section *Veille & Notifications* dans `ProfileScreen` : activation opt-in (demande `POST_NOTIFICATIONS` uniquement à cet instant), fréquence (`Désactivé`, `6 h`, `12 h`, `24 h`), bouton *Vérifier maintenant*.
  - [x] Ajouter l'option d'exclusion individuelle des notifications par manga dans la fiche / menu favori.
- [x] **Tests Unitaires & Widgets** :
  - [x] Tester détection nouveau chapitre, zéro fausse alerte sur réordonnancement, respect `notificationsEnabled = false`, respect cadence et gestion d'erreur source isolée par manga.
  - [x] Test widget de la section *Veille & Notifications* (demande permission uniquement sur toggle ON).
- [x] **Porte de Sortie Slice 5** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 6 — Identité Visuelle Originale Kumo & Durcissement Pré-Release (`PROD_CONFIG`)

**Objectif** : Remplacer définitivement les assets tiers par l'identité originale Kumo, passer l'audit complet `PROD_CONFIG.md` et livrer un pipeline APK signé prêt pour GitHub Releases.

- [x] **Identité Visuelle Originale Kumo** :
  - [x] Créer et intégrer le nouveau logo original nuage géométrique Kumo (`#D0BCFF → #A078FF` sur `#051424`) en remplacement de `asset/logo.png` (suppression définitive de l'illustration Naruto).
  - [x] Régénérer les icônes adaptatives Android (`flutter_launcher_icons`) et le splash screen natif (`flutter_native_splash`).
  - [x] Mettre à jour `README.md` avec captures actualisées et stack réelle (Drift + Multi-Sources + Smart Matching).
- [x] **Audit Pré-Production (`docs/PROD_CONFIG.md`)** :
  - [x] Configurer `android/app/build.gradle.kts` pour la signature release via variables d'environnement (`KEYSTORE_*`, jamais de clés commitées), `isMinifyEnabled = true`, `isShrinkResources = true` et règles ProGuard/R8 préservant Drift/WebView/WorkManager.
  - [x] Ajouter un workflow GitHub Actions de release APK taguée (`v*.*.*`) publiant l'APK signé + checksum SHA-256 sur GitHub Releases.
  - [x] Exécuter et valider 100 % des points de contrôle `docs/PROD_CONFIG.md` et l'audit sécurité TestForge (`test-security`).
- [x] **Porte de Sortie Finale Slice 6** :
  - [x] `./scripts/verify.sh` 100 % vert, `flutter build web`, `flutter build apk --release` (vérifié), et zéro erreur statique ou vulnérabilité `P0`/`P1`.

---

## Slice 7 — Moteur Source « 4 Verrous » Zéro Faux-Positif, Meilleure VF Auto, Repli VA Vérifié & Comparateur Visuel

**Objectif** : Éliminer les erreurs de correspondance Anime-Sama/MangaDex grâce au pont d'ID AniList exact (`attributes.links.al`), à l'injection des titres français officiels (`altTitles.fr`), à l'extraction complète Anime-Sama (`#titreAlter`, couvertures, dossiers chapitres réels), au seuil strict `0.92` + garde anti-suite/spin-off + cohérence chapitres, à l'arbitrage automatique de la VF la plus à jour, au repli VA vérifié avec badge et au comparateur visuel côte-à-côte.

- [x] **Modèles & Verrou 1 (Pont ID AniList & Titres Français)** :
  - [x] Enrichir `SourceMangaCandidate` (`linkedAnilistId`, `frenchAltTitles`, `isVerifiedAnilistId`), `ScoredMangaCandidate` (`isVerifiedAnilistId`, `hasSpinOffConflict`) et `SourceMatchResult` (`resolvedLanguage`, `isLanguageFallback`, `alternativeSourceIds`).
  - [x] Mettre à jour `MangaDexConnector.search()` pour extraire `attributes.links['al']`, `frenchAltTitles` (`altTitles` de clé `'fr'`) et interroger l'index métadonnées MangaDex sans perdre le pont ID lorsqu'une série n'a que des chapitres VA ou Anime-Sama VF.
- [x] **Verrou 2 (Extraction Complète Anime-Sama & Variantes Complètes)** :
  - [x] Mettre à jour `MangaSamaProvider` & `AnimeSamaConnector` pour extraire la miniature `img[src]` (`coverUrl`), les sous-titres `.asn-search-result p` et `#titreAlter` (`altTitles`), et préserver le titre catalogue face aux variantes d'édition tout en isolant les suites/spin-offs.
  - [x] Supprimer la troncature à `3` variantes dans `SmartSourceMatchingService` et injecter en tête les `frenchAltTitles` découverts via le pont MangaDex `links.al == manga.id`.
- [x] **Verrou 3 (Seuil `0.92`, Garde Suite/Spin-off, Cohérence Chapitres, Meilleure VF & Repli VA)** :
  - [x] Rehausser `highConfidenceThreshold` à `0.92`, ajouter la garde symétrique anti-suite/spin-off (`boruto`, `ragnarok`, `shippuden`, `blue vortex`, `gaiden`, `spin off`, `saison 2`, `part 2`, `re`, `four knights`) et la vérification de cohérence du nombre de chapitres par rapport à `AnilistManga.chapters` (`FINISHED`).
  - [x] Implémenter l'arbitrage parallèle multi-sources sélectionnant automatiquement la source certifiée ayant le dernier chapitre `VF` le plus avancé (`maxNumericChapter`), avec bascule automatique sur la `VA` certifiée (`isLanguageFallback = true`) lorsqu'aucun chapitre `VF` n'existe.
- [x] **Verrou 4 (Comparateur Visuel Côte-à-Côte & Badges UI)** :
  - [x] Mettre à jour `SourceCandidatePickerSheet` pour afficher la couverture AniList de référence à côté des miniatures `coverUrl` des candidats + badge `ID AniList vérifié`.
  - [x] Mettre à jour `SourceLanguageBar`, `MangaHeaderSliver` (`bestTitle` + sous-titre Romaji) et `MangaDetailsScreen` pour afficher le badge *« VF indisponible · Lecture en VA »* et l'action rapide *« Réinitialiser l'association »*.
- [x] **Tests Unitaires & Widgets Slice 7** :
  - [x] Tester le pont `links.al == manga.id` + injection du titre FR vers Anime-Sama, la garde anti-spinoff (*Solo Leveling* vs *Solo Leveling: Ragnarok*, *Naruto* vs *Boruto*), le seuil `0.92`, la cohérence chapitres, l'arbitrage meilleure VF (Anime-Sama vs MangaDex) et le repli automatique VA vérifié.
  - [x] Tester `SourceCandidatePickerSheet` (affichage couverture référence + badge `ID AniList vérifié`) et `SourceLanguageBar` (badge repli VA + réinitialisation association).
- [x] **Porte de Sortie Slice 7** :
  - [x] `./scripts/verify.sh` 100 % vert + scan sécurité statique TestForge vert.

---

## Slice 8 — Navigation 4 Onglets & Vitrine « Accueil » Standard Mondial (Hero, Top 10, En Cours & Reprise 1-Clic)

**Objectif** : Séparer la vitrine éditoriale *Accueil* de la recherche *Catalogue* (4 onglets), mettre en avant les mangas en cours de diffusion (`RELEASING`), le carrousel Hero, le Top 10 numéroté, les pilules rapides (*Tout / En cours / Manga / Manhwa*), la reprise de lecture directe en 1 clic et les titres lisibles `bestTitle`.

- [x] **Requêtes AniList & Modèles Vitrine** :
  - [x] Ajouter dans `AnilistProvider` les flux paginés mis en cache : *En cours populaires* (`status: RELEASING, sort: POPULARITY_DESC`), *Nouvelles séries en cours* (`status: RELEASING, sort: START_DATE_DESC` / `TRENDING_DESC`), *Les mieux notés* (`sort: SCORE_DESC`) et filtrage par portée (*Tout*, *En cours*, *Manga JP*, *Manhwa KR*).
  - [x] Harmoniser l'affichage des titres sur `AppMangaCard` et les carrousels sur `manga.bestTitle` + badge visuel *EN COURS* / *MANHWA*.
- [x] **Vitrine `HomeScreen` & Navigation 4 Onglets (`MainScreen`)** :
  - [x] Passer `MainScreen` à 4 destinations : *Accueil*, *Catalogue*, *Bibliothèque*, *Téléchargements*.
  - [x] Créer `HomeScreen` et ses sous-widgets modulaires (`<= 200` lignes) sous `lib/widgets/home/` : `HomeScopePillsBar`, `HeroSpotlightCarousel`, `TopTenNumberedCarousel`, et améliorer `ContinueReadingCarousel` avec barre de progression, badge nouveaux chapitres et bouton **Reprise 1-clic** ouvrant directement `ReaderScreen`.
- [x] **Tests Unitaires & Widgets Slice 8** :
  - [x] Tester les requêtes AniList *En cours* / portée *Manga-Manhwa*, la navigation 4 onglets, le `HeroSpotlightCarousel`, le `TopTenNumberedCarousel` et la reprise directe 1-clic.
- [x] **Porte de Sortie Slice 8** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 9 — Onglet « Catalogue » Pro (Filtres Multi-Critères, Genres FR, Surprends-moi, Aperçu Rapide) & Filtres Bibliothèque

**Objectif** : Offrir un explorateur de catalogue dense et puissant avec filtres multi-critères complets en français, bouton *Surprends-moi*, aperçu rapide au maintien sur toute carte, et compléter `LibraryFilterSheet` en Bibliothèque.

- [x] **Modèles & Requêtes Multi-Critères (`CatalogueFilterOptions`)** :
  - [x] Créer `CatalogueFilterOptions` (Statut `RELEASING`/`FINISHED`/`HIATUS`, Format/Origine `Manga JP`/`Manhwa KR`/`Manhua CN`/`One-shot`, Multi-genres avec dictionnaire français, Score minimum, Année, Tri `TRENDING_DESC`/`POPULARITY_DESC`/`SCORE_DESC`/`START_DATE_DESC`) et étendre `AnilistProvider.searchManga`.
- [x] **UI Catalogue, Surprends-moi & Aperçu Rapide** :
  - [x] Refactoriser `SearchScreen` en onglet *Catalogue* affichant directement une grille infinie dense (`2..6` colonnes), barre de recherche, chips de filtres actifs, `CatalogueFilterSheet` et bouton **« Surprends-moi »**.
  - [x] Créer `QuickPreviewSheet` (appui long sur `AppMangaCard` : couverture, synopsis, genres FR, statut *En cours*, note, actions rapides *Favori* / *Suivre AniList* / *Ouvrir la fiche*).
- [x] **Filtres Avancés Bibliothèque (`LibraryFilterSheet`)** :
  - [x] Enrichir `LibraryFilterOptions` et implémenter `LibraryFilterSheet` (*Statut de parution En cours / Terminé*, *Chapitres non lus à rattraper*, *Format Manga / Manhwa / Manhua*, *Genres*).
- [x] **Tests Unitaires & Widgets Slice 9** :
  - [x] Tester la construction GraphQL multi-critères, le filtrage Bibliothèque complet, `CatalogueFilterSheet`, `QuickPreviewSheet` et *Surprends-moi*.
- [x] **Porte de Sortie Slice 9** :
  - [x] `./scripts/verify.sh` 100 % vert.

---

## Slice 10 — Suggestions 360° (« Pour toi » & Similaires), Confort Séries Longues & Lecteur Auto-Format

**Objectif** : Livrer le moteur de recommandations personnalisées et similaires, le confort de navigation/téléchargement sur les séries longues et l'adaptation automatique `Webtoon` vs `Manga RTL` avec écran de fin de chapitre intelligent.

- [x] **Moteur de Suggestions 360° (`RecommendationEngineService`)** :
  - [x] Calculer `TasteProfile` (pondération des genres et origines depuis favoris + historique + AniList, exclusion stricte `excludedMangaIds`) pour alimenter les rails **« Recommandé pour toi »** et **« Parce que tu lis [Titre] »** sur `HomeScreen`.
  - [x] Ajouter la requête AniList `recommendations` & `relations` et intégrer les rails **« Si vous aimez ce titre »** et **« Œuvres liées »** en bas de `MangaDetailsScreen`.
- [x] **Ergonomie Séries Longues (`MangaDetailsScreen`)** :
  - [x] Ajouter la barre de **saut rapide / filtre de chapitres** (numéro de chapitre + filtres *Tous / Non lus / Téléchargés*).
  - [x] Remplacer le menu *Tout télécharger* brut par un sélecteur intelligent : *5 prochains non lus*, *10 prochains non lus*, *Tous les non lus*, *Tous les chapitres*.
- [x] **Lecteur Auto-Format & Fin de Chapitre Intelligente (`ReaderScreen`)** :
  - [x] Implémenter la détection automatique `ReadingDirection.webtoon` pour Manhwa/Manhua (`KR`/`CN`) et `ReadingDirection.rtl` pour Manga (`JP`), avec persistance d'override par manga (`reader_direction_manga_<id>` dans `SettingsRepository`).
  - [x] Créer `ReaderEndOfChapterSheet` / vue de fin proposant l'activation d'alerte 1-tap et des mangas similaires lorsque le dernier chapitre sorti d'une série `RELEASING` est atteint.
- [x] **Tests Unitaires & Widgets Slice 10** :
  - [x] Tester `RecommendationEngineService` (exclusion 100 % des mangas déjà connus + cold start), la détection auto Webtoon/RTL + override par manga, le saut/filtre chapitres, le téléchargement par lot 5/10 non lus et la vue de fin de chapitre.
- [x] **Porte de Sortie Finale Slice 10** :
  - [x] `./scripts/verify.sh` 100 % vert + `flutter build web` + `flutter build apk --debug` verts.

---

## Slice 11 — Verrouillage de l'Application par Empreinte Digitale (`AppLock`, ADR-0003)

**Objectif** : Permettre de protéger Kumo par un verrou local déverrouillé par empreinte digitale (repli code du téléphone), proposé au premier lancement, réglable dans le Profil, couvrant toutes les routes et masquant l'aperçu des applications récentes.

- [x] **Plateforme Android & Adaptateurs (`_io.dart` / `_stub.dart`)** :
  - [x] Ajouter `local_auth`, passer `MainActivity` en `FlutterFragmentActivity`, déclarer `USE_BIOMETRIC`, basculer `LaunchTheme` / `NormalTheme` (jour, nuit, v31) sur un parent `Theme.AppCompat.*.NoActionBar`.
  - [x] Créer `BiometricAuthAdapter` (`isAvailable`, `authenticate` → `AppLockAuthResult`, correspondance complète des `LocalAuthExceptionCode`) et `PrivacyScreenAdapter` (canal `kumo/privacy` → `setRecentsScreenshotEnabled`, API 33+).
- [x] **Domaine & État** :
  - [x] Implémenter `AppLockRelockDelay` et `AppLockPolicy.shouldLockOnResume` (Formule 7).
  - [x] Persister `app_lock_enabled`, `app_lock_relock_delay_seconds`, `app_lock_prompt_shown` dans `AppLockController` (`SharedPreferences` + miroir `SettingsRepository`, comme `SettingsProvider`).
  - [x] Implémenter `AppLockController` (`AppLockState`, cycle de vie `paused`/`resumed`/`inactive`, garde `authenticating`, `enable`/`disable` authentifiés, `setRelockDelay`, `markPromptShown`).
- [x] **UI** :
  - [x] `AppLockGate` (via `MaterialApp.builder`, couvre toutes les routes, voile de confidentialité sur `inactive`) et `AppLockScreen` (nuage du splash, dialogue automatique, états `ERR_LOCK_*`, désactivation si indisponible).
  - [x] `AppLockPromptSheet` (proposée une seule fois après `KumoLaunchSequence`) et carte *Sécurité* dans `ProfileScreen` (interrupteur + délai).
- [x] **Tests Unitaires & Widgets Slice 11** :
  - [x] Tester `AppLockPolicy` (100 %), `AppLockController` (adaptateurs factices, cycle de vie, garde d'authentification), `AppLockGate` / `AppLockScreen`, la feuille unique et la carte *Sécurité*.
- [x] **Porte de Sortie Slice 11** :
  - [x] `./scripts/verify.sh` 100 % vert + `flutter build web` + `flutter build apk --debug` verts.

---

## Slice 12 — Lecture Fluide, Liste de Chapitres Compacte & Mouvement Unifié (ADR-0004)

**Objectif** : Rendre la lecture fluide et attrayante, moderniser la liste des chapitres et unifier le mouvement de l'application, sans changement de schéma ni nouvelle dépendance.

- [x] **Lecteur (`ReaderScreen`)** :
  - [x] `ZoomableReaderPage` : double-tap animé centré, pincement `×1..×4`, `PageView` verrouillé pendant le zoom, panoramique seulement si zoomé ; tap latéral `280 ms`.
  - [x] `ReaderPagePlaceholder` (ratio `1:1,42` + numéro de page) et `ReaderPageImage` extraits ; plus de saut de hauteur en Webtoon.
  - [x] `ReaderHUD` en fondu + glissement, pastille du mode, cibles `48 dp` + infobulles ; `ReaderProgressIndicator` quand le HUD est masqué.
  - [x] `ReaderChapterIntro` (pastille `Chapitre N · Titre`, `1,6 s`) et `ReaderRoute` (fondu noir) pour l'ouverture et le changement de chapitre.
- [x] **Liste des chapitres** : `ChapterListTile` compacte `64 dp` (numéro, titre propre, état, chapitre en cours mis en avant avec progression et *Reprendre*).
- [x] **Mouvement unifié** : `StaggeredReveal` sur la liste des chapitres, la bibliothèque et `MangaListScreen` ; animations réduites respectées partout.
- [x] **Tests Unitaires & Widgets Slice 12** :
  - [x] Tester le zoom (verrouillage du `PageView`, retour `×1`), le repère de progression, la pastille d'introduction, la route du lecteur, la ligne de chapitre (titre propre, état en cours / lu) et `StaggeredReveal` (animations réduites).
- [x] **Porte de Sortie Slice 12** :
  - [x] `./scripts/verify.sh` 100 % vert + `flutter build web` + `flutter build apk --debug` verts.

# Kumo — Règles de Code & Architecture Propre (`CODING_RULES`)

**Stack** : Flutter / Dart `^3.12.2` · `provider` · `drift` (SQLite) · `http` / `html` · `flutter_secure_storage`  
**Références** : [ADR-0001](adr/0001-stack-and-architecture.md) · [GLOSSARY.md](GLOSSARY.md) · [02_TRD_EXIGENCES_TECHNIQUES.md](02_TRD_EXIGENCES_TECHNIQUES.md) · [ERROR_CATALOG.md](ERROR_CATALOG.md)

---

## 1. Les Commandements d'Ingénierie Flutter / Dart

1. **Typage Strict & Zéro `dynamic` Injustifié** :
   - Activer `strict-casts: true`, `strict-inference: true` et `strict-raw-types: true` dans `analysis_options.yaml` dès le Slice 0.
   - Interdiction de tout `dynamic` dans la couche domaine et les signatures publiques ; aux frontières JSON (`jsonDecode`), utiliser `Object?` puis valider explicitement (`is Map<String, Object?>`, `is List<Object?>`) avec des parseurs typés sûrs.
2. **Validation Systématique aux Frontières** :
   - Toute réponse externe (AniList GraphQL, HTML Anime-Sama, JSON MangaDex, callback OAuth `mangaapp://callback`, URL saisie par l'utilisateur) est validée avant d'entrer dans la couche domaine.
   - Toute URL de source ou de nœud CDN passe obligatoirement par la validation HTTPS + anti-SSRF (`MangaSourceConfiguration.normalizeBaseUri` / `SourceUrlGuard`).
3. **Modularité Stricte (`<= 200` lignes par widget / fichier UI)** :
   - Aucun écran ou widget ne doit dépasser **200 lignes** (objectif pour tous les nouveaux fichiers et découpage progressif des anciens fichiers monolithiques comme `SearchScreen` et `MangaDetailsScreen`).
   - Utiliser des constructeurs `const` partout où c'est possible et extraire les sous-widgets dans des fichiers dédiés sous `lib/widgets/<feature>/`.
4. **Modèles Immutables & Langage Ubiquitaire** :
   - Tous les modèles métier sont immutables (`final`, constructeur `const`, méthode `copyWith` typée).
   - Tous les noms de classes, propriétés, tables, colonnes et enums respectent **à la lettre** [GLOSSARY.md](GLOSSARY.md).
5. **Isolation Plateforme (`_io.dart` / `_stub.dart`)** :
   - Tout accès à `dart:io`, SQLite natif, `WorkManager` ou notifications Android passe par une interface abstraite avec import conditionnel (`_io.dart` / `_stub.dart`) afin de préserver la compilation Web CI (`flutter build web`).
6. **Injection de Dépendances Systématique** :
   - Tout service, connecteur ou repository accepte ses dépendances par constructeur (`http.Client`, `KumoDatabase`, `TokenStorage`, `DownloadStorage`, `ConnectivityAdapter`, `Clock`) afin de rester 100 % testable sans réseau ni disque réel.
7. **Zéro Logique Métier dans l'UI** :
   - Les `screens/` et `widgets/` ne doivent **jamais** exécuter de requêtes HTTP, de requêtes SQL Drift, de calculs de scoring, de calculs de quota ou de transitions de file de téléchargement. Ils lisent les `Providers` (`context.select` / `Consumer`) et déclenchent des intentions métier.
8. **Transactions ACID & Concurrence Sûre** :
   - Toute opération modifiant `>= 2` tables Drift (migration, `markChapterRead`, finalisation téléchargement, purge session `401`) s'exécute dans `database.transaction(() async { ... })`.
   - Tout `ChangeNotifier` garde un garde-fou `_disposed` avant `notifyListeners()` et ferme proprement ses ressources (`http.Client`, `StreamSubscription`, `Timer`) dans `dispose()`.

---

## 2. Arborescence Canonique des Dossiers

```text
lib/
├── main.dart                                # Point d'entrée, composition MultiProvider, thèmes
├── config/
│   ├── app_config.dart                      # Constantes --dart-define (ANILIST_CLIENT_ID, APP_ENV)
│   └── manga_source_configuration.dart      # Validation HTTPS & Anti-SSRF des URLs de sources
├── data/
│   ├── database/
│   │   ├── kumo_database.dart               # Définition Drift (13 tables, WAL, schemaVersion, migrations)
│   │   ├── kumo_database.g.dart             # Généré par build_runner (drift_dev)
│   │   ├── database_connection.dart         # Export conditionnel _io.dart / _stub.dart
│   │   ├── database_connection_io.dart
│   │   └── database_connection_stub.dart
│   ├── repositories/
│   │   ├── library_repository.dart          # Favoris, récents, progression, historique, tris SQL
│   │   ├── download_repository.dart         # Tasks persistées + chapitres téléchargés + quota
│   │   ├── anilist_repository.dart          # Client GraphQL AniList + cache liste + queue sync
│   │   ├── source_repository.dart           # Configurations de sources & associations manuelles
│   │   └── settings_repository.dart         # Table app_settings typée
│   ├── sources/
│   │   ├── manga_source_connector.dart      # Interface abstraite multi-sources + ChapterPageBundle
│   │   ├── anime_sama_connector.dart        # Connecteur Anime-Sama (scraping HTTPS VF/VA)
│   │   └── mangadex_connector.dart          # Connecteur MangaDex API v5 (FR/EN + At-Home 15 min)
│   └── storage/
│       ├── download_storage.dart            # Abstraction disque _io.dart / _stub.dart
│       ├── local_image_provider.dart        # ImageProvider local _io.dart / _stub.dart
│       └── token_storage.dart               # SecureTokenStorage (flutter_secure_storage) + Memory
├── domain/
│   ├── models/                              # Modèles immutables (AnilistManga, SourceMatchResult, etc.)
│   └── services/
│       ├── smart_source_matching_service.dart  # Formule 1 (normalisation, scoring, 3 niveaux)
│       ├── anilist_sync_queue_service.dart     # Drain idempotent anti-régression & backoff 429
│       ├── download_orchestrator_service.dart  # File persistée, reprise .img, garde Wi-Fi
│       ├── storage_eviction_service.dart       # Quota LRU protégé + nettoyage afterRead/delayed 24h
│       ├── chapter_update_checker_service.dart # Veille nouveaux chapitres & notifications locales
│       ├── legacy_migration_service.dart       # Migration unique ACID SharedPreferences -> Drift
│       └── anilist_oauth_service.dart          # Génération URI OAuth & validation callback CSRF
├── providers/                               # ChangeNotifier minces (adaptateurs UI)
│   ├── anilist_provider.dart
│   ├── library_provider.dart
│   ├── download_provider.dart
│   ├── manga_source_provider.dart
│   └── settings_provider.dart
├── screens/                                 # Écrans (<= 200 lignes, composition de sous-widgets)
├── widgets/                                 # Composants réutilisables organisés par feature
│   ├── explore/
│   ├── library/
│   ├── details/
│   ├── reader/
│   ├── downloads/
│   ├── profile/
│   └── shared/
├── theme/
│   └── app_theme.dart                       # Tokens AppThemeExtension + ThemeData Light/Dark
└── utils/
    ├── app_errors.dart                      # AppError + ErrorHandler mappé sur ERROR_CATALOG.md
    ├── chapter_sort.dart                    # Tri naturel déterministe (Formule 4)
    └── platform_adapters/                   # Connectivity, WorkManager, LocalNotifications (_io/_stub)
```

---

## 3. Direction des Dépendances par Couche

```text
Presentation (screens/, widgets/)
        │  lit état réactif & appelle actions
        ▼
State Adapters (providers/ — ChangeNotifier)
        │  orchestre les cas d'usage
        ▼
Domain (domain/services/, domain/models/ — Dart pur sans Flutter UI)
        │  persiste & interroge via contrats
        ▼
Data (data/repositories/, data/database/, data/sources/, data/storage/)
```

- **Interdit** : `domain/` ne doit **jamais** importer `package:flutter/material.dart`, `package:flutter/widgets.dart`, `screens/` ni `providers/`.
- **Interdit** : `screens/` et `widgets/` ne doivent **jamais** importer `package:http/http.dart`, `package:drift/drift.dart` ou `data/sources/` directement.

---

## 4. Gestion d'Erreurs, Logs & Hygiène Sécurité

1. **Conversion systématique** : toute exception attrapée en sortie de repository/service passe par `ErrorHandler.handle(error)` qui produit un `AppError` référencé dans [ERROR_CATALOG.md](ERROR_CATALOG.md).
2. **Zéro Fuite de Secrets dans les Logs** :
   - Utiliser `debugPrint` uniquement sous garde `kDebugMode` ; bannir `print()`.
   - Ne jamais journaliser `accessToken`, `Authorization`, `state` OAuth, fragments d'URL callback ou données privées.
3. **Sécurité Réseau & UI** :
   - Ne jamais désactiver la validation des certificats TLS (`badCertificateCallback` strictement interdit).
   - Ne jamais exposer de `JavaScriptChannel` dans `AnilistLoginScreen`.
   - Toujours isoler `BackdropFilter` dans `RepaintBoundary` et définir `memCacheWidth` sur les miniatures `CachedNetworkImage`.

---

## 5. Discipline Git, Formatage & Commande `verify`

- **Conventions de nommage** : fichiers `snake_case.dart`, types `UpperCamelCase`, membres/variables `lowerCamelCase`, tests `<module>_test.dart`.
- **Conventional Commits** : `feat(matching): add multi-variant smart source scorer`, `fix(library): wire context menu deletion and real sorting`, `refactor(db): migrate local persistence to drift`, `test(eviction): cover protected and unread lru quota rules`.
- **Porte Qualité Obligatoire (`./scripts/verify.sh`)** :
  ```bash
  dart format --output=none --set-exit-if-changed lib test \
    && flutter analyze --fatal-infos --fatal-warnings \
    && flutter test
  ```
  Aucune case `[ ]` de [07_IMPLEMENTATION_PLAN.md](07_IMPLEMENTATION_PLAN.md) ne peut être cochée `[x]` si cette commande échoue.

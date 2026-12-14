# Kumo — Matrice de Durcissement Pré-Production & Release Android (`PROD_CONFIG`)

> **Porte de Release Obligatoire** : Avant de publier un tag `v*.*.*` / APK sur GitHub Releases (Slice 6), chaque point de contrôle ci-dessous doit afficher le statut `✅ Validé`.

---

## 1. Sécurité Applicative & Zéro Fuite de Secrets / Tokens

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `SEC-01` | Stockage exclusif du `AnilistAccessToken` | Token écrit dans `SharedPreferences` ou SQLite en clair | Vérifier que `SecureTokenStorage` (`flutter_secure_storage` / Android Keystore) est l'unique stockage du token et que l'ancienne clé `anilist_token` est purgée. | ⏳ À vérifier |
| `SEC-02` | Zéro secret dans les logs & dépôt Git | `print()` ou `debugPrint()` exposant un Bearer token ou un keystore commité | Confirmer 0 secret dans le repo (`static-sec-scan.mjs`), 0 `print()`, logs debug encapsulés sous `kDebugMode` sans jamais logger `Authorization`, `access_token` ou `state`. | ⏳ À vérifier |
| `SEC-03` | Verrouillage OAuth WebView & CSRF | Redirection ouverte ou vol de token via domaine tiers | Vérifier `AnilistLoginScreen` (domaine `https://*.anilist.co` + `mangaapp://callback` uniquement, 0 `JavaScriptChannel`), `state` 32 octets `Random.secure()` vérifié dans `parseAnilistCallback`, révocation atomique sur `401`. | ⏳ À vérifier |
| `SEC-04` | Protection Anti-SSRF & TLS strict | Scraping vers `http://`, `localhost`, `127.0.0.1`, `169.254.169.254`, IP privée ou contournement certificat TLS | Vérifier `MangaSourceConfiguration` & `SourceUrlGuard` sur tous les connecteurs (`AnimeSamaConnector`, `MangaDexConnector`, `MangaDex@Home`), 0 `badCertificateCallback`, `usesCleartextTraffic="false"` dans `AndroidManifest.xml`. | ⏳ À vérifier |
| `SEC-05` | Isolation de domaine des en-têtes | Envoi du `Authorization: Bearer` AniList vers une source de scans ou CDN image | Vérifier par test unitaire que le Bearer token est envoyé exclusivement à `https://graphql.anilist.co`. | ⏳ À vérifier |

---

## 2. Intégrité Base Locale (SQLite / Drift) & Migrations

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `DB-01` | Mode WAL & Clés Étrangères | Corruption ou entrées orphelines après fermeture brutale | Vérifier `PRAGMA foreign_keys = ON` et `PRAGMA journal_mode = WAL` dans `beforeOpen` de `KumoDatabase`. | ⏳ À vérifier |
| `DB-02` | Migration ascendante unique & non destructive | Perte des favoris/historique des utilisateurs v1 lors de la mise à jour v2 | Valider par test d'intégration la migration ACID `SharedPreferences -> Drift` (données valides + JSON corrompus + idempotence). Zéro script `DROP TABLE` / seed destructif en `APP_ENV=production`. | ⏳ À vérifier |
| `DB-03` | Isolation multi-comptes AniList | Fuite de la liste du compte A lors de la connexion au compte B | Vérifier par test que tout changement d'`anilist_user_id` ou déconnexion purge `anilist_media_list_cache` et `pending_sync_mutations`. | ⏳ À vérifier |
| `DB-04` | Transactions ACID sur opérations critiques | Progression locale désynchronisée de l'historique ou de la file de sync | Vérifier l'usage de `db.transaction(...)` pour `LegacyMigrationService`, `markChapterRead`, finalisation téléchargement et purge session `401`. | ⏳ À vérifier |

---

## 3. Stockage Local, Fichiers Hors-Ligne & Vie Privée

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `STG-01` | Stockage privé applicatif sans permission externe | Demande abusive de `READ/WRITE_EXTERNAL_STORAGE` | Confirmer stockage exclusif dans `getApplicationSupportDirectory()/downloads` et absence totale de permissions stockage externe dans `AndroidManifest.xml`. | ⏳ À vérifier |
| `STG-02` | Anti-Path Traversal & Écriture atomique | `../` dans un `chapterId` malveillant ou images tronquées | Vérifier encodage `base64Url` + `p.basename`, écriture `.part` (`flush: true`) -> rename `.img`, et purge `.part` > 24 h au démarrage. | ⏳ À vérifier |
| `STG-03` | Immunité `isProtected` & non-lus sous quota | Perte silencieuse de chapitres favoris ou non lus | Vérifier par test unitaire que `StorageEvictionService` n'efface jamais un chapitre `isProtected == true` ni un chapitre non lu, et émet `ERR_STORAGE_QUOTA_EXCEEDED`. | ⏳ À vérifier |
| `STG-04` | Permission `POST_NOTIFICATIONS` opt-in | Demande intrusive au premier démarrage Android 13+ | Vérifier que la permission n'est demandée qu'à l'activation volontaire de la veille dans `ProfileScreen`. | ⏳ À vérifier |

---

## 4. Intégrations Externes, Rate Limits & Observabilité

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `EXT-01` | Conformité API MangaDex v5 | Blocage IP pour `User-Agent` absent/usurpé ou rafale > 5 req/s | Vérifier en-tête `User-Agent: Kumo/2.0 (Android; +https://github.com/Ismael-sang98/kumo-manga-app)`, limitation `<= 4 req/s`, filtrage `externalUrl == null`, refresh auto `At-Home` 15 min / 403 et respect `429 Retry-After`. | ⏳ À vérifier |
| `EXT-02` | Conformité API AniList GraphQL | Boucle infinie sur `429` ou régression de progression | Vérifier backoff exponentiel sur `429`, formule `max(local, remote)`, plafond `10` tentatives sur `pending_sync_mutations`. | ⏳ À vérifier |
| `EXT-03` | Politesse WorkManager | Vidage batterie ou ban IP sur veille en arrière-plan | Vérifier contraintes `requiresBatteryNotLow: true`, `networkType` conforme à `downloadWifiOnly`, délai `>= 2 s` entre mangas et timeout global `8 min`. | ⏳ À vérifier |
| `EXT-04` | Zéro stack trace brute dans l'UI | Affichage d'exceptions Dart/SQL/HTML à l'utilisateur | Vérifier que toutes les erreurs affichées passent par `ErrorHandler.handle()` et [ERROR_CATALOG.md](ERROR_CATALOG.md). | ⏳ À vérifier |

---

## 5. Performance 60 FPS, Branding & Durcissement Binaire Android

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `BIN-01` | Identité visuelle originale Kumo | Présence de l'ancienne image tierce Naruto (`asset/logo.png`) | Remplacer définitivement `asset/logo.png` par le logo original nuage Kumo, régénérer icônes adaptatives Android et splash natif `#051424`. | ⏳ À vérifier |
| `BIN-02` | Signature Release Android | APK signé avec debug key ou keystore commité | Configurer `signingConfigs.release` dans `build.gradle.kts` lisant `KEYSTORE_STORE_FILE`, `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_ALIAS`, `KEYSTORE_KEY_PASSWORD` depuis l'environnement / GitHub Secrets uniquement. | ⏳ À vérifier |
| `BIN-03` | Minification R8 & Shrinking | APK surdimensionné ou crash SQLite/WebView après R8 | Activer `isMinifyEnabled = true` et `isShrinkResources = true` avec règles `proguard-rules.pro` validées sur APK release installé sur émulateur/appareil réel. | ⏳ À vérifier |
| `BIN-04` | Optimisation 60 FPS & Mémoire | Lag lors du scroll Glassmorphism ou OOM sur couvertures | Vérifier `RepaintBoundary` sur `GlassSurface`, `memCacheWidth` (`<= 250 px`) sur toutes les cartes et `CachedNetworkImage` partout (zéro `NetworkImage` brut). | ⏳ À vérifier |

---

## 6. Déploiement GitHub Releases & Procédure de Rollback

| ID | Point de Contrôle | Risque Dev / Demo | Action Production Obligatoire | Statut |
| :--- | :--- | :--- | :--- | :---: |
| `REL-01` | Pipeline CI Complet Vert | Régression silencieuse mergée sur `main` | Exiger `./scripts/verify.sh` + `flutter build web` + `flutter build apk --debug` verts sur chaque PR. | ⏳ À vérifier |
| `REL-02` | Publication APK & Checksum | Binaire corrompu ou version désynchronisée | Aligner `version:` dans `pubspec.yaml` avec le tag Git `vX.Y.Z`, générer l'APK release signé + `SHA256SUMS.txt` dans GitHub Releases avec notes de version claires. | ⏳ À vérifier |
| `REL-03` | Procédure de Rollback & Migration DB | Crash critique post-release | Conserver l'APK signé `v(N-1)` publié sur GitHub Releases ; s'assurer que toute évolution de `schemaVersion` est non destructive et documentée dans un ADR si schéma modifié. | ⏳ À vérifier |

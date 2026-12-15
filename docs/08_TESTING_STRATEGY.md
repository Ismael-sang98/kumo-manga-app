# Kumo — Stratégie de Tests & Assurance Qualité (`TESTING_STRATEGY`)

**Niveau de Rigueur** : Strict Complet  
**Références** : [01_PRD.md](01_PRD.md) · [03_APPFLOW.md](03_APPFLOW.md) · [04_DATABASE_SCHEMA.md](04_DATABASE_SCHEMA.md) · [06_CODING_RULES.md](06_CODING_RULES.md)

---

## 1. Pyramide de Tests & Outillage Flutter / Dart

| Niveau | Framework / Outils | Périmètre & Rôle | Exécution |
| :--- | :--- | :--- | :--- |
| **Tests Unitaires (Base — ~65 %)** | `flutter_test` + `package:http/testing.dart` (`MockClient`) + `NativeDatabase.memory()` (Drift) + `MemoryTokenStorage` | 100 % des formules métier, normalisation/scoring matching, anti-SSRF, OAuth CSRF, tri naturel, file de téléchargement, éviction LRU, sync queue, migrations Drift et connecteurs HTTP mockés. | Rapide (`< 5 s`), exécutée dans `scripts/verify.sh` et CI. |
| **Tests d'Intégration Couches (~20 %)** | `flutter_test` + Drift `inMemory` + `Directory.systemTemp` (`DownloadStorage`) | Workflows complets multi-couches : migration ACID `SharedPreferences -> Drift`, lecture -> `markChapterRead` -> queue offline -> reconnexion drain, téléchargement atomique `.part -> .img` -> quota -> éviction disque + DB. | Exécutée dans `scripts/verify.sh` et CI. |
| **Tests Widgets (~15 %)** | `WidgetTester` (`pumpWidget`, `MultiProvider` injecté) | Comportement visuel et interactif des écrans critiques : Explorer (offline, chips, pagination), Bibliothèque (onglets, 8 tris, menu contextuel), Fiche Manga (bandeau ambigu + `SourceCandidatePickerSheet`, fallback offline), Téléchargements (quota, pause/reprise/Wi-Fi), Profil (thème déconnecté, multi-sources), Lecteur (reprise page, HUD). | Exécutée dans `scripts/verify.sh` et CI. |
| **Build & Smoke CI (Android + Web)** | GitHub Actions (`flutter build web`, `flutter build apk --debug`) | Vérifie l'absence de régression d'imports `_io.dart`/`_stub.dart`, de configuration Gradle Android et d'assets. | Exécutée sur chaque PR / push `main`. |

---

## 2. Zones à Couverture Obligatoire (100 % Exigé)

Les zones suivantes **DOIVENT** disposer de tests unitaires/intégration déterministes couvrant les cas nominaux, limites et négatifs :

1. **Formule 1 — `SmartSourceMatchingService`** :
   - Égalité exacte via synonyme AniList (`"L'Attaque des Titans (VF)"` -> `exact`, `1.0`).
   - Blocage des faux positifs (`"Solo Leveling"` vs `"Solo Bug Player"` avec $d = 1$ -> `none`, score `< 0.50`).
   - Garde mono-mot (`"Kingdom"` vs `"Kingdom of Ruin"` plafonné à `<= 0.79` -> jamais auto-sélectionné).
   - Zone ambiguë (`0.50 <= score < 0.80` et écart `< 0.08` entre top 2 -> `ambiguous`).
   - Bascule automatique `AnimeSamaConnector -> MangaDexConnector` si `none`, et rejet si `findChapters()` retourne 0 chapitre.
2. **Formule 2 & 3 — AniList Sync Anti-Régression & Priorisation** :
   - `12.5 -> 12`, `0 -> null`, `max(local, remote)` empêchant toute régression.
   - File hors-ligne `PendingAnilistSyncMutation` : coalescing `max(progress)`, backoff HTTP `429` (`Retry-After`), purge atomique sur HTTP `401`, isolation stricte entre deux `anilist_user_id`.
3. **Formule 4 — Tri Naturel (`ChapterSort`)** :
   - Décimaux (`1.2 < 1.12`), nombres multi-chiffres (`2 < 10`), suffixes (`Part 1`, `Part 2`), ordres `ascending` / `descending`.
4. **Formule 5 — Quota & Éviction LRU Protégée (`StorageEvictionService`)** :
   - Respect absolu de `isProtected == true` et des chapitres non lus.
   - Ordre LRU strict (`lastAccessedAt ASC`, puis `downloadedAt ASC`).
   - Blocage propre avec `ERR_STORAGE_QUOTA_EXCEEDED` lorsque aucun chapitre éligible ne suffit.
   - Nettoyage `afterRead`, `delayed` (`>= 24 h`) et conservation `keepLastChapters`.
5. **Formule 6 — Progression Lecteur & Cycle de Vie** :
   - Restauration page + `pageOffsetFraction`, debounce `500 ms`, sauvegarde forcée sur `paused`/`dispose`, auto-complétion dernière page et fin Webtoon (`maxScrollExtent - 150`).
6. **Sécurité & Frontières** :
   - `MangaSourceConfiguration.normalizeBaseUri` : HTTP rejeté, `localhost`, `.local`, `127.0.0.1`, `10.x`, `169.254.x`, `172.16-31.x`, `192.168.x`, `100.64.x`, `::1`, `fc00::`, `fe80::`, `userInfo`, `query`, `fragment`.
   - `parseAnilistCallback` : schéma invalide, CSRF `state` invalide, erreur OAuth, token absent, fragment + query valides.
   - `DownloadStorage` : protection path traversal (`../`, caractères spéciaux), écriture atomique `.part -> .img`, nettoyage `.part` orphelins `> 24 h`.
7. **Persistance Drift & Migration Legacy** :
   - Migration unique `SharedPreferences -> Drift` avec données valides + entrées JSON corrompues partielles + idempotence au second démarrage.
   - Vérification des **8 critères réels** de `LibrarySortBy`.
8. **Connecteur `MangaDexConnector`** :
   - En-tête `User-Agent` Kumo présent, filtrage `externalUrl != null` / `pages == 0`, résolution `GET /at-home/server/{id}`, validation anti-SSRF du `baseUrl`, rafraîchissement automatique sur expiration `15 min` / HTTP `403`, respect `429 Retry-After`.
9. **Veille Nouveaux Chapitres (`ChapterUpdateCheckerService`)** :
   - Détection fiable d'un nouveau chapitre supérieur, absence de fausse alerte si chapitres réordonnés, respect de `notificationsEnabled == false`.
10. **Formule 7 — Verrouillage `AppLock` (ADR-0003)** :
   - `AppLockPolicy.shouldLockOnResume` : désactivé, `pausedAt` absent, juste avant / exactement au délai, délai `Immédiat`, horloge reculée (verrouille).
   - `AppLockController` : verrouillé au lancement si activé ; `inactive` seul ne déclenche pas de reverrouillage ; cycle de vie ignoré pendant `authenticating` ; activation/désactivation refusées sans authentification réussie ; correspondance `AppLockAuthResult` → messages `ERR_LOCK_*`.
   - Widgets : aucun contenu applicatif visible tant que `locked`, déclenchement automatique du dialogue, feuille *Protéger Kumo* affichée une seule fois, carte *Sécurité* (interrupteur + délai).
11. **Lecture fluide & mouvement (ADR-0004)** :
   - `ZoomableReaderPage` : double-tap → zoom puis retour `×1` ; `onZoomChanged` verrouille le `PageView` ; animations réduites → zoom instantané.
   - `ReaderProgressIndicator` visible HUD masqué, caché HUD visible ; `ReaderChapterIntro` affiche `Chapitre N · Titre` puis disparaît.
   - `ChapterListTile` : titre propre sans répétition de « Chapitre N », état *Lu* / chapitre en cours (*Reprendre* + progression) ; `StaggeredReveal` sans mouvement si animations réduites.

---

## 3. Plan des Factories & Fixtures de Tests (`test/fixtures/`)

Créer et centraliser des builders réutilisables (zéro duplication de maps JSON brutes dans les tests) :

- `test/fixtures/test_factories.dart` :
  - `buildTestManga({int id, String titleRomaji, String? titleEnglish, List<String> synonyms, int? averageScore, ...})`
  - `buildTestChapter({String id, String title, int sourceIndex, int pageCount, String sourceId})`
  - `buildTestCandidate({String title, String sourceId, MangaLanguage language, Uri? readerUrl})`
  - `buildTestMediaListEntry({int mediaId, AnilistMediaListStatus status, int progress, int updatedAt})`
- `test/fixtures/test_database.dart` :
  - `createInMemoryDatabase()` retournant une `KumoDatabase(NativeDatabase.memory())` avec `addTearDown(db.close)`.
- `test/fixtures/fake_adapters.dart` :
  - `FakeConnectivityAdapter` (permettant de simuler `none -> wifi -> mobile` en test)
  - `FakeNotificationAdapter` (capture les notifications émises)
  - `FakeMangaSourceConnector` (retourne candidats/chapitres déterministes)
  - `TempDownloadStorage` (pointe vers `Directory.systemTemp.createTempSync()` nettoyé en `tearDown`)
- Conserver les fixtures HTML existantes dans `test/fixtures/` pour les tests de non-régression `AnimeSamaConnector`.

---

## 4. Commandes CLI Exactes

```bash
# 1. Porte qualité complète (identique à scripts/verify.sh)
dart format --output=none --set-exit-if-changed lib test \
  && flutter analyze --fatal-infos --fatal-warnings \
  && flutter test

# 2. Exécuter une suite ciblée
flutter test test/domain/smart_source_matching_service_test.dart

# 3. Collecter la couverture LCOV (objectif >= 80 % sur lib/domain/ et lib/data/)
flutter test --coverage

# 4. Vérifier la génération Drift après modification de schéma
dart run build_runner build --delete-conflicting-outputs

# 5. Vérifier les builds CI (Web + Android Debug)
flutter build web && flutter build apk --debug
```

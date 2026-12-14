# ADR-0001 : Stack Technique, Architecture en Couches, Persistance Drift et Multi-Sources

- **Statut** : Accepted
- **Date** : 2026-12-14
- **Décideurs** : Équipe Produit & Architecture Kumo
- **Documents liés** : [01_PRD.md](../01_PRD.md), [02_TRD_EXIGENCES_TECHNIQUES.md](../02_TRD_EXIGENCES_TECHNIQUES.md), [04_DATABASE_SCHEMA.md](../04_DATABASE_SCHEMA.md)

---

## 1. Contexte & Contraintes

Kumo est une application Flutter existante (`manga_app`, Dart `^3.12.2`, Flutter `3.44.2` en CI) ciblant prioritairement **Android** (distribution directe APK via GitHub Releases, budget serveur `0 €`, fonctionnement 100 % on-device) tout en conservant la compilation Web et les abstractions `_io.dart` / `_stub.dart`.

L'audit Retro-Spec de la base existante a mis en évidence 4 limites structurelles à résoudre sans casser les 19 suites de tests existantes :
1. **Couplage métier dans l'UI et les Providers** : `LibraryProvider` cumule favoris, historique, progression, associations manuelles et téléchargements via un mixin (`DownloadManagerMixin`), tandis que `MangaDetailsScreen` (~1 363 lignes) et `SearchScreen` (~1 029 lignes) portent de la logique de résolution de source et de tri.
2. **Persistance fragile sur `SharedPreferences`** : des tableaux JSON entiers (`favorites_v2`, `offline_download_manifest_v1`, `anilist_media_list_v1`) sont réécrits intégralement à chaque mutation, sans transactions ACID, sans indexation et sans file de téléchargement/synchronisation persistée.
3. **Mono-source & faux positifs de scraping** : `MangaSamaProvider` est couplé directement à `anime-sama.to` et `MangaDetailsScreen` sélectionne aveuglément `results.first` sans seuil de confiance ni synonymes AniList.
4. **Absence de veille en arrière-plan et de contraintes réseau Android** : les options `downloadWifiOnly`, `autoCleanupMode == delayed`, `keepLastChapters` et la détection de nouveaux chapitres ne sont pas encore câblées au niveau système.

---

## 2. Options Considérées & Compromis

### Décision A — Gestion d'État & Architecture Applicative
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option A1 (Retenue) : Conserver `provider` + Clean Architecture en couches (`UI -> Providers -> Domain Services -> Repositories`)** | Préserve 100 % des 19 suites de tests existantes ; migration incrémentale sans big-bang ; séparation stricte UI / Domaine / Données ; faible coût cognitif. | Nécessite une discipline stricte pour garder les `ChangeNotifier` minces (délégation systématique aux services domaine). |
| **Option A2 : Migration complète vers Riverpod (`AsyncNotifier`)** | Typage compile-time fort des dépendances, pas de dépendance `BuildContext`. | Réécriture massive des 4 providers, de tous les écrans et des 19 tests existants avant toute valeur utilisateur. |

### Décision B — Persistance Locale Structurée
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option B1 (Retenue) : `drift` (SQLite typé) + `sqlite3_flutter_libs` (IO) / `drift/wasm` ou stub Web** | Requêtes SQL typées et vérifiées à la compilation, transactions ACID (`database.transaction`), index SQL pour les 8 tris de bibliothèque, migrations versionnées, aligné avec le README existant. | Nécessite `build_runner` (`drift_dev`) lors des modifications de schéma et une migration unique `SharedPreferences -> Drift`. |
| **Option B2 : Conserver `SharedPreferences` + fichiers JSON** | Zéro dépendance supplémentaire. | Risque de corruption partielle, latence linéaire à la sérialisation, aucune intégrité référentielle ni transaction ACID. |
| **Option B3 : Hive / Isar** | Rapide sur mobile. | Maintenance communautaire fragmentée (Isar v4 instable), pas d'ACID relationnel standard SQLite. |

### Décision C — Stratégie Multi-Sources & Correspondance
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option C1 (Retenue) : Interface abstraite `MangaSourceConnector` + `AnimeSamaConnector` (HTTPS configurable) + `MangaDexConnector` (API JSON officielle FR/EN) + `SmartSourceMatchingService`** | Valide le polymorphisme multi-sources dès la v2 ; offre un fallback officiel sans scraping HTML fragile ; résout les faux positifs via scoring multi-variantes + seuils 3 niveaux + sélecteur de candidats. | Nécessite la résolution paresseuse (lazy) des pages (`fetchChapterPages`) pour le TTL 15 min de MangaDex@Home. |
| **Option C2 : `AnimeSamaConnector` seul** | Surface réseau réduite. | Point de défaillance unique si le domaine change de structure HTML ou active un challenge Cloudflare. |

### Décision D — Arrière-plan & Connectivité Android
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option D1 (Retenue) : `workmanager` + `flutter_local_notifications` + `connectivity_plus`** | Natif Android (JobScheduler/WorkManager), respecte Doze/batterie/Wi-Fi, fonctionne application fermée à coût `0 €`. | Contraintes OEM Android (intervalle minimum 15 min, permission `POST_NOTIFICATIONS` Android 13+). |
| **Option D2 : Vérification uniquement à l'ouverture de l'app** | Zéro configuration native. | Ne répond pas au besoin d'alerte proactive de nouveaux chapitres. |

---

## 3. Décision Finale

Kumo adopte la combinaison **A1 + B1 + C1 + D1** :
1. **Architecture en 4 couches strictes** :
   - `presentation/` (`screens/`, `widgets/`, `theme/`) — UI pure, widgets `<= 200` lignes.
   - `providers/` — Adaptateurs d'état `ChangeNotifier` minces exposant l'état réactif à l'UI.
   - `domain/` (`models/`, `services/`) — Logique métier pure testable sans Flutter (`SmartSourceMatchingService`, `DownloadOrchestratorService`, `AnilistSyncQueueService`, `StorageEvictionService`, `ChapterUpdateCheckerService`, `ChapterSort`).
   - `data/` (`database/` Drift SQLite, `repositories/`, `sources/` connecteurs `AnimeSamaConnector` & `MangaDexConnector`, `storage/` `DownloadStorage` & `TokenStorage`).
2. **Base locale SQLite via `drift`** (mode WAL, clés étrangères activées, migration idempotente unique depuis `SharedPreferences`).
3. **Sécurité conservée et renforcée** : `flutter_secure_storage` exclusif pour le token OAuth AniList, callback immuable `mangaapp://callback`, validation anti-SSRF sur toutes les URLs de sources et de pages CDN.
4. **Arrière-plan Android** : `workmanager` + `flutter_local_notifications` + `connectivity_plus`, isolés derrière des abstractions testables avec implémentations `_stub.dart` sur les plateformes non supportées.

---

## 4. Conséquences & Invariants Imposés

### Conséquences Positives
- Transactions ACID garantissant la cohérence entre historique de lecture, progression, file de sync AniList et nettoyage hors-ligne.
- Zéro faux positif silencieux lors du scraping grâce au moteur de scoring et au sélecteur de candidats.
- Redondance réelle grâce à la bascule `Anime-Sama <-> MangaDex`.
- Compatibilité ascendante préservée pour les utilisateurs existants (migration automatique des favoris, historique, progression, liens manuels et manifestes offline).

### Contraintes & Garde-fous Imposés
- Toute modification de schéma Drift incrémente `schemaVersion` et ajoute une migration explicite testée en test unitaire (`inMemory` SQLite).
- Aucun secret, token ou mot de passe n'est stocké dans SQLite/Drift ni dans `SharedPreferences`.
- Aucun appel HTTP direct depuis `screens/` ou `widgets/` ; tout passe par `domain/services/` et `data/repositories/`.
- Respect obligatoire du `User-Agent` officiel Kumo et des rate limits (`<= 5 req/s` MangaDex, gestion HTTP `429` + `Retry-After` AniList et MangaDex).

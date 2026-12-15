# Kumo — Schéma de Base de Données & Persistance Locale (SQLite / Drift)

**Version du Schéma** : `schemaVersion = 1`  
**Moteur** : SQLite via `drift` (mode `WAL`, `PRAGMA foreign_keys = ON`)  
**Politique Horodatage** : Tous les champs `*_at` sont des entiers **UTC epoch millisecondes** (`INTEGER`).  
**Politique Tailles** : Toutes les tailles fichiers sont des entiers **octets** (`INTEGER >= 0`).  
**Exclusion Sécurité** : Le `AnilistAccessToken` n'est **JAMAIS** stocké dans cette base (exclusivement dans `flutter_secure_storage`).

---

## 1. Diagramme Entité-Relation (Mermaid ERD)

```mermaid
erDiagram
    MANGAS ||--o| FAVORITES : "peut être favori"
    MANGAS ||--o| RECENTLY_READ : "peut être récent"
    MANGAS ||--o| READING_PROGRESS : "possède reprise"
    MANGAS ||--o{ READ_CHAPTERS : "possède chapitres lus"
    MANGAS ||--o{ SOURCE_ASSOCIATIONS : "lié à sources"
    MANGAS ||--o{ DOWNLOAD_TASKS : "file téléchargement"
    MANGAS ||--o{ DOWNLOADED_CHAPTERS : "stocké hors-ligne"
    MANGAS ||--o| ANILIST_MEDIA_LIST_CACHE : "suivi AniList"
    MANGAS ||--o{ PENDING_SYNC_MUTATIONS : "mutations différées"
    MANGAS ||--o| CHAPTER_UPDATE_STATE : "veille nouveautés"
    SOURCE_CONFIGURATIONS ||--o{ SOURCE_ASSOCIATIONS : "fournit"
    SOURCE_CONFIGURATIONS ||--o{ DOWNLOAD_TASKS : "source de"
    SOURCE_CONFIGURATIONS ||--o{ DOWNLOADED_CHAPTERS : "provenance"

    MANGAS {
        INTEGER anilist_manga_id PK
        TEXT title_romaji
        TEXT title_english
        TEXT title_native
        TEXT synonyms_json
        TEXT cover_url
        TEXT banner_url
        TEXT description
        TEXT genres_json
        INTEGER average_score
        TEXT status
        INTEGER chapters_count
        INTEGER start_year
        TEXT format
        TEXT country_of_origin
        INTEGER updated_at
    }

    FAVORITES {
        INTEGER anilist_manga_id PK,FK
        INTEGER added_at
        INTEGER notifications_enabled
    }

    RECENTLY_READ {
        INTEGER anilist_manga_id PK,FK
        INTEGER last_opened_at
    }

    READING_PROGRESS {
        INTEGER anilist_manga_id PK,FK
        TEXT chapter_id
        INTEGER page_index
        REAL page_offset_fraction
        REAL chapter_progress
        INTEGER completed
        INTEGER updated_at
    }

    READ_CHAPTERS {
        INTEGER anilist_manga_id PK,FK
        TEXT chapter_id PK
        INTEGER legacy_source_index
        INTEGER read_at
    }

    SOURCE_CONFIGURATIONS {
        TEXT source_id PK
        TEXT base_url
        TEXT preferred_language
        INTEGER is_enabled
        INTEGER priority_order
        INTEGER updated_at
    }

    SOURCE_ASSOCIATIONS {
        INTEGER anilist_manga_id PK,FK
        TEXT source_id PK,FK
        TEXT source_title
        TEXT catalogue_path
        TEXT reader_path
        TEXT language
        INTEGER is_user_confirmed
        REAL match_score
        INTEGER updated_at
    }

    DOWNLOAD_TASKS {
        TEXT task_id PK
        INTEGER anilist_manga_id FK
        TEXT source_id FK
        TEXT chapter_id
        TEXT chapter_title
        INTEGER source_index
        TEXT chapter_payload_json
        TEXT status
        REAL progress
        INTEGER downloaded_pages
        INTEGER total_pages
        TEXT error_code
        TEXT error_message
        INTEGER is_protected
        INTEGER queued_at
        INTEGER updated_at
    }

    DOWNLOADED_CHAPTERS {
        INTEGER anilist_manga_id PK,FK
        TEXT chapter_id PK
        TEXT source_id FK
        TEXT chapter_title
        INTEGER source_index
        TEXT page_urls_json
        TEXT headers_json
        INTEGER expected_pages
        INTEGER present_pages
        INTEGER total_size_bytes
        TEXT manifest_status
        INTEGER is_protected
        INTEGER downloaded_at
        INTEGER last_accessed_at
        INTEGER schema_version
    }

    ANILIST_MEDIA_LIST_CACHE {
        INTEGER anilist_manga_id PK,FK
        INTEGER anilist_user_id
        INTEGER entry_id
        TEXT status
        INTEGER progress
        INTEGER repeat_count
        INTEGER remote_updated_at
        INTEGER synced_at
    }

    PENDING_SYNC_MUTATIONS {
        INTEGER anilist_manga_id PK,FK
        TEXT mutation_type PK
        TEXT payload_json
        TEXT queue_status
        INTEGER retry_count
        INTEGER next_retry_at
        TEXT last_error
        INTEGER created_at
        INTEGER updated_at
    }

    CHAPTER_UPDATE_STATE {
        INTEGER anilist_manga_id PK,FK
        TEXT source_id
        TEXT last_known_chapter_id
        REAL last_known_numeric_number
        TEXT known_chapter_ids_json
        INTEGER last_checked_at
        INTEGER last_notified_at
    }

    APP_SETTINGS {
        TEXT setting_key PK
        TEXT setting_value
        INTEGER updated_at
    }
```

---

## 2. Définition Formelle du Schéma (DDL SQLite / Drift)

```sql
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

CREATE TABLE mangas (
  anilist_manga_id   INTEGER PRIMARY KEY CHECK (anilist_manga_id > 0),
  title_romaji       TEXT    NOT NULL,
  title_english      TEXT,
  title_native       TEXT,
  synonyms_json      TEXT    NOT NULL DEFAULT '[]',
  cover_url          TEXT    NOT NULL DEFAULT '',
  banner_url         TEXT    NOT NULL DEFAULT '',
  description        TEXT    NOT NULL DEFAULT '',
  genres_json        TEXT    NOT NULL DEFAULT '[]',
  average_score      INTEGER CHECK (average_score IS NULL OR (average_score >= 0 AND average_score <= 100)),
  status             TEXT,
  chapters_count     INTEGER CHECK (chapters_count IS NULL OR chapters_count >= 0),
  start_year         INTEGER,
  format             TEXT,
  country_of_origin  TEXT,
  updated_at         INTEGER NOT NULL
);

CREATE TABLE favorites (
  anilist_manga_id      INTEGER PRIMARY KEY REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  added_at              INTEGER NOT NULL,
  notifications_enabled INTEGER NOT NULL DEFAULT 1 CHECK (notifications_enabled IN (0, 1))
);

CREATE TABLE recently_read (
  anilist_manga_id INTEGER PRIMARY KEY REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  last_opened_at   INTEGER NOT NULL
);

CREATE TABLE reading_progress (
  anilist_manga_id     INTEGER PRIMARY KEY REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  chapter_id           TEXT    NOT NULL,
  page_index           INTEGER NOT NULL DEFAULT 1 CHECK (page_index >= 1),
  page_offset_fraction REAL    NOT NULL DEFAULT 0.0 CHECK (page_offset_fraction >= 0.0 AND page_offset_fraction <= 1.0),
  chapter_progress     REAL    NOT NULL DEFAULT 0.0 CHECK (chapter_progress >= 0.0 AND chapter_progress <= 1.0),
  completed            INTEGER NOT NULL DEFAULT 0 CHECK (completed IN (0, 1)),
  updated_at           INTEGER NOT NULL
);

CREATE TABLE read_chapters (
  anilist_manga_id    INTEGER NOT NULL REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  chapter_id          TEXT    NOT NULL,
  legacy_source_index INTEGER,
  read_at             INTEGER NOT NULL,
  PRIMARY KEY (anilist_manga_id, chapter_id)
);

CREATE TABLE source_configurations (
  source_id          TEXT    PRIMARY KEY,
  base_url           TEXT    NOT NULL,
  preferred_language TEXT    NOT NULL DEFAULT 'vf' CHECK (preferred_language IN ('vf', 'va')),
  is_enabled         INTEGER NOT NULL DEFAULT 1 CHECK (is_enabled IN (0, 1)),
  priority_order     INTEGER NOT NULL DEFAULT 0,
  updated_at         INTEGER NOT NULL
);

CREATE TABLE source_associations (
  anilist_manga_id  INTEGER NOT NULL REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  source_id         TEXT    NOT NULL REFERENCES source_configurations(source_id) ON DELETE CASCADE,
  source_title      TEXT    NOT NULL,
  catalogue_path    TEXT,
  reader_path       TEXT,
  language          TEXT    NOT NULL DEFAULT 'vf' CHECK (language IN ('vf', 'va')),
  is_user_confirmed INTEGER NOT NULL DEFAULT 0 CHECK (is_user_confirmed IN (0, 1)),
  match_score       REAL    NOT NULL DEFAULT 1.0 CHECK (match_score >= 0.0 AND match_score <= 1.0),
  updated_at        INTEGER NOT NULL,
  PRIMARY KEY (anilist_manga_id, source_id)
);

CREATE TABLE download_tasks (
  task_id              TEXT    PRIMARY KEY,
  anilist_manga_id     INTEGER NOT NULL REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  source_id            TEXT    NOT NULL REFERENCES source_configurations(source_id) ON DELETE RESTRICT,
  chapter_id           TEXT    NOT NULL,
  chapter_title        TEXT    NOT NULL,
  source_index         INTEGER NOT NULL DEFAULT 0,
  chapter_payload_json TEXT    NOT NULL,
  status               TEXT    NOT NULL CHECK (status IN ('pending','preparing','downloading','paused','completed','incomplete','failed','canceled')),
  progress             REAL    NOT NULL DEFAULT 0.0 CHECK (progress >= 0.0 AND progress <= 1.0),
  downloaded_pages     INTEGER NOT NULL DEFAULT 0 CHECK (downloaded_pages >= 0),
  total_pages          INTEGER NOT NULL DEFAULT 0 CHECK (total_pages >= 0),
  error_code           TEXT,
  error_message        TEXT,
  is_protected         INTEGER NOT NULL DEFAULT 0 CHECK (is_protected IN (0, 1)),
  queued_at            INTEGER NOT NULL,
  updated_at           INTEGER NOT NULL,
  UNIQUE (anilist_manga_id, chapter_id)
);

CREATE TABLE downloaded_chapters (
  anilist_manga_id INTEGER NOT NULL REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  chapter_id       TEXT    NOT NULL,
  source_id        TEXT    NOT NULL REFERENCES source_configurations(source_id) ON DELETE RESTRICT,
  chapter_title    TEXT    NOT NULL,
  source_index     INTEGER NOT NULL DEFAULT 0,
  page_urls_json   TEXT    NOT NULL,
  headers_json     TEXT    NOT NULL DEFAULT '{}',
  expected_pages   INTEGER NOT NULL CHECK (expected_pages > 0),
  present_pages    INTEGER NOT NULL CHECK (present_pages >= 0),
  total_size_bytes INTEGER NOT NULL DEFAULT 0 CHECK (total_size_bytes >= 0),
  manifest_status  TEXT    NOT NULL CHECK (manifest_status IN ('completed','incomplete','failed')),
  is_protected     INTEGER NOT NULL DEFAULT 0 CHECK (is_protected IN (0, 1)),
  downloaded_at    INTEGER NOT NULL,
  last_accessed_at INTEGER NOT NULL,
  schema_version   INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (anilist_manga_id, chapter_id)
);

CREATE TABLE anilist_media_list_cache (
  anilist_manga_id  INTEGER PRIMARY KEY REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  anilist_user_id   INTEGER NOT NULL CHECK (anilist_user_id > 0),
  entry_id          INTEGER NOT NULL CHECK (entry_id > 0),
  status            TEXT    NOT NULL CHECK (status IN ('CURRENT','REPEATING','PLANNING','PAUSED','COMPLETED','DROPPED')),
  progress          INTEGER NOT NULL DEFAULT 0 CHECK (progress >= 0),
  repeat_count      INTEGER NOT NULL DEFAULT 0 CHECK (repeat_count >= 0),
  remote_updated_at INTEGER NOT NULL DEFAULT 0,
  synced_at         INTEGER NOT NULL
);

CREATE TABLE pending_sync_mutations (
  anilist_manga_id INTEGER NOT NULL REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  mutation_type    TEXT    NOT NULL CHECK (mutation_type IN ('updateProgress','setStatus','unfollow')),
  payload_json     TEXT    NOT NULL,
  queue_status     TEXT    NOT NULL DEFAULT 'pending' CHECK (queue_status IN ('pending','inFlight','failedPermanent')),
  retry_count      INTEGER NOT NULL DEFAULT 0 CHECK (retry_count >= 0),
  next_retry_at    INTEGER NOT NULL DEFAULT 0,
  last_error       TEXT,
  created_at       INTEGER NOT NULL,
  updated_at       INTEGER NOT NULL,
  PRIMARY KEY (anilist_manga_id, mutation_type)
);

CREATE TABLE chapter_update_state (
  anilist_manga_id          INTEGER PRIMARY KEY REFERENCES mangas(anilist_manga_id) ON DELETE CASCADE,
  source_id                 TEXT    NOT NULL,
  last_known_chapter_id     TEXT    NOT NULL,
  last_known_numeric_number REAL,
  known_chapter_ids_json    TEXT    NOT NULL DEFAULT '[]',
  last_checked_at           INTEGER NOT NULL,
  last_notified_at          INTEGER
);

CREATE TABLE app_settings (
  setting_key   TEXT    PRIMARY KEY,
  setting_value TEXT    NOT NULL,
  updated_at    INTEGER NOT NULL
);
```

---

## 3. Dictionnaire de Données Table par Table

### 3.1 `mangas` (Référentiel local des métadonnées AniList)
| Colonne | Type SQL | Null | Défaut | Contrainte / Rôle |
| :--- | :--- | :---: | :---: | :--- |
| `anilist_manga_id` | `INTEGER` | Non | — | `PK`, `> 0`. Clé canonique unique du manga dans toute l'application. |
| `title_romaji` | `TEXT` | Non | — | Titre principal romaji AniList. |
| `title_english` | `TEXT` | Oui | `NULL` | Titre anglais AniList (prioritaire dans `bestTitle`). |
| `title_native` | `TEXT` | Oui | `NULL` | Titre natif (japonais/coréen/chinois). |
| `synonyms_json` | `TEXT` | Non | `'[]'` | Liste JSON des synonymes AniList utilisée par `SmartSourceMatchingService`. |
| `cover_url` / `banner_url` | `TEXT` | Non | `''` | URLs HTTPS couverture et bannière. |
| `description` | `TEXT` | Non | `''` | Synopsis nettoyé de tout HTML. |
| `genres_json` | `TEXT` | Non | `'[]'` | Liste JSON des genres. |
| `average_score` | `INTEGER` | Oui | `NULL` | Score moyen AniList (`0..100`). |
| `status` / `format` / `country_of_origin` | `TEXT` | Oui | `NULL` | Métadonnées enrichies (`RELEASING`, `MANHWA`, `JP`/`KR`). |
| `chapters_count` / `start_year` | `INTEGER` | Oui | `NULL` | Nombre total de chapitres connu et année de début. |
| `updated_at` | `INTEGER` | Non | — | Epoch ms UTC de dernière mise à jour des métadonnées. |

### 3.2 `favorites` & `recently_read`
- `favorites` : `anilist_manga_id` (`PK, FK -> mangas ON DELETE CASCADE`), `added_at` (utilisé par `LibrarySortBy.dateAdded`), `notifications_enabled` (`0|1`, active/désactive la veille nouveaux chapitres pour ce favori).
- `recently_read` : `anilist_manga_id` (`PK, FK -> mangas ON DELETE CASCADE`), `last_opened_at` (plafonné à 10 lignes les plus récentes à chaque insertion).

### 3.3 `reading_progress` & `read_chapters`
- `reading_progress` : une ligne par `anilist_manga_id` contenant `chapter_id`, `page_index (>= 1)`, `page_offset_fraction (0..1)`, `chapter_progress (0..1)`, `completed (0|1)`, `updated_at` (utilisé par `LibrarySortBy.lastRead`).
- `read_chapters` : clé composite `(anilist_manga_id, chapter_id)`, `legacy_source_index` (nullable, support des anciens téléchargements v1), `read_at` (utilisé par le nettoyage différé 24 h `autoCleanupMode == delayed`).

### 3.4 `source_configurations` & `source_associations`
- `source_configurations` : enregistre chaque `MangaSourceConnector` (`anime_sama`, `mangadex`), son `base_url` validé HTTPS, `preferred_language` (`vf`/`va`), `is_enabled` et `priority_order`.
- `source_associations` : clé composite `(anilist_manga_id, source_id)` ; stocke `source_title`, `catalogue_path`, `reader_path`, `language`, `is_user_confirmed` (`1` = association manuelle/confirmée prioritaire, `0` = cache auto-match), `match_score`.

### 3.5 `download_tasks` & `downloaded_chapters`
- `download_tasks` : file persistée avec `UNIQUE(anilist_manga_id, chapter_id)`, `source_id` (`ON DELETE RESTRICT` pour empêcher la suppression d'une source référencée), `chapter_payload_json` (permet de reprendre un téléchargement après redémarrage sans réinterroger la source), `status`, `progress`, `downloaded_pages`, `total_pages`, `error_code`, `error_message`, `is_protected`, `queued_at`.
- `downloaded_chapters` : clé composite `(anilist_manga_id, chapter_id)`, stocke `total_size_bytes` (pour `LibrarySortBy.downloadSize` et quota Go), `expected_pages`, `present_pages`, `manifest_status`, `is_protected`, `downloaded_at`, `last_accessed_at` (mis à jour à chaque ouverture dans `ReaderScreen` pour l'éviction LRU).

### 3.6 `anilist_media_list_cache`, `pending_sync_mutations`, `chapter_update_state`, `app_settings`
- `anilist_media_list_cache` : cache local de la liste AniList portant explicitement `anilist_user_id` afin de garantir l'isolation stricte entre comptes.
- `pending_sync_mutations` : file d'attente idempotente par `(anilist_manga_id, mutation_type)` avec backoff (`retry_count`, `next_retry_at`).
- `chapter_update_state` : snapshot du dernier chapitre connu (`last_known_chapter_id`, `last_known_numeric_number`, `known_chapter_ids_json`) pour la veille WorkManager.
- `app_settings` : table clé-valeur typée pour les préférences globales (`theme_mode`, `reading_direction`, `image_fit`, `webtoon_spacing`, `immersive_mode`, `auto_cleanup_mode`, `keep_last_chapters`, `download_wifi_only`, `max_storage_limit_gb`, `chapter_sort_order`, `update_check_interval_hours`, `preferred_global_language`, `anilist_user_profile_json`, `legacy_migration_v1_done`, `app_lock_enabled`, `app_lock_relock_delay_seconds`, `app_lock_prompt_shown`) ainsi que les surcharges de sens de lecture par œuvre (`reader_direction_manga_<anilistMangaId>` ∈ `{'rtl','ltr','webtoon'}`).

---

## 4. Index & Optimisation des Requêtes Critiques

```sql
CREATE INDEX idx_favorites_added_at ON favorites(added_at DESC);
CREATE INDEX idx_recently_read_opened_at ON recently_read(last_opened_at DESC);
CREATE INDEX idx_reading_progress_updated_at ON reading_progress(updated_at DESC);
CREATE INDEX idx_read_chapters_read_at ON read_chapters(read_at ASC);
CREATE INDEX idx_download_tasks_status_queued ON download_tasks(status, queued_at ASC);
CREATE INDEX idx_downloaded_chapters_eviction ON downloaded_chapters(manifest_status, is_protected, last_accessed_at ASC, downloaded_at ASC);
CREATE INDEX idx_downloaded_chapters_manga_size ON downloaded_chapters(anilist_manga_id, total_size_bytes);
CREATE INDEX idx_anilist_cache_user_status ON anilist_media_list_cache(anilist_user_id, status, remote_updated_at DESC);
CREATE INDEX idx_pending_sync_ready ON pending_sync_mutations(queue_status, next_retry_at ASC);
```

- **Chemins chauds couverts** :
  - Construction de `LibraryScreen` et ses 8 tris (`idx_favorites_added_at`, `idx_reading_progress_updated_at`, `idx_downloaded_chapters_manga_size`, `idx_anilist_cache_user_status`).
  - Éviction LRU sous quota en $O(k \log k)$ sans scan complet (`idx_downloaded_chapters_eviction`).
  - Drain de la file de téléchargement et de synchronisation (`idx_download_tasks_status_queued`, `idx_pending_sync_ready`).

---

## 5. Données de Référence (Seed) & Migration Ascendante

### 5.1 Bootstrap Idempotent (`onCreate`)
Insère uniquement via `INSERT OR IGNORE` les 2 connecteurs par défaut dans `source_configurations` :
1. `('anime_sama', 'https://anime-sama.to/', 'vf', 1, 0, <nowUtc>)`
2. `('mangadex', 'https://api.mangadex.org/', 'vf', 1, 1, <nowUtc>)`

Et initialise les clés `app_settings` par défaut si absentes (`theme_mode = 'dark'`, `reading_direction = 'rtl'`, `image_fit = 'contain'`, `immersive_mode = 'true'`, `auto_cleanup_mode = '0'`, `keep_last_chapters = '0'`, `download_wifi_only = 'false'`, `max_storage_limit_gb = '0'`, `chapter_sort_order = 'descending'`, `update_check_interval_hours = '12'`, `app_lock_enabled = 'false'`, `app_lock_relock_delay_seconds = '60'`, `app_lock_prompt_shown = 'false'`).

### 5.2 Garde Anti-Destruction en Production
- Aucun script de seed destructif (`DELETE FROM ...` / `DROP TABLE`) n'est autorisé dans le code applicatif en `APP_ENV=production`.
- La migration unique `SharedPreferences -> Drift` est strictement **additive et idempotente** (`INSERT OR REPLACE` contrôlé par le drapeau transactionnel `legacy_migration_v1_done`).
- Pour les tests automatisés, une base isolée en mémoire (`NativeDatabase.memory()`) est créée et détruite par test.

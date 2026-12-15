<div align="center">
  <img src="asset/logo.png" width="150" alt="Kumo Logo">
  <h1>Kumo</h1>
</div>

**Kumo** est une application moderne et offline-first de lecture de mangas développée en Flutter pour Android. Elle combine une interface soignée (*Midnight Navy & Lavender* + mode clair, Glassmorphism 60 FPS), un moteur multi-sources anti-faux positifs (**Anime-Sama** + **MangaDex**), une synchronisation **AniList** résiliente hors-ligne et une base locale **SQLite / Drift (WAL)**.

<div align="center">
  <img src="asset/screen.jpg" width="300" alt="Kumo Screenshot">
</div>

## Fonctionnalités Principales

- **Lecteur Immersif :** Lecture paginée (`RTL` / `LTR`) et Webtoon continu, HUD auto-masqué, reprise exacte à la page/fraction de scroll, chargement paresseux & rafraîchissement transparent des nœuds `MangaDex@Home`.
- **Multi-Sources & Smart Matching (Anti-Faux Positifs) :** Connecteurs `Anime-Sama` (URL configurable) et `MangaDex` (API v5 officielle), scoring exact multi-variantes (`titleRomaji`, `titleEnglish`, `synonyms`), vérification post-match `#titreOeuvre`, sélecteur de candidats ambiguë et bascule `VF / VA`.
- **Synchronisation AniList Hors-Ligne :** File de mutations ACID persistée (`pending_sync_mutations`), coalescing `max(local, remote)`, drain automatique au retour réseau, backoff exponentiel et isolation stricte par compte (`anilist_user_id`).
- **Téléchargements Persistés & Éviction LRU Protégée :** Reprise incrémentale page-par-page, garde **Wi-Fi uniquement**, nettoyage automatique (`Après lecture` / `Différé 24h`), protection individuelle `isProtected` (bouclier) et gestion de quota (`Illimité / 1 / 2 / 5 / 10 Go`).
- **Veille Nouveaux Chapitres :** Vérification périodique en arrière-plan Android (`WorkManager`) avec notifications locales opt-in (`POST_NOTIFICATIONS`) et exclusion par manga.
- **Bibliothèque Unifiée (8 Tris Réels) :** Onglets *AniList*, *Favoris locaux* et *Téléchargés* alimentés par Drift (`Dernière lecture`, `Dernière mise à jour`, `Titre A-Z / Z-A`, `Progression`, `Score`, `Date d'ajout`, `Taille téléchargée`).

<br>
<div align="center">
  <a href="https://github.com/Ismael-sang98/kumo-manga-app/releases/latest">
    <img src="https://img.shields.io/badge/Télécharger_l'APK-Dernière_Version-6750A4?style=for-the-badge&logo=android&logoColor=white" alt="Télécharger l'APK">
  </a>
</div>
<br>

## Stack Technique

- **Framework :** [Flutter](https://flutter.dev/) / Dart (analyse stricte `strict-casts`, `strict-inference`, `strict-raw-types`)
- **Persistance Locale :** SQLite via `drift` (13 tables, mode WAL, clés étrangères actives) + `flutter_secure_storage` (OAuth token exclusif)
- **Réseau & Connectivité :** `http`, `html`, `connectivity_plus`, garde HTTPS / anti-SSRF (`SourceUrlGuard`)
- **Arrière-Plan & Notifications :** `workmanager`, `flutter_local_notifications`
- **UI/UX :** Material 3, `google_fonts` (`Inter`), `cached_network_image`, `RepaintBoundary` Glassmorphism, animations accessibles (`MediaQuery.disableAnimationsOf`)

## Installation, Vérification & Build

```bash
flutter pub get
./scripts/verify.sh
flutter run
```

### Générer l'APK Release Android (R8 + Signature via variables d'environnement)

```bash
flutter build apk --release --dart-define=ANILIST_CLIENT_ID=47683
```

Pour signer en production, définissez `KEYSTORE_STORE_FILE`, `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_ALIAS` et `KEYSTORE_KEY_PASSWORD` (ou publiez un tag `v*.*.*` via `.github/workflows/release.yml`).

---
*Kumo (nuage en japonais) — lecture de mangas légère, rapide et fiable, en ligne comme hors ligne.*

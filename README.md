<div align="center">
  <img src="asset/logo.png" width="140" alt="Logo Kumo">
  <h1>Kumo</h1>
  <p><strong>Lecteur de mangas, manhwas et webtoons pour Android — en ligne comme hors ligne.</strong></p>

  <a href="https://github.com/Ismael-sang98/kumo-manga-app/releases/latest">
    <img src="https://img.shields.io/github/v/release/Ismael-sang98/kumo-manga-app?label=Derni%C3%A8re%20version&color=6750A4&style=for-the-badge&logo=android&logoColor=white" alt="Dernière version">
  </a>
  <img src="https://img.shields.io/badge/Android-7.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android 7.0+">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.50">
</div>

<br>

<div align="center">
  <img src="asset/screen.jpg" width="300" alt="Capture d'écran de Kumo">
</div>

**Kumo** (« nuage » en japonais) rassemble vos lectures en un seul endroit : il trouve les scans en **VF** (ou en VA si la VF n'existe pas), suit votre progression sur **AniList**, télécharge les chapitres pour lire sans réseau et vous prévient quand un nouveau chapitre sort.

## 📥 Installation

1. Ouvrez la [dernière version](https://github.com/Ismael-sang98/kumo-manga-app/releases/latest) depuis votre téléphone.
2. Téléchargez le fichier adapté :
   - **`kumo-vX.Y.Z-arm64-v8a.apk`** — recommandé, pour presque tous les téléphones récents (64 bits).
   - **`kumo-vX.Y.Z-armeabi-v7a.apk`** — pour les téléphones anciens ou d'entrée de gamme (32 bits), si le premier refuse de s'installer.
3. Autorisez l'installation depuis votre navigateur ou gestionnaire de fichiers si Android le demande.

Une nouvelle version s'installe **par-dessus** la précédente : bibliothèque, progression et téléchargements sont conservés. Le fichier `SHA256SUMS.txt` permet de vérifier l'intégrité des APK.

## ✨ Fonctionnalités

### Découvrir
- **Accueil** : grandes bannières à la une, *Top 10 du moment*, reprise de lecture en un geste, recommandations *Pour toi* et *Parce que tu lis…*.
- **Catalogue** : recherche, filtres (genres en français, statut, format, origine, score, année), aperçu rapide au maintien et bouton **Surprends-moi**.

### Lire
- **Lecteur** paginé (droite → gauche ou gauche → droite) et **Webtoon** en défilement continu, choisi automatiquement selon l'origine de l'œuvre (modifiable par série).
- **Zoom fluide** au double-tap et au pincement, pages préparées à l'avance, commandes qui s'effacent et repère discret de progression.
- **Reprise exacte** à la page (ou à la position dans le webtoon) où vous vous êtes arrêté.
- **Fin de chapitre** : passage au suivant, ou alerte « Me prévenir du prochain chapitre » et suggestions similaires quand vous êtes à jour.

### Organiser
- **Bibliothèque** : onglets *AniList*, *Favoris* et *Téléchargés*, 8 tris, filtres et vue grille ou liste.
- **Liste des chapitres** compacte : chapitre en cours mis en avant, saut direct à un numéro, filtres *Non lus / Téléchargés*, téléchargement par lot (*5 / 10 prochains non lus*…).
- **Synchronisation AniList** : progression envoyée automatiquement, même hors ligne (rejouée au retour du réseau, sans jamais faire reculer votre progression).

### Hors ligne
- **Téléchargements** reprenables page par page, option *Wi-Fi uniquement*, quota de stockage et nettoyage automatique.
- **Bouclier** par chapitre pour le protéger du nettoyage automatique.
- **Notifications** de nouveaux chapitres (vérification en arrière-plan, activable et réglable).

### Confidentialité
- **Verrouillage par empreinte digitale** (ou code du téléphone), à l'ouverture et au retour après un délai réglable.
- Aperçu masqué dans les applications récentes (Android 13+).
- Aucun compte Kumo, aucun serveur : vos données restent sur le téléphone. Le jeton AniList est stocké dans le stockage chiffré d'Android.

### Sources
- **Anime-Sama** (adresse configurable) et **MangaDex** (API officielle).
- Correspondance automatique prudente : en cas de doute entre deux œuvres (suite, spin-off, homonyme), Kumo vous montre les couvertures pour choisir plutôt que de se tromper.

## 🛠️ Pour les développeurs

### Stack
| Domaine | Choix |
| :--- | :--- |
| Framework | Flutter 3.50 / Dart 3.12, analyse stricte |
| État | `provider` (ChangeNotifier) |
| Données locales | SQLite via `drift` (WAL), `shared_preferences`, `flutter_secure_storage` |
| Réseau | `http`, `html`, `connectivity_plus`, garde HTTPS anti-SSRF |
| Arrière-plan | `workmanager`, `flutter_local_notifications` |
| Sécurité | `local_auth` (BiometricPrompt) |
| UI | Material 3, `google_fonts` (Inter), `cached_network_image` |

Architecture en couches **UI → Providers → Services de domaine → Dépôts / Sources**. Les spécifications complètes (produit, technique, base de données, design, plan de développement et décisions d'architecture) sont dans [`docs/`](docs/README.md).

### Lancer le projet
```bash
flutter pub get
./scripts/verify.sh   # format + analyse stricte + tests
flutter run
```

### Construire l'APK de release
```bash
flutter build apk --release --split-per-abi \
  --obfuscate --split-debug-info=build/symbols \
  --dart-define=ANILIST_CLIENT_ID=47683
```
R8 (minification + réduction des ressources) est activé. Pour signer avec votre propre clé, définissez `KEYSTORE_STORE_FILE`, `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_ALIAS` et `KEYSTORE_KEY_PASSWORD` ; sans ces variables, la clé de débogage locale est utilisée.

---

<div align="center"><sub>Kumo n'héberge aucun contenu : l'application affiche les pages fournies par les sources publiques configurées.</sub></div>

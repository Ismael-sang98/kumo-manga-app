# Kumo — Design System & Spécification UI / UX (`UI_UX_DESIGN`)

**Version** : 2.0 (Évolution ciblée sur la base visuelle Kumo existante — référence [asset/screen.jpg](../asset/screen.jpg) & [app_theme.dart](../lib/theme/app_theme.dart))  
**Plateforme cible** : Android (`Material 3`, `minSdk 21`, cibles tactiles `>= 48 dp`, adaptation responsive 2 à 6 colonnes)  
**Références** : [03_APPFLOW.md](03_APPFLOW.md) · [01_PRD.md](01_PRD.md)

---

## 1. Design Tokens (Source Unique de Vérité)

> Aucune couleur hexadécimale, rayon de bordure, durée d'animation ou niveau de flou ne doit être codé en dur de façon dispersée dans les écrans. Tout passe par `Theme.of(context).colorScheme` et `Theme.of(context).extension<AppThemeExtension>()!`.

### 1.1 Palette de Couleurs Exacte

#### Mode Sombre (Thème Signature Principal — défaut au 1er lancement)

| Token sémantique | Hex / RGBA | Rôle UI Strict |
| :--- | :--- | :--- |
| `scaffoldBackgroundColor` / `surface` | `#051424` | Fond principal nocturne « Deep Midnight Navy » |
| `surfaceContainer` / `surfaceElevated` | `#122131` | Cartes, champs de recherche, conteneurs élevés, bottom sheets |
| `surfaceContainerHigh` | `#1B2D42` | Surfaces interactives sélectionnées, badges compteurs |
| `primary` | `#D0BCFF` | Accent lavande principal (titre AppBar, CTA actifs, progress slider) |
| `onPrimary` | `#3C0091` | Texte et icônes sur fond `primary` (contraste `> 8:1`) |
| `primaryContainer` / `primaryAccent` | `#A078FF` | Conteneurs accentués, dégradés cartes hors-ligne & logo |
| `secondary` | `#FFAFD3` | Accent secondaire Sakura (favoris, micro-accents) |
| `onSurface` | `#D4E4FA` | Texte principal haute lisibilité |
| `onSurfaceVariant` / `secondaryText` | `#CBC3D7` | Sous-titres, métadonnées, synopsis, labels secondaires |
| `glassSurface` | `rgba(5, 20, 36, 0.65)` | Fond translucide des surfaces `GlassSurface` |
| `glassBorder` | `rgba(255, 255, 255, 0.10)` | Bordure hairline `1 px` des panneaux Glassmorphism |
| `success` | `#4CAF50` | Connecté AniList, téléchargement terminé, test source OK |
| `warning` | `#FFC107` | Correspondance ambiguë, avertissement réseau/source, étoile note |
| `error` | `#CF6679` | Erreur réseau/API, échec téléchargement, actions destructives |
| `offline` | `#9E9E9E` | États inactifs / chapitres déjà lus (atténués) |
| `anilistBrand` | `#02A9FF` | Badge compact `AL` uniquement (identifiant suivi AniList) |

#### Mode Clair (Thème Secondaire — accessible connecté **et déconnecté**)

| Token sémantique | Hex / RGBA | Rôle UI Strict |
| :--- | :--- | :--- |
| `scaffoldBackgroundColor` / `surface` | `#F5F3FF` | Fond principal « Soft Lavender Mist » |
| `surfaceElevated` | `#FFFFFF` | Cartes et bottom sheets |
| `surfaceContainer` | `#ECE6F0` | Conteneurs secondaires, barres de recherche |
| `primary` / `primaryAccent` | `#6750A4` | Accent violet profond (contraste AA sur `#F5F3FF` et `#FFFFFF`) |
| `onPrimary` | `#FFFFFF` | Texte sur fond `primary` |
| `primaryContainer` | `#EADDFF` | Fonds d'état actif et badges |
| `secondary` | `#E91E8C` | Accent favoris |
| `onSurface` | `#1C1B1F` | Texte principal |
| `onSurfaceVariant` / `secondaryText` | `#49454F` | Texte secondaire |
| `glassSurface` | `rgba(245, 243, 255, 0.70)` | Fond translucide clair |
| `glassBorder` | `rgba(0, 0, 0, 0.06)` | Bordure hairline claire |
| `success` / `warning` / `error` / `offline` | `#2E7D32` / `#ED6C02` / `#B3261E` / `#757575` | États sémantiques mode clair |

### 1.2 Échelle Typographique (`Inter` via `google_fonts`)

| Rôle Typographique | Taille | Graisse | Interligne | Tracking | Usage |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `appBrandTitle` | `24 sp` | `800` (ExtraBold) | `1.2` | `-0.5` | Titre `Kumo` dans AppBar Explorer |
| `screenTitle` | `20 sp` | `700` (Bold) | `1.25` | `-0.2` | Titres AppBar secondaires & Bottom Sheets |
| `sectionTitle` | `18 sp` | `700` (Bold) | `1.3` | `-0.2` | Sections *Tendances actuelles*, *Continuer la lecture* |
| `titleMedium` | `16 sp` | `600` (SemiBold) | `1.35` | `0` | Titres de cartes réglages, HUD lecteur, lignes chapitres |
| `bodyMedium` | `14 sp` | `400` (Regular) | `1.5` | `0` | Synopsis, messages explicatifs, états vides |
| `cardTitle` | `13 sp` | `600` (SemiBold) | `1.25` | `0` | Titres de mangas sous couvertures (max 2 lignes, ellipsis) |
| `labelSmall` | `12 sp` | `600` (SemiBold) | `1.2` | `0.1` | Chips genres, compteurs pages/chapitres, sous-titres |
| `microBadge` | `10 sp` | `700` (Bold) | `1.1` | `0.5` | Badges `AL`, `Chap. 42`, `VF`/`VA`, `MODE HORS LIGNE` |

### 1.3 Géométrie, Espacements, Glassmorphism & Motion

| Catégorie | Token | Valeur | Règle d'Application |
| :--- | :--- | :--- | :--- |
| **Grille d'espacement** | `spaceXS / SM / MD / LG / XL` | `4 / 8 / 12 / 16 / 20 / 28 dp` | Marge horizontale écran : `20 dp` (Explorer/Profil), `16 dp` (Grilles/Listes). Écart grille : `12 dp` H / `16 dp` V. |
| **Rayons de bordure** | `radiusBadge` / `radiusCard` / `radiusInput` / `radiusModal` / `radiusPill` | `8 / 12 / 16 / 20 / 999 dp` | Cartes couverture : `12 dp` (ratio `2:3`), Barre recherche : `16 dp`, Bottom Sheets : `20 dp` haut, Chips : `999 dp`. |
| **Flous Glassmorphism** | `blurLight / blurNormal / blurHeavy` | `8.0 / 14.0 / 20.0` (sigma) | Toujours encapsulé dans `RepaintBoundary` + `ClipRRect` pour maintenir les **60 FPS**. |
| **Animations** | `durationMicro / Component / Navigation` | `150 / 200 / 300 ms` | Courbe par défaut : `Curves.easeOutCubic`. Press micro-interaction : `scaleDown = 0.96`. |
| **Ouverture (moment signature)** | `KumoLaunchSequence` | `1150 ms` intro + `460 ms` sortie | Prend le relais du splash natif (même nuage vectoriel, fond `#051424`, même centre) : halo lavande, respiration des bouffées gauche → haut → droite, montée du nuage et révélation lettre à lettre de « Kumo », puis dissolution sur l'Accueil (qui se pose de `1.035` à `1`). L'Accueil se charge dessous : la sortie attend `LibraryProvider` + `SettingsProvider` (plafond `2,5 s`). Animations réduites : aucun mouvement, fondu `200 ms`. Courbe d'arrivée `Cubic(0.16, 1, 0.3, 1)`. |
| **Retours tactiles** | `AnimatedPressable`, `NavigationBar` | `90 ms` appui / `220 ms` relâche | Appui complet garanti même sur tap éclair ; désactivé si animations réduites. Changement d'onglet : fade-through (`0.97 → 1`, `220 ms`) + `HapticFeedback.selectionClick`. |
| **Images réseau** | `kImageFadeIn / kImageFadeOut` | `200 / 100 ms` | Remplace le défaut `CachedNetworkImage` (500 ms / 1 s) qui faisait « traîner » les couvertures au défilement. |
| **Lecteur (ADR-0004)** | `ZoomableReaderPage`, `ReaderRoute` | `260 ms` zoom / `300 ms` route | Double-tap : zoom animé `×1 ↔ ×2,5` centré sur le doigt (`Cubic(0.2, 0, 0, 1)`), pincement `×1..×4`, `PageView` verrouillé tant que la page est zoomée. Tap latéral : page suivante/précédente `280 ms` même courbe. Ouverture du lecteur et changement de chapitre : fondu sur noir + `0.98 → 1`. Animations réduites : zoom et route instantanés. |
| **Apparition des listes** | `StaggeredReveal` | `220 ms`, décalage `30 ms` | Fondu + montée `12 dp` des 12 premiers éléments, une seule fois par écran (pas au défilement ni au filtrage). Désactivé si animations réduites. |

### 1.4 Identité Visuelle & Logo Original Kumo (Remplacement de `asset/logo.png`)
- **Action obligatoire** : supprimer l'illustration tierce actuelle (`asset/logo.png` — personnage Naruto) et la remplacer par une création vectorielle/PNG originale **Kumo** (`1024×1024 px` source) :
  - **Forme** : nuage géométrique minimaliste et épuré (courbes douces équilibrées) évoquant la légèreté de lecture.
  - **Couleurs** : dégradé doux `#D0BCFF → #A078FF` sur fond `#051424`.
  - **Déclinaisons générées** : icône adaptative Android (`foreground` centré dans la safe-zone `66%` + background `#051424` via `flutter_launcher_icons`) et splash screen natif Android 12+ (`#051424` via `flutter_native_splash`).

---

## 2. Spécification des Composants Réutilisables

| Composant | Fichier cible | Anatomie & États Obligatoires | Améliorations ciblées v2 |
| :--- | :--- | :--- | :--- |
| **`GlassSurface`** | `lib/widgets/glass_surface.dart` | `RepaintBoundary` + `ClipRRect` + `BackdropFilter` + `Container` (`glassSurface`, `glassBorder`). Supporte `borderTopOnly` pour BottomNav et BottomSheets. | Ajout obligatoire de `RepaintBoundary` autour du `BackdropFilter` pour éliminer les chutes de framerate lors du scroll. |
| **`AppMangaCard`** | `lib/widgets/app_manga_card.dart` | `AnimatedPressable` → couverture `2:3` `Hero` (`memCacheWidth: 250`), dégradé bas subtil pour lisibilité du score étoile, badges haut-gauche (`AL`, cœur, téléchargé), badge progression haut-droite (`Chap. X`), titre 2 lignes. | Ajouter un léger dégradé noir en bas de couverture (`Colors.transparent -> Colors.black54`) afin que le score `★ 85` reste lisible même sur couvertures claires (constaté sur [asset/screen.jpg](../asset/screen.jpg)). |
| **`GenreFilterChip`** | `lib/widgets/explore/genre_filter_chip.dart` | Pill arrondie `999 dp`, sélection `primary`/`onPrimary`, non sélectionné `surfaceContainer`. | **Correction bug visuel constaté sur [asset/screen.jpg](../asset/screen.jpg)** : supprimer le clipping du texte à droite (`Action`, `Adventure`, `Comedy`) via `padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8)` et `labelPadding` explicite, hauteur min `40–48 dp`. |
| **`SourceCandidatePickerSheet`** *(v3 Comparateur Visuel)* | `lib/widgets/details/source_candidate_picker_sheet.dart` | `GlassSurface(borderTopOnly: true, radius: 20)` + en-tête de référence affichant la **couverture AniList** et le titre recherché + liste top 5 candidats avec **miniature couverture source (`coverUrl`)**, badge `ID AniList vérifié` (icône `verified_rounded`), badge source `Anime-Sama`/`MangaDex`, pilule `VF`/`VA`, badge pourcentage coloré + bouton *« Rechercher manuellement »*. | Comparaison visuelle côte-à-côte éliminant 100 % des doutes entre homonymes, suites et spin-offs. |
| **`SourceLanguageBar`** *(v3)* | `lib/widgets/details/source_language_bar.dart` | Barre compacte sur `MangaDetailsScreen` affichant la source active (`Anime-Sama` / `MangaDex`), sélecteur rapide `VF / VA`, badge d'information **« VF indisponible · Lecture en VA »** si `isLanguageFallback == true`, et actions *« Changer / Réinitialiser l'association »*. | Bascule de source en 1 tap, transparence totale sur le repli VA et purge rapide d'un ancien lien. |
| **`StorageQuotaCard`** *(Nouveau)* | `lib/widgets/downloads/storage_quota_card.dart` | Carte `surfaceContainer` (`radius: 16`) affichant l'espace utilisé vs quota (`1,8 Go / 5,0 Go` ou `Illimité`), barre de progression segmentée, et indicateur *« Wi-Fi uniquement »* si actif. | Rend le quota et l'état réseau immédiatement lisibles dans `DownloadsScreen`. |
| **`ReaderHUD`** | `lib/widgets/reader/reader_hud.dart` | Barres haute et basse en fondu + glissement `200 ms` (`FadeTransition` + `SlideTransition`, sans relayout), dégradé sombre, titre/chapitre, pastille du mode (`RTL` / `LTR` / `Webtoon`), bouton Recommencer, `AnilistFollowButton(compact)`, slider de pages avec libellé, 4 actions bas *Paramètres / Précédent / Chapitres / Suivant* (cibles `48×48 dp`, infobulles). | Masqué : remplacé par `ReaderProgressIndicator` (barre `2 dp` couleur `primary` + pastille « 12 / 45 » en bas à droite, `labelSmall`, fond `black54`). |
| **`ChapterListTile`** *(ADR-0004)* | `lib/widgets/details/chapter_list_tile.dart` | Ligne compacte `64 dp` : numéro `titleMedium` chiffres tabulaires (colonne `56 dp`), titre propre 1 ligne (ou *Chapitre N*), sous-ligne d'état (*Lu* / *Page N* / *Téléchargé* / *Protégé*), actions bouclier + téléchargement `48 dp`. Lu : opacité `0,5` + coche `primary`. Chapitre en cours : carte `primaryContainer` `α 0,35`, `radiusCard`, barre de progression `3 dp`, pastille *Reprendre*. Séparateurs `outlineVariant α 0,12`. | Montre 9–10 chapitres par écran (contre 7) et rend la reprise évidente. |
| **`OfflineStateCard`** | `lib/widgets/shared/offline_state_card.dart` | Carte centrée `maxWidth: 420`, icône `cloud_off_rounded`, badge `MODE HORS LIGNE`, message `AppError.userMessage`, CTA *Vérifier la connexion* + secondaire *Voir mes téléchargements (N)*. | Extraite de `SearchScreen` pour réutilisation homogène. |

---

## 3. Cartographie Écran par Écran & Améliorations Ciblées

| Écran (`03_APPFLOW.md`) | Structure & Sections | États Requis | Améliorations UI v2 par rapport à l'existant |
| :--- | :--- | :--- | :--- |
| **`S-01` `MainScreen`** | `IndexedStack` + `NavigationBar` dans `GlassSurface` (4 onglets : *Accueil*, *Catalogue*, *Bibliothèque*, *Téléchargements*). | Badge compteur discret sur *Téléchargements* si file active `> 0`. | Envelopper `GlassSurface` dans `RepaintBoundary` ; ajouter un badge numérique sur l'onglet *Téléchargements* pendant un téléchargement actif. |
| **`S-02A` `HomeScreen`** | `SliverAppBar` (`Kumo` + avatar Profil), `HomeScopePillsBar` (*Tout / En cours / Manga / Manhwa*), `HeroSpotlightCarousel` (5 bannières, auto-défilement 6 s, échelle `0.93` des voisines, pastilles animées), `ContinueReadingCarousel` (progression série, badge `+N nouv.`, bouton **Reprendre** 1-clic), *Top 10 du moment* (`TopTenNumberedCarousel`, chiffres contour lavande), rails *En cours de diffusion*, *Nouvelles séries en cours*, *Les mieux notés*. | Chargement (squelette statique), Peuplé, Rechargement portée (contenu atténué + fondu croisé), Hors-ligne (`OfflineStateCard` + reprise locale conservée). | Motion désactivé si `MediaQuery.disableAnimations` ; reprise 1-clic jamais sur correspondance non certifiée (bascule fiche + message). |
| **`S-02` `SearchScreen`** *(onglet Catalogue)* | `SliverAppBar` (*Catalogue* + avatar Profil), `ExploreSearchBar` (debounce `600 ms`), boutons *Filtres* (badge nombre de filtres actifs) et **Surprends-moi**, `CatalogueActiveFiltersBar` (`InputChip` supprimables), grille dense infinie `2..6` colonnes (`AppMangaCard`), `CatalogueFilterSheet` (Tri, Statut, Format & origine, Genres FR, Score minimum, Année) et `QuickPreviewSheet` au maintien. | Chargement, Peuplé, Pagination (*Charger plus*), Vide (avec/sans filtres), Hors-ligne (`OfflineStateCard`). | Les carrousels *Mes suivis / Tendances / Populaires* migrent vers l'Accueil (`S-02A`) ; *Surprends-moi* exclut bibliothèque et tirages précédents. |
| **`S-03` `LibraryScreen`** | `SliverAppBar` (recherche inline, filtres `LibraryFilterSheet` — statut de parution, chapitres à rattraper, format, genres FR — avec badge compteur, menu 8 tris, toggle Grille/Liste) + 3 onglets compteurs (*AniList*, *Favoris locaux*, *Téléchargés*) + sous-chips statuts AniList + grille responsive `2..6` cols ou liste. | Chargement, Vide par onglet, Vide sur recherche, Peuplé, Menu contextuel appui long. | **Corriger menu contextuel** (navigation directe vers `MangaDetailsScreen` + suppression téléchargements avec dialogue de confirmation) ; activer les **8 tris réels**. |
| **`S-04` `DownloadsScreen`** | AppBar (*Téléchargements* + bouton réglages), `StorageQuotaCard`, section *En cours / File d'attente* (progression pages, pause/reprise, annuler, erreur ou attente Wi-Fi), section *Mangas téléchargés* (taille Mo/Go, indicateur protégé). | Vide, En cours, En pause Wi-Fi, Quota dépassé (bandeau d'alerte), Peuplé. | Ajouter `StorageQuotaCard`, bouton d'annulation + retry par tâche, `CachedNetworkImage` au lieu de `NetworkImage` brut, et enrichir `DownloadSettingsSheet` (`Wi-Fi uniquement`, `Nettoyage auto: Désactivé / Après lecture / Différé 24h`, `Conserver N derniers chapitres`, `Quota Go` sélecteur `Illimité / 1 / 2 / 5 / 10 Go`). |
| **`S-05` `MangaListScreen`** | AppBar transparente + bannière réseau instable optionnelle + grille responsive paginée. | Chargement initial, Chargement page suivante, Erreur plein écran, Bannière cache, Peuplé. | Réutiliser `AppMangaCard` au lieu de dupliquer `_buildMangaCard`. |
| **`S-06` `MangaDetailsScreen`** | Bannière floutée, couverture `Hero` + métadonnées + score + statut + format, barre d'actions (*Reprendre/Commencer*, Favori, `AnilistFollowButton`), synopsis dépliable, `SourceLanguageBar`, bandeau ambigu optionnel, liste chapitres. | Chargement source (avec chapitres offline immédiats), Exact/High, Ambigu (bandeau + `SourceCandidatePickerSheet`), Introuvable (recherche manuelle), Offline partiel. | Découper le fichier de `1 363` lignes en sous-widgets `<= 200` lignes ; intégrer `SourceLanguageBar`, bandeau & sheet `SourceCandidatePickerSheet`, icône bouclier `isProtected` par chapitre téléchargé. |
| **`S-07` `ReaderScreen`** | Canvas plein écran (`PageViewer` RTL/LTR ou `WebtoonViewer`) + `ReaderHUD` auto-masqué `4 s` + `ReaderSettingsSheet` + `ReaderChaptersSheet`. | Chargement page, Erreur page avec bouton *Réessayer* (et auto-refresh MangaDex 15 min), Fin de chapitre : *Chapitre suivant* si disponible, sinon vue « Vous êtes à jour » (`ReaderEndOfChapter`) avec alerte 1 tap *Me prévenir du prochain chapitre* (séries `RELEASING`) et rail *Dans la même veine*. | Lecture fluide (ADR-0004) : zoom animé, emplacement de page au ratio `1:1,42` avec numéro (aucun saut de hauteur), pastille d'introduction du chapitre `1,6 s` (remplace le message répété), repère de progression permanent discret, route noire sans flash ; conserver l'expérience épurée ; améliorer feedback erreur image unitaire et conserver la sauvegarde synchrone sur cycle de vie. |
| **`S-08` `ProfileScreen`** | Carte compte AniList (état connecté / déconnecté / erreur + indicateur file de sync différée), **carte Apparence (Mode sombre/clair)**, section **Multi-Sources** (Anime-Sama URL + test/save/restore + MangaDex + priorité + langue par défaut), section **Veille & Notifications** (switch + intervalle `6/12/24 h` + *Vérifier maintenant*), pied de page logo Kumo + version. | Chargement auth, Connecté, Déconnecté, Session expirée, Sync en cours. | **Rendre le toggle thème visible même déconnecté** ; unifier la gestion des sources et ajouter le bloc Notifications locales (demandant `POST_NOTIFICATIONS` uniquement à l'activation). |
| **`S-10` `AppLockScreen`** + **`M-10` `AppLockPromptSheet`** + carte *Sécurité* (`S-08`) | Fond `#051424`, nuage vectoriel `KumoLaunchMark` centré exactement comme le splash natif (continuité splash → verrou → Accueil), titre *Kumo est verrouillé*, bouton `FilledButton.icon` *Déverrouiller* (icône empreinte), message d'état sous le bouton. Feuille *Protéger Kumo* (titre, phrase « Déverrouillez avec votre empreinte ou le code du téléphone. », *Activer le verrouillage* / *Plus tard*). Carte *Sécurité* : interrupteur *Verrouiller Kumo* + sélecteur *Reverrouiller après* (*Immédiatement / 1 min / 5 min / 15 min*). | Verrouillé (dialogue système auto), Authentification en cours (bouton désactivé), Annulé (*Touchez Déverrouiller pour réessayer.*), Trop de tentatives (`ERR_LOCK_LOCKED_OUT`), Indisponible (`ERR_LOCK_UNAVAILABLE` + *Désactiver le verrouillage*), Déverrouillé (fondu `200 ms`). | Aucun contenu applicatif visible sous l'écran ; aperçu des récentes masqué ; animations réduites respectées. |
| **`S-09` `AnilistLoginScreen`** | AppBar *Connexion AniList* + `WebViewWidget` + overlay chargement + vue erreur lisible. | Chargement, WebView active, Erreur réseau/Redirect URL. | Conserver le verrouillage strict `*.anilist.co` / `mangaapp://callback`. |

---

## 4. Règles d'Accessibilité, Performance (60 FPS) & Adaptation Android

1. **Cibles Tactiles & Lisibilité (WCAG AA)** :
   - Toute zone cliquable (icônes, chips, boutons d'action chapitre, contrôles HUD) respecte une zone tactile minimale de **`48 × 48 dp`**.
   - Contraste texte / fond `>= 4.5:1` pour le corps de texte et `>= 3.0:1` pour les grands titres et icônes dans les deux thèmes (Sombre et Clair).
   - Chaque `IconButton` et bouton personnalisé porte un `tooltip` ou `Semantics(label: ...)` en français pour TalkBack Android.
   - Respect du facteur d'échelle texte système (`MediaQuery.textScalerOf`) sans débordement `RenderFlex overflowed`.
2. **Budget Mémoire & 60 FPS** :
   - Toute couverture en grille/liste utilise `CachedNetworkImage` avec `memCacheWidth` plafonné (`200–250 px`), jamais `NetworkImage` brut non mis en cache.
   - Tout `BackdropFilter` est isolé dans un `RepaintBoundary` pour éviter de recalculer le flou sur toute l'arborescence.
   - Les écrans volumineux utilisent des listes paresseuses (`SliverList` / `ListView.builder` / `GridView.builder`) et des widgets `const` granulaires afin de limiter les reconstructions `Provider` (préférer `context.select` à `context.watch` global quand un seul champ change).
3. **Adaptation Android (SafeArea & Responsive)** :
   - Utilisation systématique de `SafeArea` sur les écrans standards et `SystemUiMode.immersiveSticky` uniquement dans `ReaderScreen` (avec restauration `edgeToEdge` dans `dispose()`).
   - Grilles adaptatives via `LayoutBuilder` : `columns = (maxWidth / 120).floor().clamp(2, 6)` (support téléphones compacts, grands écrans, tablettes et mode paysage).

# Kumo — Kit de Conception Maquettes pour Google Stitch

Ce dossier (`docs/maquettes/`) est prêt à recevoir vos exports **Google Stitch** (captures PNG/JPG, PDF ou exports HTML/CSS). Dès que vous les déposerez ici (ou que vous les partagerez dans le chat / via un lien de projet Stitch), j'inspecterai chaque écran pour générer un **`docs/05_UI_UX_DESIGN.md`** 100 % fidèle à vos maquettes avant de passer à la Phase 4.

---

## 1. Comment procéder dans Google Stitch

1. **Format cible** : Mobile Android — **`390 × 844 px`** (ratio `9:19.5`, mode **Dark** prioritaire + variante **Light** optionnelle).
2. **Design System** : Collez d'abord le **Bloc A (Design System / `DESIGN.md`)** ci-dessous dans Stitch pour verrouiller la direction artistique, les couleurs, la typographie et le Glassmorphism.
3. **Génération écran par écran** : Générez les **8 écrans clés** (Bloc B) un par un dans le même projet Stitch pour conserver une cohérence totale.
4. **Comment me les envoyer** :
   - **Option 1 (recommandée)** : Enregistrez les images exportées de Stitch dans ce dossier `docs/maquettes/` avec les noms suggérés (`01_explore.png`, `02_library.png`, `03_downloads.png`, `04_manga_details.png`, `05_candidate_picker.png`, `06_reader_hud.png`, `07_profile_settings.png`, `08_logo_splash.png`), puis dites-moi simplement *"C'est prêt dans `docs/maquettes/`"*.
   - **Option 2** : Collez directement vos captures d'écran dans le chat, ou partagez votre **identifiant / lien de projet Stitch** (je peux aussi le lire directement via l'outil Stitch connecté).

---

## 2. Bloc A — Design System Prompt à coller dans Stitch (`DESIGN.md`)

> Copiez-collez ce bloc dans Google Stitch comme base de design system pour le projet **Kumo** :

```markdown
# Kumo — Mobile Manga Reader Design System (Android)

## Brand Identity & Atmosphere
Kumo ("cloud" in Japanese) is a refined, serene, ultra-fluid French-language manga and webtoon reader app for Android.
The atmosphere feels airy, nocturnal, and tactile: deep midnight-sky surfaces paired with soft cloud-lavender accents, subtle frosted glassmorphism panels (navigation bars, bottom sheets, floating HUDs), crisp manga cover artwork as the visual hero, and zero visual clutter.
Brand Logo: minimalist geometric cloud ("Kumo") with a soft lavender gradient (#D0BCFF to #A078FF) on a deep midnight navy rounded-square icon (#051424).

## Color Palette (Dark Mode — Signature Primary)
- Background / Canvas: #051424 (Deep Midnight Navy)
- Surface Elevated / Cards: #122131 (Twilight Slate)
- Surface Container High: #1B2D42 (Soft Indigo Slate)
- Glass Surface: rgba(5, 20, 36, 0.65) with 14px backdrop blur and 1px border rgba(255, 255, 255, 0.10)
- Brand Primary: #D0BCFF (Cloud Lavender)
- On Primary: #3C0091 (Deep Violet)
- Primary Accent / Container: #A078FF (Electric Lavender)
- Brand Secondary: #FFAFD3 (Sakura Mist)
- Text Primary: #D4E4FA (Moonlight White)
- Text Secondary: #CBC3D7 (Muted Lilac Gray)
- Semantic Success: #4CAF50
- Semantic Warning: #FFC107
- Semantic Error: #CF6679
- Semantic Offline / Muted: #9E9E9E
- AniList Brand Badge: #02A9FF

## Color Palette (Light Mode — Secondary)
- Background: #F5F3FF (Soft Lavender Mist)
- Surface Elevated: #FFFFFF
- Surface Container: #ECE6F0
- Primary: #6750A4
- Secondary: #E91E8C
- Text Primary: #1C1B1F
- Text Secondary: #49454F

## Typography
- Primary Font: Inter (Google Fonts)
- App Title / H1: 24px ExtraBold (800), -0.5px tracking, #D0BCFF
- Section Title / H2: 18px Bold (700), #D4E4FA
- Card / List Title: 13-14px SemiBold (600), max 2 lines with ellipsis
- Body / Synopsis: 14px Regular (400), line-height 1.5, #CBC3D7
- Badges / Micro-labels: 10-11px Bold (700), uppercase for status pills

## Geometry, Spacing & Components
- Base spacing grid: 4px (screen horizontal padding: 20px, section gap: 24-28px, grid gap: 12px)
- Card border radius: 12px (manga covers ratio 2:3), Search bar: 16px, Bottom sheets / Modals: 20-24px top radius, Chips & pills: 999px (full pill, generous horizontal padding 14px so labels NEVER clip)
- Touch targets: minimum 48x48dp for every interactive button, chip, and list item
- Manga Card anatomy: 2:3 rounded cover, subtle bottom gradient scrim for star rating (amber star + score), compact top-left status badges (AL blue pill, pink heart, green offline dot), clean 2-line title below.
- Bottom Navigation Bar: floating frosted glass bar with 3 destinations in French: "Explorer", "Bibliothèque", "Téléchargements".
```

---

## 3. Bloc B — Prompts Écran par Écran à générer dans Stitch (8 écrans)

Tous les textes d'interface sont en **français** (langue de l'application).

### Écran 1 — `01_explore.png` : Explorer (Accueil & Recherche)
```text
Design the main "Explorer" home screen for Kumo, a dark-mode French manga reader Android app (390x844).
Top frosted-glass app bar: left bold lavender "Kumo" wordmark with subtle minimalist cloud icon; right circular user avatar button (AniList profile).
Below app bar: full-width glassmorphic search input ("Rechercher un manga...") with search icon, followed by a horizontally scrollable row of clean full-pill genre chips ("Action", "Aventure", "Comédie", "Drame", "Fantaisie") with generous horizontal padding so text never clips.
Scrollable content sections:
1. "Continuer la lecture" — horizontal cards showing cover thumbnail, manga title, lavender badge "Reprendre Ch. 142 • p.8", subtle progress bar, and "Continuer" pill.
2. "Mes suivis AniList" — horizontal 2:3 manga cover cards with blue "AL" badge and bookmark status.
3. "Tendances actuelles" with right "Voir plus >" link — horizontal 3-column-visible cover cards with amber star rating overlay (e.g. ★ 85) and bookmark button.
4. "Les plus populaires" with right "Voir plus >" link.
Bottom frosted-glass Material 3 navigation bar with 3 tabs: "Explorer" (active lavender pill), "Bibliothèque", "Téléchargements".
```

### Écran 2 — `02_library.png` : Bibliothèque Unifiée
```text
Design the "Bibliothèque" screen for Kumo (390x844, dark mode midnight navy & cloud lavender).
Collapsible app bar titled "Bibliothèque" with right action icons: search, filter, sort menu (8 real sort criteria), and grid/list view toggle.
Below title: 3 clean tabs with compact pill counters: "AniList (18)", "Favoris locaux (12)", "Téléchargés (5)".
Under the AniList tab: horizontal status filter chips ("Tous", "En cours", "À lire", "En pause", "Terminés").
Main body: responsive 3-column manga grid (2:3 covers, 12px radius) showing clean overlays: top-right lavender chapter progress pill ("Ch. 42"), top-left compact badges (AL, heart, green offline download icon), bottom-left star score, 2-line title below.
Bottom frosted-glass navigation bar with "Bibliothèque" active.
```

### Écran 3 — `03_downloads.png` : Téléchargements & Stockage Hors-Ligne
```text
Design the "Téléchargements" screen for Kumo (390x844, dark mode).
App bar titled "Téléchargements" with right settings gear icon (opens download settings sheet) and Wi-Fi status pill ("Wi-Fi uniquement activé").
Top compact glass storage quota card: shows used offline storage bar (e.g. "1,8 Go / 5,0 Go utilisés", protected vs evictable breakdown).
Section 1 "File d'attente (2)" — active download cards with manga thumbnail, chapter title, page counter ("14 / 22 pages"), smooth lavender linear progress bar, pause/resume button and cancel icon. Show one downloading task and one paused/waiting-for-Wi-Fi task.
Section 2 "Mangas téléchargés" — clean list rows with cover thumbnail, title, "12 chapitres • 148 Mo", small shield icon indicating protected chapters, and chevron.
Bottom frosted-glass navigation bar with "Téléchargements" active.
```

### Écran 4 — `04_manga_details.png` : Fiche Manga & Liste des Chapitres
```text
Design the "MangaDetailsScreen" for Kumo (390x844, dark mode).
Hero header: blurred atmospheric manga banner image fading smoothly into #051424 midnight background, back button & share/source-fix menu on top.
Main header row: crisp 2:3 cover poster (left) + title ("Solo Leveling"), romaji subtitle, star score badge (★ 87), status pill ("Terminé"), format pill ("Manhwa").
Action bar: prominent lavender primary CTA button ("Reprendre Ch. 42"), secondary heart Favorite button, and AniList Follow/Status button ("En cours • AL").
Expandable synopsis block + wrap of genre pills.
Compact Source & Language selector bar: pill showing active source ("Anime-Sama • VF") with quick switch icon to change source (Anime-Sama / MangaDex) or language (VF / VA) or fix match.
Chapter section header: "179 chapitres" + ascending/descending sort toggle + bulk download button.
Chapter list items: chapter title ("Chapitre 42"), read/unread visual state (dimmed when read), subtle progress bar if partially read, shield pin icon (protected from eviction), and circular download/downloaded/progress action button on the right.
```

### Écran 5 — `05_candidate_picker.png` : Sélecteur de Candidats (Anti-Faux Positifs de Scraping)
```text
Design a frosted-glass modal bottom sheet over the MangaDetailsScreen in Kumo (390x844, dark mode) for the "Smart Source Matching" ambiguous candidate picker.
Top drag handle, title "Confirmez la correspondance", subtitle explaining "Plusieurs titres proches ont été trouvés pour « Solo Leveling ». Choisissez le bon manga :".
List of 4 selectable candidate cards: each shows optional mini cover thumbnail, exact scraped title, source badge ("Anime-Sama" or "MangaDex"), language pill ("VF" / "VA"), and a color-coded match confidence percentage pill (e.g. "76 %", "71 %", "64 %"). Highlight the top candidate with a subtle lavender border.
Bottom footer: outlined full-width button "Rechercher manuellement sur une autre source" with search icon.
```

### Écran 6 — `06_reader_hud.png` : Lecteur Immersif & HUD Glassmorphism
```text
Design the "ReaderScreen" with the translucent frosted-glass HUD visible for Kumo (390x844, dark mode).
Full-bleed black-and-white manga page filling the entire screen edge-to-edge.
Floating top glassmorphism bar: back arrow, manga title + chapter subtitle ("Solo Leveling — Chapitre 42"), chapter list drawer icon, and settings icon.
Floating bottom glassmorphism bar: previous chapter button, interactive lavender page slider with bubble indicator ("Page 8 / 24"), quick mode pill ("RTL" / "Webtoon"), and next chapter button.
Ultra-clean, unobstructed reading canvas in the center.
```

### Écran 7 — `07_profile_settings.png` : Profil AniList, Multi-Sources & Paramètres
```text
Design the "Profil et paramètres" screen for Kumo (390x844, dark mode).
Top centered app bar "Profil et paramètres" with back button.
Section 1 — AniList Account Card (glass surface): user avatar, username, green connected badge ("Synchronisation activée"), subtle pending offline queue pill if any ("Tout est synchronisé"), "Synchroniser ma liste" button, and subtle "Se déconnecter" button.
Section 2 — Apparence (ALWAYS visible even when logged out): clean card with Dark/Light mode toggle ("Mode sombre" with lavender switch).
Section 3 — Sources de scans (Multi-Sources): card listing configured connectors ("Anime-Sama" with custom HTTPS URL input, "Tester", "Enregistrer", VF/VA selector & priority drag handle; "MangaDex" toggle & FR/EN selector).
Section 4 — Veille & Notifications: toggle for background new chapter alerts, frequency selector ("Toutes les 12 h"), and "Vérifier maintenant" button.
Section 5 — À propos & Confidentialité: Kumo minimalist cloud logo, version "v2.0.0".
```

### Écran 8 — `08_logo_splash.png` : Logo Original Kumo & Écran Hors-Ligne
```text
Design two clean visual reference frames side-by-side for Kumo:
Left: Android adaptive app icon & Splash Screen on #051424 deep midnight navy background featuring an original minimalist geometric cloud logo ("Kumo") rendered in a soft lavender gradient (#D0BCFF to #A078FF) with clean modern proportions and zero copyrighted anime characters.
Right: Kumo Offline Empty State card ("MODE HORS LIGNE" pill, soft glowing cloud-off icon, French message "Pas de connexion internet", primary lavender button "Vérifier la connexion", secondary outlined button "Voir mes téléchargements (5)").
```

---

## 4. Checklist avant retour

- [ ] Palette Dark (`#051424` / `#122131` / `#D0BCFF` / `#FFAFD3`) respectée ou ajustée selon vos goûts
- [ ] Chips de genres lisibles sans texte coupé
- [ ] Sélecteur de candidats anti-faux positifs maqueté
- [ ] Logo original Kumo (nuage) prêt pour remplacer `asset/logo.png`
- [ ] Captures déposées dans `docs/maquettes/` (ou partagées dans le chat / via lien Stitch)

# ADR-0004 : Lecteur Fluide, Liste de Chapitres Compacte & Mouvement Unifié

- **Statut** : Accepted
- **Date** : 2026-12-15
- **Décideurs** : Utilisateur / Product Owner & Architecture Kumo
- **Documents liés** : [ADR-0001](0001-stack-and-architecture.md), [03_APPFLOW.md](../03_APPFLOW.md), [05_UI_UX_DESIGN.md](../05_UI_UX_DESIGN.md), [07_IMPLEMENTATION_PLAN.md](../07_IMPLEMENTATION_PLAN.md), [08_TESTING_STRATEGY.md](../08_TESTING_STRATEGY.md)

---

## 1. Contexte

L'utilisateur trouve la lecture peu fluide et la liste des chapitres datée ; il souhaite une application plus moderne sur l'ensemble des écrans. Constats sur le code existant :

- **Zoom** : le double-tap saute instantanément à `×2,5` (aucune animation) ; `InteractiveViewer` reste en mode panoramique à l'échelle `1`, ce qui entre en concurrence avec le glissement du `PageView` et rend le changement de page parfois « collant ».
- **Chargement de page** : un `CircularProgressIndicator` de `300 px` de haut remplace chaque page en attente ; en Webtoon la hauteur saute ensuite à celle de l'image (défilement qui « bondit »).
- **HUD** : les barres sortent de l'écran par `AnimatedPositioned` (reconstruction de layout à chaque frame), boutons bas sans infobulle ni cible `48 dp`, aucun repère de progression quand le HUD est masqué.
- **Changement de chapitre** : `MaterialPageRoute` (glissement plein écran blanc → noir) ; message *« Appuyez au centre… »* répété à chaque ouverture.
- **Liste des chapitres** : cartes de `~80 dp` (icône livre générique, padding `16`), aucune mise en avant du chapitre en cours ni de sa progression ; pour une série de 1 000 chapitres, 7 lignes visibles par écran.

## 2. Options Considérées & Décisions

### Décision A — Repère de progression, HUD masqué
| Option | Retenue |
| :--- | :---: |
| **A1 : Fine barre de progression `2 dp` en bas + pastille « 12 / 45 » discrète, masquées quand le HUD est visible** | ✅ |
| A2 : Rien (plein écran pur) | ❌ |
| A3 : Option dans les réglages | ❌ |

### Décision B — Zoom
| Option | Retenue |
| :--- | :---: |
| **B1 : Double-tap animé (`260 ms`, `Cubic(0.2, 0, 0, 1)`) centré sur le point touché + pincement libre `×1..×4`, `PageView` verrouillé pendant le zoom, panoramique activé uniquement si zoomé** | ✅ |
| B2 : Tap instantané, pincement seul | ❌ (le petit délai du tap simple est accepté, comme dans les lecteurs de référence) |

### Décision C — Liste des chapitres
| Option | Retenue |
| :--- | :---: |
| **C1 : Lignes compactes `64 dp` : numéro en chiffres tabulaires à gauche, titre propre (sans répéter « Chapitre N »), lus estompés avec coche, chapitre en cours mis en avant (carte teintée, barre de progression, pastille *Reprendre*)** | ✅ |
| C2 : Cartes aérées allégées | ❌ |

### Décision D — Mouvement unifié (tous les écrans)
- **D1** : Ouverture du lecteur et passage de chapitre par une route dédiée `ReaderRoute` (fondu sur fond noir `300 ms` + légère mise à l'échelle `0,98 → 1`), plus de flash clair.
- **D2** : Apparition échelonnée `StaggeredReveal` (fondu + montée `12 dp`, `220 ms`, décalage `30 ms`, 12 premiers éléments, une seule fois par écran) pour la liste des chapitres, la bibliothèque et les grilles de listes (`MangaListScreen`). Les écrans d'état (Téléchargements, Profil) restent statiques : un seul moment animé par écran.
- **D3** : Les transitions de pages standard restent `PredictiveBackPageTransitionsBuilder` (défaut Flutter Android, compatible retour prédictif Android 14+).
- **D4** : Toute animation non essentielle est coupée si `MediaQuery.disableAnimations` est actif (zoom instantané, apparition sans mouvement, route en fondu `0 ms`).

## 3. Conséquences

- **Aucun changement de schéma ni de clé persistée** ; aucune nouvelle dépendance.
- Nouveaux composants : `ZoomableReaderPage`, `ReaderPagePlaceholder`, `ReaderProgressIndicator`, `ReaderChapterIntro`, `ReaderRoute`, `StaggeredReveal`, `ChapterResumeBanner` (dans `ChapterListTile`).
- Le message *« Appuyez au centre pour afficher/masquer »* est remplacé par une pastille d'introduction du chapitre (`Chapitre 129 · Titre`, `1,6 s`) qui rappelle le geste.
- `ReaderScreen` (895 lignes, hérité) est allégé en extrayant l'image réessayable (`ReaderPageImage`) et les états de chargement / erreur dans `lib/widgets/reader/`.

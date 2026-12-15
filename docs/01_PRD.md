# Kumo — Product Requirements Document (PRD)

**Version** : 2.0 (Retro-Spec + Plan d'Évolution)  
**Plateforme cible officielle** : Android (distribution directe APK via GitHub Releases, compatibilité multiplateforme Flutter préservée via l'abstraction `_io.dart` / `_stub.dart`)  
**Langue produit** : Français (UI, messages d'erreur, notifications) — Identifiants techniques et API en Anglais

---

## 1. Vision Produit & Problème Résolu

### 1.1 Problème Utilisateur
Les lecteurs francophones de mangas et webtoons sur Android subissent une fragmentation pénible :
1. **Décalage entre catalogue et sources de lecture** : les bases de suivi (AniList) indexent les œuvres sous des titres japonais romaji (`Shingeki no Kyojin`, `Na Honjaman Level Up`), anglais (`Solo Leveling`) ou natifs, alors que les sites de scans utilisent des titres francisés, abrégés ou partiels. Un scraping naïf associe fréquemment le mauvais manga lorsqu'un titre est raccourci ou ambigu.
2. **Expérience de lecture et hors-ligne fragile** : lecture instable dans les transports, téléchargements perdus à la fermeture de l'application, absence de gestion fine du stockage (quota, Wi-Fi uniquement, protection des chapitres favoris).
3. **Suivi manuel fastidieux** : obligation de mettre à jour AniList à la main, perte de synchronisation lors d'une lecture hors-ligne, absence d'alerte lors de la sortie d'un nouveau chapitre.

### 1.2 Proposition de Valeur de Kumo
**Kumo** (*nuage* en japonais) est une application Flutter Android **rapide, hors-ligne d'abord (offline-first) et sans serveur intermédiaire**, qui combine :
- Un **catalogue riche propulsé par AniList** (tendances, populaires, recherche, genres, synonymes et synchronisation de compte) ;
- Une **architecture multi-sources on-device sécurisée** avec un **moteur de correspondance intelligente anti-faux positifs** (scoring multi-variantes, seuils de confiance, sélecteur de candidats et association manuelle persistante) ;
- Un **lecteur immersif 60 FPS** (paginé RTL/LTR + Webtoon continu) avec reprise au pixel/page près ;
- Un **gestionnaire hors-ligne fiable sur SQLite/Drift** (file persistée, reprise partielle, quota avec éviction LRU protégée, mode Wi-Fi uniquement) ;
- Une **veille automatique de nouveaux chapitres** avec notifications locales et une **identité visuelle originale Kumo** en Glassmorphism.

### 1.3 Hors-Périmètre Explicite (Non-Goals)
Les éléments suivants sont explicitement exclus de ce périmètre produit :
- Aucun backend propriétaire Kumo, aucun compte utilisateur Kumo dédié, aucune collecte télémétrique ou publicitaire.
- Aucun hébergement ni redistribution de fichiers de scans par Kumo (toute lecture s'effectue directement depuis l'appareil vers les sources configurées par l'utilisateur).
- Aucun contournement automatisé de CAPTCHA / protection anti-bot (en cas de blocage 403/challenge, Kumo signale clairement l'état à l'utilisateur sans tentative de contournement).
- Aucune publication immédiate obligatoire sur Google Play Store (canal officiel = **APK signé distribué via GitHub Releases**), tout en adoptant une hygiène propre (logo original Kumo sans copyright tiers, politique de confidentialité, keystore de signature release).
- Aucune prise en charge de lecture d'animes/vidéos ni de romans EPUB complets.

---

## 2. Personas & Profils Utilisateurs

| Persona | Profil & Contexte d'Usage | Besoins Clés | Accès / Capacités |
| :--- | :--- | :--- | :--- |
| **Lecteur Invité (Hors-Compte)** | Lit des mangas gratuitement sans créer de compte AniList, souvent dans les transports. | Explorer le catalogue, lire immédiatement en VF/VA, enregistrer des favoris locaux, télécharger des chapitres, changer de thème clair/sombre. | Accès complet aux modules Exploration, Lecture, Bibliothèque locale (Favoris + Téléchargements), Multi-Sources, Notifications locales et Paramètres. |
| **Lecteur Connecté AniList** | Suit des dizaines de séries sur AniList et veut garder sa progression synchronisée automatiquement. | Connexion OAuth sécurisée, affichage prioritaire de ses lectures en cours, synchronisation automatique après chaque chapitre lu (y compris différée après lecture hors-ligne). | Toutes les capacités Invité + Sync liste AniList, Suivi/Statut/Retrait, Synchronisation de progression anti-régression et onglet AniList en Bibliothèque. |
| **Power User Offline & Multi-Sources** | Télécharge des dizaines de chapitres en Wi-Fi, lit des œuvres aux titres obscurs ou multi-langues (VF/VA). | Correspondance fiable entre AniList et plusieurs sources, choix de langue par manga, contrôle de la file de téléchargement persistée, protection contre l'éviction, quota Go et alertes de nouveaux chapitres. | Toutes les capacités + Configuration avancée des sources, associations manuelles détaillées par source, protection de chapitres (`isProtected`), règles d'éviction et planification de veille chapitres. |

---

## 3. Invariants Métier Globaux (Lois Non-Négociables)

1. **Zéro Faux Positif Silencieux de Scraping (Moteur « 4 Verrous »)** : Le moteur de correspondance ne doit **jamais** ouvrir automatiquement un manga candidat non vérifié par ID AniList (`linkedAnilistId == manga.id`) dont le score de confiance est `< 0.92`, dont l'écart avec le 2e candidat est `< 0.08`, qui présente une divergence de marqueur suite/spin-off ou dont le nombre de chapitres contredit grossièrement une série terminée AniList. En zone ambiguë (`0.50 <= score < 0.92`), Kumo présente obligatoirement le comparateur visuel côte-à-côte (avec couvertures).
2. **Séparation Stricte Identifiant Catalogue vs Source** : L'identifiant canonique d'un manga dans toute l'application est l'entier positif `anilistMangaId` (`id > 0`). Les identifiants de sources externes (`sourceId`, `cataloguePath`, `readerPath`) sont toujours stockés en tant que liaisons par paire `(mangaId, sourceId)` et ne remplacent jamais l'identifiant canonique.
3. **Synchronisation AniList Anti-Régression Stricte** : Une synchronisation automatique de lecture ne peut **jamais** diminuer la progression distante sur AniList : `targetProgress = max(localChapterFloor, remoteProgress)`. Les chapitres sans numéro valide ou `< 1` (ex. Prologue `0`, Bonus) ne déclenchent jamais de mutation de progression AniList.
4. **Résilience Hors-Ligne des Mutations AniList** : Toute lecture complétée ou modification de statut/progression alors que l'utilisateur est authentifié mais hors-ligne est enregistrée dans `pending_sync_mutations` (SQLite/Drift) et rejouée de manière idempotente dès la reconnexion, en respectant l'invariant #3.
5. **Sécurité Réseau HTTPS & Anti-SSRF** : Toute URL de source (par défaut, personnalisée ou résolue lors du scraping) doit utiliser `https://`, interdire `userInfo`, bloquer tout hôte local/privé/loopback/link-local/CGNAT (IPv4 & IPv6) et appartenir au domaine de confiance de la source active.
6. **Intégrité Atomique des Téléchargements** : Chaque page téléchargée est écrite dans `page_<index>.part` avec `flush: true` avant d'être renommée atomiquement en `page_<index>.img`. Un chapitre n'est considéré disponible hors-ligne que lorsque `presentPages == expectedPages` et que `manifest.json` + l'enregistrement Drift sont validés.
7. **Immunité à l'Éviction & Nettoyage** : Aucune procédure automatique (quota `maxStorageLimitGB`, `autoCleanupMode`, `keepLastChapters`) ne peut supprimer un chapitre marqué `isProtected == true`. L'éviction sous quota supprime d'abord les chapitres **lus** les moins récemment consultés (LRU), puis ne touche jamais aux chapitres non lus tant que des chapitres lus éligibles existent (et protège par défaut les chapitres non lus si le quota ne peut être satisfait sans eux, en bloquant les nouveaux téléchargements avec une alerte claire).
8. **Horodatage & Unités Déterministes** : Tous les horodatages persistés en base locale sont stockés en **UTC** (entiers millisecondes epoch ou ISO-8601 UTC). Toutes les tailles de fichiers et quotas sont calculés en **entiers d'octets (`int`)** (`1 GB = 1_073_741_824 octets`) ; la conversion en Mo/Go n'a lieu qu'à l'affichage.
9. **Confidentialité & Stockage des Secrets** : Le `AnilistAccessToken` est stocké exclusivement dans `flutter_secure_storage` (Android Keystore). Il n'est jamais écrit dans `SharedPreferences`, jamais stocké dans SQLite/Drift, jamais journalisé dans les logs et immédiatement révoqué localement en cas de HTTP `401` ou déconnexion. L'URL de callback OAuth `mangaapp://callback` est immuable.
10. **Propriété Intellectuelle & Branding Propre** : Tous les assets embarqués (icône lanceur, splash screen, illustrations d'état vide) doivent être des créations originales Kumo (remplacement obligatoire de `asset/logo.png`).

---

## 4. Décomposition des Modules Fonctionnels

### Module 1 — Vitrine « Accueil », Catalogue Pro, Mangas En Cours & Suggestions 360°
- **User Stories** :
  - En tant que lecteur, je dispose d'un onglet **Accueil** immersif (style *MANGA Plus / WEBTOON*) comprenant des pilules de portée rapide (*Tout*, *En cours*, *Manga*, *Manhwa*), une bannière **Hero « À la une »**, un carrousel **Continuer la lecture en 1 clic** (ouvrant directement le lecteur au bon chapitre/page avec badge `+N nouv.`), mes rails de **Suggestions personnalisées** (*Recommandé pour toi* & *Parce que tu lis [Titre]*), un **Classement Top 10 numéroté (`#1..#10`)** et des rails dédiés aux **mangas en cours de diffusion (`RELEASING`)**, *Nouvelles séries en cours*, *Manhwa & Webtoons* et *Les mieux notés*.
  - En tant que lecteur, je dispose d'un onglet **Catalogue** dédié affichant une grille dense infinie, une recherche debounced `600 ms`, un bouton **« Surprends-moi »**, un **aperçu rapide au maintien (long-press)** et un panneau de **filtres multi-critères** (Statut *En cours / Terminé / En pause*, Format/Origine *Manga JP / Manhwa KR / Manhua CN / One-shot*, Multi-genres en français, Score min, Année et Tri).
  - En tant que lecteur, sur chaque `MangaDetailsScreen`, je découvre en bas de fiche les rails **« Si vous aimez ce titre »** (`recommendations`) et **« Œuvres liées »** (`relations` : suites, préquelles, spin-offs).
- **Règles Métier** :
  - Chaque requête GraphQL AniList récupère les champs complets incluant **`synonyms`** et `countryOfOrigin`.
  - Les titres affichés sur les cartes privilégient `manga.bestTitle` (titre international/anglais lisible tel que *Solo Leveling*) avec affichage du sous-titre Romaji sur l'en-tête de fiche.
  - Les rails de suggestions excluent strictement `100 %` des mangas déjà présents dans les favoris locaux, l'historique de lecture ou la liste AniList de l'utilisateur (`excludedMangaIds`).
  - Protection contre les réponses obsolètes par compteur de génération (`_searchGeneration`).
- **Cas Limites** :
  - Si l'historique et les favoris sont vides (premier lancement), le rail *Recommandé pour toi* bascule proprement sur les *Pépites en cours les mieux notées*.
  - En absence de connexion internet, affichage d'un écran hors-ligne dédié avec bouton *Vérifier la connexion* et raccourci direct vers l'onglet *Téléchargés* de la Bibliothèque.
  - Déduplication stricte des mangas paginés par `anilistManga.id`.

### Module 2 — Authentification & Synchronisation AniList
- **User Stories** :
  - En tant que lecteur, je connecte mon compte AniList depuis l'écran Profil via WebView sécurisée et mon profil (avatar, nom) s'affiche automatiquement.
  - En tant que lecteur connecté, je peux suivre/retirer un manga, changer son statut AniList (`CURRENT`, `PLANNING`, etc.) et voir ma progression synchronisée automatiquement à la fin de chaque chapitre, même si j'ai lu dans l'avion hors connexion.
- **Règles Métier** :
  - Flux OAuth 2.0 Implicit (`https://anilist.co/api/v2/oauth/authorize`, `response_type=token`, `state` aléatoire cryptographique de 32 octets encodés en 64 caractères hex, callback strict `mangaapp://callback`).
  - La WebView bloque toute navigation hors `https://*.anilist.co` et `mangaapp://callback`.
  - Validation systématique du `state` retourné (protection CSRF), puis vérification du token via `ViewerVerification` avant persistance dans `flutter_secure_storage`.
  - Synchronisation paginée complète (`perPage = 50`) de la `MediaList` avec mise en cache locale dans SQLite/Drift (remplaçant le JSON unique `SharedPreferences`).
  - **File de synchronisation différée** : si `updateProgress`, `setMediaListStatus` ou `unfollowManga` échoue pour cause réseau/timeout/rate-limit (HTTP 429), la mutation est enregistrée dans `pending_sync_mutations` (coalescing par `(mangaId, mutationType)` en conservant le `max(progress)`). La file est drainée automatiquement au démarrage, au retour de connectivité réseau et lors d'une synchronisation manuelle.
  - En cas de HTTP `401` (token expiré/révoqué), suppression immédiate du token local, purge du cache de session et notification claire à l'utilisateur pour se reconnecter.
- **Cas Limites** :
  - Appels concurrents sur un même `mediaId` sérialisés/protégés par `_mutatingMediaIds`.
  - Rate limit AniList (`429` ou header `X-RateLimit-Remaining: 0`) : backoff exponentiel (`5 s`, `15 s`, `45 s`) sans perte de mutation.

### Module 3 — Architecture Multi-Sources & Sécurité Réseau
- **User Stories** :
  - En tant que lecteur, je peux activer/désactiver plusieurs sources de scans compatibles, choisir ma source prioritaire et ma langue préférée (`VF` par défaut ou `VA`) au niveau global ou sur un manga précis.
  - En tant qu'utilisateur avancé, je peux personnaliser l'URL de base HTTPS d'une source (ex. changement de TLD miroir) et tester sa connectivité en un clic.
- **Règles Métier** :
  - Contrat abstrait `MangaSourceConnector` commun à toutes les sources : `sourceId`, `displayName`, `supportedLanguages`, `defaultBaseUri`, `capabilities`, `testConnection()`, `search(query, language)`, `findChapters(candidate)`.
  - **Connecteurs livrés dans le périmètre** :
    1. `anime_sama` (connecteur existant refactorisé sur le contrat commun, URL par défaut `https://anime-sama.to/`, VF & VA, URL personnalisable).
    2. Architecture pluggable prête pour l'ajout d'au moins 1 connecteur additionnel (ex. `mangadex` via l'API publique officielle HTTPS `https://api.mangadex.org` supportant nativement les langues `fr` et `en`, sans scraping HTML fragile, servant de source de secours ultra-fiable et validant le polymorphisme multi-sources).
  - **Ordre de résolution** :
    1. Association manuelle confirmée pour `(mangaId, preferredSourceId)` ;
    2. Source prioritaire active ;
    3. Bascule contrôlée (fallback) sur les autres sources activées par ordre de priorité si aucune correspondance `exact`/`high` n'est trouvée.
  - Validation `MangaSourceConfiguration.normalizeBaseUri()` obligatoire sur toute URL configurée : HTTPS strict, domaine requis, interdiction `userInfo`, `query`, `fragment`, `localhost`, `.local`, IPv4 privées/loopback/link-local/CGNAT/multicast, IPv6 ULA/link-local/loopback/IPv4-mapped privées.
- **Cas Limites** :
  - Changement d'URL de source invalide : rejet immédiat sans écraser la configuration active.
  - Incrémentation de `serviceGeneration` à chaque changement de configuration afin d'annuler/ignorer toute requête en vol de la génération précédente.

### Module 4 — Moteur de Recherche & Correspondance Intelligente « 4 Verrous » (`SmartSourceMatchingService` v3)
- **User Stories** :
  - En tant que lecteur ouvrant une fiche manga depuis AniList, je veux que Kumo trouve **à 100 % le bon manga** grâce au croisement d'identifiants AniList ↔ MangaDex et aux titres français officiels, qu'il ouvre automatiquement **la source VF ayant le dernier chapitre le plus à jour**, qu'il bascule proprement en **VA vérifiée** (avec badge visible) si aucune VF n'existe encore, et qu'il ne m'ouvre **jamais** un spin-off ou un faux positif par erreur.
  - En tant que lecteur, au moindre doute, je compare visuellement la couverture AniList aux couvertures des candidats trouvés et je peux réinitialiser en 1 tap une ancienne association erronée.
- **Règles Métier (Les 4 Verrous)** :
  - **Verrou 1 — Pont d'ID Exact (`links.al`) & Injection des Titres Français** :
    1. `MangaDexConnector` extrait `attributes.links['al']` (`linkedAnilistId`) ainsi que les titres français `altTitles['fr']` (`frenchAltTitles`).
    2. Tout candidat portant `linkedAnilistId == manga.id` reçoit `isVerifiedExternalId = true` et un score d'identité `1.0` (`MatchConfidenceTier.exact`).
    3. Les `frenchAltTitles` découverts sur MangaDex sont injectés en priorité dans les variantes de recherche envoyées à `AnimeSamaConnector`, permettant de résoudre exactement les œuvres indexées uniquement sous leur titre français sur Anime-Sama.
  - **Verrou 2 — Extraction Complète Anime-Sama & Toutes Variantes AniList** :
    1. Toutes les variantes dédupliquées de `manga.titleVariants` (sans troncature à 3) + `frenchAltTitles` sont éligibles.
    2. `AnimeSamaConnector` extrait le titre `<h3>`, les sous-titres/titres alternatifs (`.asn-search-result p` et `#titreAlter`), la miniature `img[src]` (`coverUrl`), préserve le titre principal face aux mentions d'édition (`Version Murata`, `Couleur`, `Édition Originale`) et résout les répertoires d'images via la clé réelle du chapitre (`entry.key`).
  - **Verrou 3 — Seuil Strict `0.92`, Garde Anti-Suite/Spin-off, Cohérence Chapitres, Meilleure VF Auto & Repli VA** :
    1. **Garde symétrique Suite / Spin-off** : si le titre candidat contient un marqueur de suite/spin-off (`boruto`, `ragnarok`, `shippuden`, `blue vortex`, `gaiden`, `spin off`, `side story`, `saison 2`, `part 2`, `four knights`, `:re`) absent de toutes les variantes du manga AniList (ou inversement), son score est plafonné à `0.75` (`ambiguous`).
    2. **Seuil strict** : hors `linkedAnilistId == manga.id` et égalité exacte normalisée (`score == 1.0`, `d == 0`), l'auto-sélection exige **`score >= 0.92`** ET une marge `>= 0.08` sur le 2e candidat.
    3. **Cohérence du nombre de chapitres** : pour un manga AniList `FINISHED` avec `manga.chapters >= 20`, un candidat non vérifié par ID dont le nombre de chapitres / chapitre max est `< 25 %` du total AniList est rétrogradé en `ambiguous`.
    4. **Arbitrage « Meilleure VF Auto »** : les connecteurs actifs sont évalués conjointement ; si plusieurs sources disposent d'un candidat certifié (`exact` / `high`) avec chapitres `VF`, Kumo sélectionne automatiquement **la source dont le numéro de dernier chapitre (`maxNumericChapter`) est le plus élevé** (à égalité, selon l'ordre de priorité configuré).
    5. **Repli VA Automatique Vérifié** : lorsque la langue demandée est `VF` mais qu'aucune source certifiée ne renvoie de chapitre `VF`, si un candidat certifié (prioritairement `linkedAnilistId == manga.id`) possède des chapitres en `VA`, Kumo charge automatiquement la `VA` avec `isLanguageFallback = true` et affiche le badge *« VF indisponible · Lecture en VA »*.
  - **Verrou 4 — Comparateur Visuel Côte-à-Côte & Réinitialisation** :
    1. En état `ambiguous` (`0.50 <= score < 0.92`), `SourceCandidatePickerSheet` affiche la couverture AniList de référence face aux couvertures des candidats, leur source, leur badge `ID AniList vérifié` et leur score `%`.
    2. L'utilisateur peut réinitialiser à tout moment une association enregistrée en 1 tap depuis la fiche manga.

### Module 5 — Fiche Manga & Gestion des Chapitres
- **User Stories** :
  - En tant que lecteur, je consulte couverture, bannière, synopsis dépliable, genres, score, statut, format, bouton favori local, bouton suivi AniList (avec sélection de statut), sélecteur de source/langue et liste complète des chapitres.
  - En tant que lecteur, je reprends immédiatement ma lecture au dernier chapitre/page ou je démarre au Chapitre 1, et je peux trier les chapitres (croissant/décroissant naturel), marquer comme lu/non lu ou lancer des téléchargements individuels/groupés.
- **Règles Métier** :
  - Chargement **offline-first** : les chapitres téléchargés localement s'affichent immédiatement sans attendre le réseau ; en cas d'indisponibilité réseau, un bandeau informatif précise le mode hors-ligne sans masquer les chapitres téléchargés.
  - Tri naturel strict via `ChapterSort` (gérant les décimaux `1.2 < 1.12`, les zéros initiaux et les suffixes `Part 2`).
  - **Séries longues** : champ de saut rapide par numéro de chapitre, filtres rapides (*Tous*, *Non lus*, *Téléchargés*) et téléchargement par lot intelligent (*5 prochains non lus*, *10 prochains non lus*, *Tous les non lus*, *Tous les chapitres*).
  - Actions par chapitre : ouvrir dans le lecteur, télécharger / mettre en pause / reprendre / annuler / supprimer, épingler contre l'éviction (`isProtected`), marquer comme lu ou réinitialiser la progression.

### Module 6 — Lecteur Immersif (`ReaderScreen`)
- **User Stories** :
  - En tant que lecteur, je lis confortablement en mode paginé (`RTL` japonais ou `LTR` occidental) ou en mode `Webtoon` continu avec zoom pincé, espacement configurable, ajustement d'image (`contain`, `width`, `height`, `original`) et mode immersif plein écran.
  - En tant que lecteur, ma position exacte (chapitre, page et fraction de défilement) est restaurée automatiquement à mon retour, et la fin d'un chapitre enchaîne fluidement vers le chapitre suivant tout en mettant à jour mon historique et AniList.
- **Règles Métier** :
  - Résolution d'image **local-first** : vérification prioritaire du fichier disque local (`page_<n>.img`) avant repli vers `CachedNetworkImageProvider` avec les `headers` (`User-Agent`, `Referer`) du chapitre.
  - Préchargement anticipé des **3 pages suivantes** (`currentIndex + 1..3`) avec libération propre au démontage.
  - Sauvegarde de progression avec debounce `500 ms` pendant la lecture + sauvegarde forcée synchrone sur `AppLifecycleState.inactive`, `paused`, changement de chapitre et `dispose()`.
  - Auto-complétion :
    - Mode paginé : atteinte de la dernière page (`pageIndex == pageCount`).
    - Mode Webtoon : `scrollPixels >= maxScrollExtent - 150`.
  - Lorsqu'un chapitre est complété : inscription dans `read_chapters`, mise à jour `reading_progress` (`completed = true`, `chapterProgress = 1.0`), déclenchement de `updateProgress` AniList (ou mise en file offline si hors-ligne), et évaluation du nettoyage automatique (`afterRead`).
  - HUD masqué automatiquement après `4 s` d'inactivité ou au scroll, avec tiroir liste des chapitres et feuille de réglages lecteur en direct.
  - **Adaptation automatique au format de l'œuvre** : si aucun override spécifique n'est enregistré pour ce `mangaId` (`reader_direction_manga_<id>`), le lecteur ouvre automatiquement les œuvres `countryOfOrigin ∈ {'KR', 'CN'}` (ou `format == 'MANHWA' / 'MANHUA'`) en mode **`Webtoon` vertical**, et les mangas japonais (`JP`) selon le sens paginé par défaut (`RTL`). Tout changement manuel dans le lecteur est mémorisé pour ce manga.
  - **Fin de chapitre intelligente** : lorsqu'un lecteur termine le dernier chapitre disponible d'un manga `RELEASING`, un écran de fin propose l'activation en 1 tap des alertes de sortie ainsi que des suggestions similaires.

### Module 7 — Bibliothèque Unifiée (`LibraryScreen`)
- **User Stories** :
  - En tant que lecteur, je retrouve dans une vue unique organisée en 3 onglets (*AniList*, *Favoris locaux*, *Téléchargés*) tous mes mangas, filtrables par statut AniList et recherche instantanée, triables réellement selon 8 critères et affichables en grille ou en liste.
  - En tant que lecteur, un appui long sur un manga ouvre un menu contextuel fonctionnel (ouvrir la fiche, ajouter/retirer favori, changer de source/langue, supprimer les téléchargements avec confirmation).
- **Règles Métier** :
  - Correction complète des lacunes identifiées dans l'existant :
    - Navigation directe vers `MangaDetailsScreen` depuis le menu contextuel (sans route nommée cassée).
    - Action « Supprimer les téléchargements » entièrement câblée avec dialogue de confirmation et libération disque + mise à jour Drift.
    - Implémentation réelle des 8 critères de `LibrarySortBy` (`lastRead` via `reading_progress.updatedAt`, `lastUpdated` via `max(anilist.updatedAt, local.updatedAt)`, `dateAdded` via `favorites.addedAt`, `downloadSize` via `downloaded_chapters` somme d'octets, `alphabeticalAsc/Desc`, `progress`, `score`).
  - Les compteurs de badges sur les 3 onglets reflètent toujours l'état consolidé en temps réel.

### Module 8 — Téléchargements Hors-Ligne, Persistance SQLite/Drift & Quota
- **User Stories** :
  - En tant que lecteur, je mets plusieurs chapitres en file de téléchargement, je mets en pause/reprends sans perdre les pages déjà écrites, je ferme l'application sans perdre ma file d'attente, et je contrôle l'usage Wi-Fi, le quota Go et le nettoyage automatique.
- **Règles Métier** :
  - **Migration vers SQLite / Drift** : toutes les données structurées (favoris, historique des chapitres lus, progression de lecture, lectures récentes, associations de sources, file de téléchargement, manifestes de chapitres téléchargés, cache liste AniList, file de sync différée, état de veille nouveaux chapitres) migrent depuis `SharedPreferences` JSON vers une base **SQLite / Drift** versionnée, avec **migration automatique unique sans perte de données** au premier démarrage après mise à jour. `SharedPreferences` reste uniquement pour les préférences simples ou est migré proprement dans une table `app_settings`.
  - **File persistée & reprise incrémentale** :
    - Concurrence maximale configurable (`3` chapitres simultanés par défaut).
    - À la reprise d'une tâche `paused` ou `failed`, les pages déjà validées sur disque (`page_<index>.img` existantes et non vides) sont **sautées** (reprise incrémentale).
    - Au redémarrage de l'application, les tâches précédemment `downloading`/`preparing` repassent en `pending` (ou `paused` si `downloadWifiOnly` sans Wi-Fi) et reprennent proprement.
  - **Contraintes réseau & nettoyage** :
    - `downloadWifiOnly == true` : la file attend une connexion Wi-Fi (vérifiée via connectivité Android) ; passage automatique en pause si le Wi-Fi est perdu.
    - `autoCleanupMode` : `disabled (0)`, `afterRead (1)` (immédiat), `delayed (2)` (24 h après `readAt`).
    - `keepLastChapters` (`N > 0`) : conserve toujours les `N` derniers chapitres téléchargés les plus récents d'un manga lors du nettoyage automatique.
    - `maxStorageLimitGB` (`> 0`) : applique la politique d'éviction LRU protégée (Formule 5).
    - `cleanOrphans()` au démarrage supprime les fichiers `.part` orphelins (> 24 h) et réconcilie les chapitres incomplets (`ManifestStatus.incomplete`).

### Module 9 — Vérification des Nouveaux Chapitres & Notifications Locales
- **User Stories** :
  - En tant que lecteur, Kumo vérifie périodiquement en arrière-plan (ou à la demande) si de nouveaux chapitres sont parus pour mes mangas favoris / suivis *En cours* (`CURRENT`), et m'envoie une notification Android locale groupée qui ouvre directement la fiche du manga.
- **Règles Métier** :
  - Périmètre surveillé : mangas présents dans `favorites` OU dans `anilist_media_list_cache` avec statut `CURRENT` ou `REPEATING` (avec option d'exclusion par manga).
  - Planification Android native via `WorkManager` (fréquence configurable : désactivé, toutes les `6 h`, `12 h`, `24 h` ; contrainte réseau respectant `downloadWifiOnly` et batterie non faible).
  - Détection strictement basée sur la comparaison du dernier `numericNumber` (ou nouvel ensemble de `chapterId` absents du snapshot précédent) afin d'éviter les fausses alertes en cas de réordonnancement.
  - Notifications locales Android groupées par manga (respectant la permission `POST_NOTIFICATIONS` sur Android 13+, jamais demandée de façon intrusive avant activation par l'utilisateur).
  - Limitation de cadence (politesse réseau) : maximum `1` requête de vérification par manga toutes les `2 s` avec arrêt propre si batterie critique ou perte réseau.

### Module 10 — Profil, Paramètres, Thématisation & Identité Visuelle Kumo
- **User Stories** :
  - En tant que lecteur (connecté **ou déconnecté**), je peux basculer entre le mode sombre et le mode clair, gérer mes sources de scans, configurer les téléchargements et les notifications, et consulter la version / politique de confidentialité.
- **Règles Métier** :
  - Correction obligatoire : le sélecteur de thème (Sombre / Clair) et les sections de configuration sont toujours accessibles dans `ProfileScreen`, quel que soit l'état d'authentification AniList.
  - **Identité Visuelle Kumo** : création et intégration d'un logo vectoriel/PNG original Kumo (nuage minimaliste + touche lavande `#d0bcff` sur fond nuit `#051424`) remplaçant définitivement `asset/logo.png`, régénération des icônes Android adaptatives et du splash screen natif.

### Module 11 — Verrouillage de l'Application (`AppLock`, ADR-0003)
- **User Stories** :
  - En tant que lecteur, je peux protéger Kumo pour qu'une personne utilisant mon téléphone déverrouillé ne puisse pas ouvrir ma bibliothèque, et je déverrouille d'un geste avec mon **empreinte digitale**.
  - Si l'empreinte échoue ou n'est pas disponible, je déverrouille avec le **code de mon téléphone** (PIN / schéma / mot de passe).
- **Règles Métier** :
  - **Désactivé par défaut** ; proposé **une seule fois** au premier lancement (feuille *Protéger Kumo*) si l'appareil possède un verrouillage d'écran ; modifiable à tout moment dans `ProfileScreen` (carte *Sécurité*).
  - **Activer ou désactiver** le verrou exige une authentification réussie (sauf `ERR_LOCK_UNAVAILABLE`, cf. ADR-0003 §4).
  - **Verrouillage** : à chaque lancement à froid, et au retour d'arrière-plan si la durée passée en arrière-plan est `>=` au délai `AppLockRelockDelay` (`Immédiat` = `0 s`, `1 min` par défaut, `5 min`, `15 min`).
  - Le verrou couvre **toutes** les routes (lecteur, fiche, profil…) ; l'application continue de charger en dessous mais rien n'est visible avant déverrouillage.
  - **Confidentialité** : l'aperçu de Kumo dans les applications récentes est masqué tant que le verrou est actif ; les captures d'écran restent autorisées (`FLAG_SECURE` interdit).
  - Aucun secret n'est stocké par Kumo : l'authentification est entièrement déléguée au système Android (`BiometricPrompt`).

---

## 5. Formules Mathématiques & Règles Déterministes (Testables Unitairement)

> Toutes les formules ci-dessous font foi pour le code de production et les tests unitaires (`docs/08_TESTING_STRATEGY.md`).

### Formule 1 — Score de Correspondance Intelligente (`SourceMatchResult`)

Soit un manga AniList $M$ ayant l'ensemble des titres normalisés $V(M) = \{v_1, \dots, v_k\}$ (issu de `titleEnglish`, `titleRomaji`, `synonyms`, `titleNative`), et un candidat source de titre normalisé $c$, obtenu via une requête ayant retiré $d \ge 0$ mots par rapport à la variante source (`droppedWords`).

Pour chaque paire $(c, v)$ avec $c, v \neq \emptyset$ :

1. **Égalité exacte normalisée** :
   - Si $c = v$, alors $S_{\text{pair}}(c, v) = 1.0$.
2. **Similarité Jaccard pondérée sur tokens significatifs** ($T(x)$ = ensemble des mots après retrait des mots vides courts si $|T| > 1$ : `{the, a, an, of, no, le, la, les, de, du, des, l, d}`) :
   $$J(c, v) = \frac{|T(c) \cap T(v)|}{|T(c) \cup T(v)|}$$
3. **Similarité Levenshtein normalisée** :
   $$L(c, v) = 1 - \frac{\text{levenshtein}(c, v)}{\max(|c|, |v|)}$$
4. **Score de couverture / pénalité de divergence de longueur** :
   $$R(c, v) = \frac{\min(|c|, |v|)}{\max(|c|, |v|)}$$
   $$C(c, v) = \begin{cases} R(c, v) & \text{si } c \text{ contient } v \text{ ou } v \text{ contient } c \text{ sur frontière de mot} \\ 0.5 \cdot R(c, v) \cdot J(c, v) & \text{sinon} \end{cases}$$
5. **Score brut de paire** :
   $$S_{\text{raw}}(c, v) = 0.45 \cdot J(c, v) + 0.30 \cdot L(c, v) + 0.25 \cdot C(c, v)$$
6. **Pénalité de dégradation de requête & Garde mono-mot** :
   $$S_{\text{final}}(c, M, d) = \left(\max_{v \in V(M)} S_{\text{raw}}(c, v)\right) \times 0.85^d$$
   *Garde mono-mot* : si la meilleure variante $v^*$ ne contient qu'un seul mot ($|T(v^*)| = 1$) et que $c \neq v^*$, alors $S_{\text{final}}$ est plafonné à `0.79` (empêche `"Kingdom"` d'auto-matcher `"Kingdom of Ruin"`).

**Décision de niveau de confiance « 4 Verrous » (`MatchConfidenceTier`)** (avec $S_1 \ge S_2$ les deux meilleurs scores distincts sur une même source) :
- **Pont ID Exact** : si `candidate.linkedAnilistId == M.id`, alors $S_{\text{final}} = 1.0$ et niveau = `exact`.
- **Garde Suite / Spin-off** : si le candidat porte un jeton qualificatif de suite/spin-off (`boruto`, `ragnarok`, `shippuden`, `blue vortex`, `gaiden`, `spinoff`, `sidestory`, `re`, `part 2`, `saison 2`, `four knights`) absent de $V(M)$ (ou inversement), $S_{\text{final}} = \min(S_{\text{final}}, 0.75)$.
- `exact` : `linkedAnilistId == M.id` **OU** ($S_1 = 1.0$ et $d = 0$, sans conflit suite/spin-off).
- `high` : $S_1 \ge 0.92$ **ET** $(S_1 - S_2 \ge 0.08 \text{ ou aucun } S_2)$ **ET** cohérence chapitres vérifiée.
- `ambiguous` : $(0.50 \le S_1 < 0.92)$ **OU** $(S_1 \ge 0.92 \text{ et } S_1 - S_2 < 0.08)$ **OU** candidat rétrogradé par la garde chapitres/spin-off.
- `none` : $S_1 < 0.50$.

**Arbitrage Multi-Sources VF & Repli VA** :
- Parmi les sources ayant résolu un candidat `exact` ou `high` avec chapitres non vides dans la langue préférée (`VF`), la source retenue est $\arg\max_{s} (\max_{ch \in \text{chapters}(s)} \text{numericNumber}(ch))$ (à égalité, ordre de priorité utilisateur).
- Si aucune source certifiée ne retourne de chapitres en `VF` mais qu'un candidat certifié retourne $\ge 1$ chapitre en `VA`, celui-ci est sélectionné avec `isLanguageFallback = true`.

#### Exemples Numériques Vérifiés (Cas de Tests Unitaires)
- **Cas A — Faux positif bloqué** : Manga = `"Solo Leveling"` ($v =$ `"solo leveling"`), candidat = `"Solo Bug Player"` ($c =$ `"solo bug player"`), trouvé après retrait d'1 mot ($d = 1$) :
  - $T(v) = \{\text{solo}, \text{leveling}\}$, $T(c) = \{\text{solo}, \text{bug}, \text{player}\}$ → $J = 1/4 = 0.25$.
  - $\text{levenshtein}(\text{"solo leveling"}, \text{"solo bug player"}) = 10$, $\max = 15$ → $L = 1 - 10/15 = 0.3333$.
  - Non-inclusion, $R = 13/15 = 0.8667$ → $C = 0.5 \times 0.8667 \times 0.25 = 0.1083$.
  - $S_{\text{raw}} = 0.45(0.25) + 0.30(0.3333) + 0.25(0.1083) = 0.1125 + 0.1000 + 0.0271 = 0.2396$.
  - $S_{\text{final}} = 0.2396 \times 0.85^1 = 0.2037 < 0.50$ → **`MatchConfidenceTier.none`** (**faux positif totalement éliminé !**).
- **Cas B — Synonyme AniList exact** : Manga = `"Attack on Titan"` avec synonyme AniList `"L'Attaque des Titans"`, candidat source = `"L'Attaque des Titans (VF)"` ($d = 0$) :
  - Après `normalizeTitle` : $v =$ `"l attaque des titans"`, $c =$ `"l attaque des titans"` → égalité exacte → $S_{\text{final}} = 1.0$ → **`MatchConfidenceTier.exact`**.
- **Cas C — Ambiguïté détectée** : Manga = `"One Piece"`, candidats = `"One Piece"` ($S_1 = 1.0$) vs `"One Piece Colored"` ($c$ normalisé en `"one piece"` si tag `(colored)` retiré, ou `"One Piece Party"` $S_2 = 0.72$) :
  - Entre `"One Piece"` ($1.0$) et `"One Piece Party"` ($0.72$), $S_1 = 1.0 \implies$ **`exact`** sur `"One Piece"`.
  - Si deux candidats obtiennent $S_1 = 0.84$ et $S_2 = 0.80$ (écart $0.04 < 0.08$) → **`MatchConfidenceTier.ambiguous`** (sélecteur affiché).

---

### Formule 2 — Progression AniList Anti-Régression

Soit un `MangaChapter` d'identifiant `chapterId` :
1. Extraction du nombre : `numericNumber = double.tryParse(chapterId.replaceFirst(',', '.').replaceAll(RegExp(r'[^0-9.]'), ''))`.
2. Progression locale candidate :
   $$\text{localProgress} = \begin{cases} \lfloor \text{numericNumber} \rfloor & \text{si } \text{numericNumber} \neq \text{null} \text{ et } \text{numericNumber} \ge 1 \\ \text{null} & \text{sinon} \end{cases}$$
3. Calcul anti-régression avec la progression distante `remoteProgress` ($\ge 0$) :
   $$\text{safeProgress} = \max(\text{localProgress}, \text{remoteProgress})$$
   - Si $\text{localProgress} = \text{null}$ : **aucune mutation GraphQL envoyée**.
   - Si $\text{localProgress} \le \text{remoteProgress}$ : `safeProgress = remoteProgress` (aucune diminution distante possible).

#### Exemples Numériques
- `chapterId = "12.5"`, `remoteProgress = 10` → `localProgress = 12`, `safeProgress = max(12, 10) = 12`.
- `chapterId = "0"` (Prologue), `remoteProgress = 5` → `localProgress = null` (pas de sync).
- `chapterId = "4"`, `remoteProgress = 42` (relecture d'un ancien chapitre) → `localProgress = 4`, `safeProgress = max(4, 42) = 42`.

---

### Formule 3 — Priorisation par Statut AniList

À chaque `AnilistManga`, on associe une priorité entière $p \in \{0, 1, 2, 3, 4\}$ :
- `CURRENT` → `0`, `REPEATING` → `1`, `PLANNING` → `2`, `PAUSED` → `3`, `COMPLETED` / `DROPPED` / non suivi → `4`.
- Tri stable par ordre croissant de $p$ (à priorité égale, l'ordre relatif initial est préservé).

---

### Formule 4 — Tri Naturel de Chapitres (`ChapterSort`)

Découpage de la chaîne titre/identifiant en jetons alternés numériques (`\d+`) et textuels (`\D+`).
- Deux jetons numériques sont comparés en tant qu'entiers (`2 < 10`, donc `"Chapitre 1.2" < "Chapitre 1.12"`).
- En mode `ascending`, ordre croissant ; en mode `descending`, ordre inversé (`-comparison`).

#### Exemple Vérifié
Entrée : `["Chapitre 1.12", "Chapitre 1.2", "Chapitre 10", "Chapitre 2"]`  
Sortie `ascending` : `["Chapitre 1.2", "Chapitre 1.12", "Chapitre 2", "Chapitre 10"]`.

---

### Formule 5 — Quota Hors-Ligne & Éviction LRU Protégée

Soit `limitBytes = maxStorageLimitGB * 1_073_741_824` (si `maxStorageLimitGB == 0`, aucune éviction).  
Soit `currentBytes = sum(chapter.totalSizeBytes)` sur tous les chapitres `ManifestStatus.completed`.

Si `currentBytes > limitBytes` :
1. Construire la liste des chapitres éligibles à l'éviction :
   $$\mathcal{E} = \{ c \mid \neg c.\text{isProtected} \land c.\text{isRead} \}$$
   *(Les chapitres épinglés `isProtected == true` et les chapitres non lus sont protégés par défaut.)*
2. Trier $\mathcal{E}$ par `lastAccessedAt` croissant (puis `downloadDate` croissant en cas d'égalité — politique **LRU**).
3. Supprimer les chapitres de $\mathcal{E}$ un par un (fichiers disque + métadonnées Drift) jusqu'à ce que `currentBytes <= limitBytes` ou $\mathcal{E} = \emptyset$.
4. Si après épuisement de $\mathcal{E}$, `currentBytes > limitBytes`, Kumo **ne supprime pas** les chapitres protégés ni les non lus : il met les nouveaux téléchargements en pause/blocage et émet une alerte `ErrorType.storageQuotaExceeded` invitant l'utilisateur à libérer de l'espace ou augmenter son quota.

#### Exemple Numérique
- Quota = `1 GB` (`1_073_741_824` octets).
- Stockage actuel = `1_150_000_000` octets (dépassement de `76_258_176` octets) avec 4 chapitres :
  - `Ch.1` : `50_000_000` o, lu, `isProtected = true`, `lastAccessedAt = J-10` → **Immunisé** (protégé).
  - `Ch.2` : `45_000_000` o, lu, `isProtected = false`, `lastAccessedAt = J-5` → **Candidat #1**.
  - `Ch.3` : `40_000_000` o, lu, `isProtected = false`, `lastAccessedAt = J-2` → **Candidat #2**.
  - `Ch.4` : `60_000_000` o, **non lu**, `isProtected = false`, `lastAccessedAt = J-8` → **Immunisé** (non lu).
- Éviction : suppression de `Ch.2` → reste `1_105_000_000` o (`> limitBytes`), puis suppression de `Ch.3` → reste `1_065_000_000` o (`<= limitBytes`). Arrêt. `Ch.1` et `Ch.4` sont intacts.

---

### Formule 7 — Reverrouillage au Retour d'Arrière-Plan (`AppLockPolicy`)

$$
\text{shouldLockOnResume} = \text{isEnabled} \land \text{pausedAt} \neq \varnothing \land (\text{now} - \text{pausedAt}) \ge \text{relockDelay}
$$

- `pausedAt` est enregistré uniquement sur `AppLifecycleState.paused` (jamais sur `inactive`) et ignoré pendant une authentification en cours.
- Une horloge reculée (`now < pausedAt`) verrouille par sécurité.

### Formule 6 — Progression Intra-Chapitre (`chapterProgress`)

Soit $N \ge 1$ le nombre total de pages du chapitre :
- **Mode Paginé (`RTL` / `LTR`)** pour la page courante $p \in [1, N]$ :
  $$\text{chapterProgress} = \text{clamp}\left(\frac{p}{N}, 0.0, 1.0\right)$$
- **Mode Webtoon** pour une position de défilement `pixels` et `maxScrollExtent > 0` :
  $$\text{chapterProgress} = \text{clamp}\left(\frac{\text{pixels}}{\text{maxScrollExtent}}, 0.0, 1.0\right)$$
  (Si `maxScrollExtent == 0`, `chapterProgress = 1.0`).

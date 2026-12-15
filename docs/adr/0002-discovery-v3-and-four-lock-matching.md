# ADR-0002 : Expérience v3 « Standard Mondial » (Navigation 4 Onglets, Suggestions 360°, Auto-Webtoon) & Moteur Source « 4 Verrous » Zéro Faux-Positif

- **Statut** : Accepted
- **Date** : 2026-12-15
- **Décideurs** : Utilisateur / Product Owner & Architecture Kumo
- **Documents liés** : [ADR-0001](0001-stack-and-architecture.md), [01_PRD.md](../01_PRD.md), [02_TRD_EXIGENCES_TECHNIQUES.md](../02_TRD_EXIGENCES_TECHNIQUES.md), [03_APPFLOW.md](../03_APPFLOW.md), [05_UI_UX_DESIGN.md](../05_UI_UX_DESIGN.md), [07_IMPLEMENTATION_PLAN.md](../07_IMPLEMENTATION_PLAN.md)

---

## 1. Contexte & Problèmes Identifiés

Après la livraison complète des tranches `Slice 0` à `Slice 6`, un audit UX et fonctionnel comparant Kumo aux applications officielles de référence mondiale (**MANGA Plus**, **WEBTOON**, **Piccoma**, **Shonen Jump**) ainsi que le retour terrain sur le connecteur `Anime-Sama` ont mis en évidence cinq limites majeures :

1. **Faux positifs persistants sur `Anime-Sama` lors de l'exploration élargie** :
   - Le catalogue scan d'Anime-Sama est limité à quelques centaines de séries populaires, tandis qu'AniList expose des dizaines de milliers d'œuvres. Lorsqu'un manga n'est pas présent sur Anime-Sama, la recherche floue renvoie parfois une autre œuvre partageant un mot ou préfixe qui franchissait le seuil `0.80`.
   - `MangaDexConnector` ignorait le champ officiel `attributes.links.al` (qui contient pourtant l'**identifiant AniList exact** de l'œuvre) ainsi que les titres français officiels `altTitles.fr` exploitables pour interroger Anime-Sama avec le vrai titre francisé.
   - `MangaSamaProvider` ignorait `#titreAlter`, les miniatures de couverture `.asn-search-result img`, et `SmartSourceMatchingService` limitait la recherche aux 3 premières variantes AniList.
2. **Découverte limitée sur l'accueil** : un seul écran `SearchScreen` mêlant barre de recherche et seulement 2 carrousels de 10 titres (*Tendances* et *Populaires*), sans mise en avant des **mangas en cours de diffusion (`RELEASING`)**, sans bannière *Hero À la une* ni classement *Top 10*.
3. **Zéro moteur de suggestions** : aucune recommandation personnalisée (*Pour toi*, *Parce que tu lis…*) ni section *Mangas similaires / Œuvres liées* sur la fiche manga.
4. **Filtres incomplets & titres peu lisibles** : un seul chip de genre en anglais sur la recherche, un `LibraryFilterSheet` vide en Bibliothèque, et `titleRomaji` codé en dur au lieu du titre international/français (`bestTitle`).
5. **Ergonomie perfectible sur les séries longues & les formats Webtoon** : pas de saut rapide à un chapitre ni de téléchargement par lot borné (*5 / 10 prochains non lus*), et absence de bascule automatique `Webtoon` vertical (Manhwa/Manhua `KR`/`CN`) vs `RTL` paginé (Manga `JP`).

---

## 2. Options Considérées

### Décision A — Fiabilisation de la Correspondance Multi-Sources
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option A1 (Retenue) : Moteur « 4 Verrous » (Pont ID exact `links.al` MangaDex + injection `altTitles.fr` vers Anime-Sama + extraction `#titreAlter`/miniatures + seuil `0.92` & gardes anti-spinoff/chapitres + arbitrage meilleure VF + repli VA vérifié)** | Certitude mathématique 100 % sur MangaDex (`links.al == manga.id`) ; améliore radicalement le taux de succès d'Anime-Sama grâce au titre FR officiel ; ouvre toujours la VF la plus à jour ; bascule proprement en VA vérifiée avec badge si aucune VF n'existe ; comparateur visuel avec couvertures au moindre doute. | Légère augmentation du parallélisme réseau à l'ouverture d'une fiche non encore associée (bornée et mise en cache localement). |
| **Option A2 : Augmenter uniquement le seuil textuel à `0.95` sur Anime-Sama seul** | Simple à coder. | Échoue sur tous les mangas dont Anime-Sama utilise uniquement le titre français absent des 3 premiers synonymes AniList, et n'exploite pas `links.al`. |

### Décision B — Architecture de Navigation & Découverte
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option B1 (Retenue) : Barre inférieure à 4 onglets (*Accueil*, *Catalogue*, *Bibliothèque*, *Téléchargements*)** | Sépare la vitrine éditoriale immersive (*Hero À la une*, *Pilules Tout/En cours/Manga/Manhwa*, *Reprise 1-clic*, *Suggestions Pour toi*, *Top 10*, *Séries en cours*) de l'outil *Catalogue* (grille dense infinie, recherche, filtres multi-critères FR, *Surprends-moi*). Conforme aux standards MANGA Plus / WEBTOON. | Passe de 3 à 4 destinations dans `MainScreen` (parfaitement supporté par Material 3 `NavigationBar`). |
| **Option B2 : Conserver 3 onglets avec un écran `Explorer` surchargé** | Aucun changement de barre de navigation. | La barre de recherche et les filtres écrasent la bannière Hero et réduisent l'espace visible pour les mangas. |

### Décision C — Suggestions & Mode de Lecture par Format
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **Option C1 (Retenue) : Suggestions 100 % on-device + AniList GraphQL (`recommendations` / `relations`) & Auto-détection `Webtoon` (`KR`/`CN`) vs `RTL` (`JP`) avec override par manga** | Zéro serveur tiers ; fonctionne avec ou sans compte AniList grâce à l'historique et aux favoris Drift ; confort immédiat en passant d'un Manga à un Manhwa. | Nécessite une clé de réglage par manga (`reader_direction_override:<mangaId>`) dans `app_settings` sans migration destructive de schéma. |
| **Option C2 : Service de recommandation externe** | Modèles collaboratifs lourds. | Viole l'invariant « Zéro backend propriétaire / 100 % on-device » d'ADR-0001. |

---

## 3. Décision Finale

Nous retenons **A1 + B1 + C1**, découpés en **4 tranches verticales séquentielles** dans `docs/07_IMPLEMENTATION_PLAN.md` :
- **`Slice 7`** : Moteur Source « 4 Verrous » Zéro Faux-Positif, Arbitrage Meilleure VF, Repli VA Vérifié & Comparateur Visuel avec Couvertures.
- **`Slice 8`** : Navigation 4 Onglets, Vitrine *Accueil* Standard Mondial (Pilules, Hero À la une, Top 10, Rails *En cours de diffusion*, Reprise 1-clic & Titres lisibles `bestTitle`).
- **`Slice 9`** : Onglet *Catalogue* Pro (Grille dense, Filtres multi-critères Statut/Origine/Genres FR/Tri, *Surprends-moi*, Aperçu rapide au maintien) & `LibraryFilterSheet` complet.
- **`Slice 10`** : Suggestions 360° (*Pour toi*, *Parce que tu lis…*, *Similaires & Œuvres liées*), Ergonomie Séries Longues (saut chapitre, filtres chapitres, téléchargement par lot 5/10/non-lus) & Lecteur Auto-Format + Fin de chapitre intelligente.

---

## 4. Conséquences & Compatibilité Ascendante

- **Compatibilité Base de Données (`schemaVersion = 1` préservée ou additive)** : les surcharges de sens de lecture par manga utilisent la table clé-valeur existante `app_settings` (`reader_direction_manga_<id>`), évitant toute migration destructive des 13 tables Drift existantes.
- **Sécurité Maintenue** : toutes les miniatures et pages issues d'Anime-Sama et MangaDex restent soumises à `SourceUrlGuard` (HTTPS strict + anti-SSRF) et au plafond mémoire `CachedNetworkImage(memCacheWidth: ...)`.
- **Rétrocompatibilité des Associations** : les associations confirmées par l'utilisateur restent prioritaires, mais un bouton explicite *« Réinitialiser l'association »* et le comparateur visuel à couvertures permettent de corriger en 1 tap tout lien historique erroné.

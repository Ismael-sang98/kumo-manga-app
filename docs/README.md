# Kumo — Index Central des Spécifications (`docs/`)

Ce répertoire constitue la **Source Unique de Vérité (Single Source of Truth)** pour la conception, le développement, les tests et la mise en production de l'application **Kumo** (`manga_app`). Toute implémentation ou évolution doit s'y conformer strictement conformément à [AGENTS.md](../AGENTS.md).

---

## Cartographie de la Suite Documentaire (Profil Enterprise — 14 Documents)

| # | Document | Rôle & Responsabilité |
| :-: | :--- | :--- |
| 0 | [.spec-state.json](.spec-state.json) | État machine SpecForge (`status`, phases complétées, commande `verify`). |
| 1 | [GLOSSARY.md](GLOSSARY.md) | Langage ubiquitaire DDD : correspondance termes métier FR ↔ identifiants canoniques code/DB EN, synonymes interdits et 14 énumérations. |
| 2 | [01_PRD.md](01_PRD.md) | Vision produit, personas, 10 invariants métier, 10 modules fonctionnels et 6 formules mathématiques vérifiées (dont le Moteur de Correspondance Intelligente). |
| 3 | [02_TRD_EXIGENCES_TECHNIQUES.md](02_TRD_EXIGENCES_TECHNIQUES.md) | Architecture 4 couches, sécurité OAuth/anti-SSRF, contrats AniList GraphQL & Multi-Sources (`AnimeSamaConnector`, `MangaDexConnector`), transactions ACID, file offline, WorkManager et `--dart-define`. |
| 4 | [03_APPFLOW.md](03_APPFLOW.md) | Arborescence complète des 9 écrans et modales, machines à états finis (avec transitions interdites) et diagrammes de séquence critiques. |
| 5 | [04_DATABASE_SCHEMA.md](04_DATABASE_SCHEMA.md) | Diagramme ERD Mermaid, DDL SQLite / Drift complet (13 tables WAL), dictionnaire, 9 index et migration ascendante unique `SharedPreferences -> Drift`. |
| 6 | [05_UI_UX_DESIGN.md](05_UI_UX_DESIGN.md) | Tokens visuels exacts (Dark Midnight/Lavender + Light), typographie Inter, Glassmorphism 60 FPS, composants réutilisables, améliorations ciblées par écran et logo original Kumo. |
| 7 | [06_CODING_RULES.md](06_CODING_RULES.md) | Règles d'ingénierie Flutter/Dart strictes, arborescence canonique, direction des dépendances, limite `<= 200` lignes UI, sécurité et Git. |
| 8 | [07_IMPLEMENTATION_PLAN.md](07_IMPLEMENTATION_PLAN.md) | Feuille de route séquentielle en 11 tranches verticales (`Slice 0` → `Slice 10`) avec cases `[ ]` granulaires par couche. |
| 9 | [08_TESTING_STRATEGY.md](08_TESTING_STRATEGY.md) | Pyramide de tests, zones à couverture obligatoire 100 %, factories/fixtures réutilisables et commandes CLI de vérification. |
| 10 | [09_RBAC_PERMISSIONS.md](09_RBAC_PERMISSIONS.md) | Matrice d'accès par état d'authentification / Worker, permissions Android (`POST_NOTIFICATIONS` opt-in) et isolation inter-comptes. |
| 11 | [ERROR_CATALOG.md](ERROR_CATALOG.md) | Enveloppe `AppError` et registre canonique des 31 codes d'erreur localisés FR (`ERR_*`). |
| 12 | [PROD_CONFIG.md](PROD_CONFIG.md) | Matrice d'audit pré-production & release APK Android (6 piliers : Sécurité, DB, Stockage, API, Binaire/Branding, Release/Rollback). |
| 13 | [adr/0001-stack-and-architecture.md](adr/0001-stack-and-architecture.md) | Architecture Decision Record fondateur : `Provider` + Clean Architecture, `Drift` SQLite, Multi-Sources (`Anime-Sama` + `MangaDex`), `WorkManager`. |
| 14 | [adr/0002-discovery-v3-and-four-lock-matching.md](adr/0002-discovery-v3-and-four-lock-matching.md) | ADR v3 : Navigation 4 onglets (Accueil/Catalogue/Bibliothèque/Téléchargements), Suggestions 360°, Auto-Webtoon/Manga & Moteur Source « 4 Verrous » Zéro Faux-Positif. |
| 15 | Pack Gouvernance Racine | [AGENTS.md](../AGENTS.md) · [.cursorrules](../.cursorrules) · [CLAUDE.md](../CLAUDE.md) · [.env.example](../.env.example). |

### Ressources Complémentaires
- [maquettes/STITCH_BRIEF.md](maquettes/STITCH_BRIEF.md) — Kit de prompts Google Stitch (archivé pour référence future si maquettage ultérieur souhaité).

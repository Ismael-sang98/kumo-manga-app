# Kumo (`manga_app`) — Claude Code Constitution (SpecForge Mirror)

Ce projet suit la méthodologie **SpecForge (Spec-Driven AI Development)**. Avant toute action sur le code source, lisez intégralement [`AGENTS.md`](AGENTS.md) et [`docs/README.md`](docs/README.md).

## Règles Impératives
- **Source Unique de Vérité** : Toute implémentation respecte strictement `docs/GLOSSARY.md`, `docs/01_PRD.md`, `docs/02_TRD_EXIGENCES_TECHNIQUES.md`, `docs/03_APPFLOW.md`, `docs/04_DATABASE_SCHEMA.md`, `docs/05_UI_UX_DESIGN.md`, `docs/06_CODING_RULES.md`, `docs/07_IMPLEMENTATION_PLAN.md`, `docs/08_TESTING_STRATEGY.md`, `docs/09_RBAC_PERMISSIONS.md`, `docs/ERROR_CATALOG.md`, `docs/PROD_CONFIG.md` et `docs/adr/0001-stack-and-architecture.md`.
- **Exécution Séquentielle** : Implémenter les tranches verticales dans l'ordre exact (`Slice 0` → `Slice 6`) de `docs/07_IMPLEMENTATION_PLAN.md` selon le protocole 6 étapes défini dans `AGENTS.md`. Pour toute évolution de besoin ou d'architecture, mettre à jour les specs + créer un ADR dans `docs/adr/` avant de modifier le code.
- **Sécurité & Invariants** : Typage Dart strict (zéro `dynamic` injustifié), validation HTTPS + anti-SSRF sur toutes les sources/CDN, callback OAuth `mangaapp://callback` immuable, token AniList exclusivement dans `flutter_secure_storage`, transactions ACID Drift, zéro auto-sélection de scraping sous `0.80` (ou écart `< 0.08`), anti-régression AniList `max(local, remote)`, immunité `isProtected` et chapitres non lus lors de l'éviction LRU.
- **Modularité & Plateforme** : Couches `UI -> Providers -> Domain Services -> Data Repositories/Sources`, widgets `<= 200` lignes, `RepaintBoundary` autour de `BackdropFilter`, isolation `_io.dart` / `_stub.dart` préservée.
- **Porte `verify` Obligatoire** :
  ```bash
  dart format --output=none --set-exit-if-changed lib test \
    && flutter analyze --fatal-infos --fatal-warnings \
    && flutter test
  ```
- **Clôture** : Terminer chaque tranche par un bilan structuré **Fait / Restant / Progression Globale** en français.

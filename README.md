<div align="center">
  <img src="asset/logo.png" width="150" alt="Kumo Logo">
  <h1>Kumo ☁️</h1>
</div>

**Kumo** est une application moderne et épurée de lecture de mangas développée en Flutter. Conçue pour offrir la meilleure expérience utilisateur possible, elle se distingue par une interface native haut de gamme intégrant du "Glassmorphism", et une synchronisation parfaite avec **AniList**.

<div align="center">
  <img src="asset/screen.jpg" width="300" alt="Kumo Screenshot">
</div>

## ✨ Fonctionnalités Principales

- **📖 Lecteur Immersif :** Support complet de la lecture de mangas classiques (paginés) et des Webtoons (défilement vertical infini) avec un HUD discret et élégant.
- **☁️ Synchronisation AniList :** Connectez-vous avec votre compte AniList pour synchroniser automatiquement vos favoris et votre progression de lecture dans le cloud.
- **📶 Mode Hors-Ligne (Offline) :** Téléchargez vos chapitres favoris à l'avance et profitez de votre bibliothèque sans aucune connexion internet. 
- **🎨 Design "Premium" :** Interface utilisateur riche et moderne inspirée des systèmes natifs (Glassmorphism, animations fluides, micro-interactions tactiles).
- **🔋 Optimisation des Performances :** Rendu asynchrone (RepaintBoundary) des effets complexes et optimisation stricte de la mémoire allouée aux images pour garantir les 60 FPS même sur des appareils d'entrée de gamme.

<br>
<div align="center">
  <a href="https://github.com/Ismael-sang98/kumo-manga-app/releases/latest">
    <img src="https://img.shields.io/badge/Télécharger_l'APK-Dernière_Version-0078D7?style=for-the-badge&logo=android&logoColor=white" alt="Télécharger l'APK">
  </a>
</div>
<br>

## 🛠️ Stack Technique

- **Framework :** [Flutter](https://flutter.dev/) (Dart)
- **Gestion d'état :** `provider`
- **Base de données / Persistance locale :** SQLite (via `drift` si applicable) & `shared_preferences`
- **Réseau & Parsing :** `http` & `html` (web scraping natif)
- **UI/UX :** `google_fonts` (Typographie Inter), `cached_network_image`, Glassmorphism.

## 🚀 Installation & Build

Pour compiler et tester ce projet localement :

1. Assurez-vous d'avoir installé [Flutter](https://docs.flutter.dev/get-started/install).
2. Clonez le dépôt et naviguez dans le dossier du projet :
   ```bash
   git clone https://github.com/Ismael-sang98/kumo-manga-app.git
   cd kumo-manga-app
   ```
3. Installez les dépendances :
   ```bash
   flutter pub get
   ```
4. Exécutez l'application (sur un émulateur ou appareil physique) :
   ```bash
   flutter run
   ```

### 📱 Générer l'APK pour Android

Pour créer un fichier d'installation APK compressé et optimisé :
```bash
flutter build apk --release
```
Le fichier sera disponible sous : `build/app/outputs/flutter-apk/app-release.apk`.

## 🤝 Contribution

Si vous souhaitez contribuer ou améliorer Kumo :
1. "Forkez" le dépôt.
2. Créez votre branche (`git checkout -b feature/NouvelleFonctionnalite`).
3. Validez vos changements (`git commit -m "Ajout d'une fonctionnalité"`).
4. Poussez sur la branche (`git push origin feature/NouvelleFonctionnalite`).
5. Ouvrez une Pull Request.

---
*Kumo (nuage en Japonais) a été conçu avec la volonté d'offrir une lecture légère et fluide à l'image d'un nuage.*

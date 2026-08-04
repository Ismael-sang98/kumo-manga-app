# Kumo

Kumo est une application Flutter de découverte et de lecture de mangas. Elle
utilise AniList pour les métadonnées et la synchronisation de progression, avec
une bibliothèque locale et un mode de lecture page par page ou webtoon.

## Fonctionnalités

- Tendances, mangas populaires, recherche et filtres par genre via AniList.
- Favoris, historique de lecture et reprise du dernier chapitre.
- Lecteur horizontal droite-vers-gauche et lecteur vertical webtoon.
- Téléchargements hors ligne atomiques avec progression et nettoyage en cas
  d'échec.
- Catalogue local des mangas téléchargés, restauré après redémarrage sans
  dépendre de la source réseau.
- Synchronisation AniList sans régression de la progression distante.
- Suivi AniList avec statuts, restauration locale et priorité des lectures
  actives dans le catalogue.
- Thèmes clair et sombre.
- Migration des anciennes préférences, historiques et téléchargements.
- Source de lecture HTTPS configurable sans nouvelle compilation.

## Plateformes

| Plateforme | Catalogue | Lecture | Hors ligne | OAuth AniList |
|---|---:|---:|---:|---:|
| Android | Oui | Oui | Oui | Oui |
| iOS | Oui | Oui | Oui | Oui |
| macOS | Oui | Oui | Oui | Oui |
| Windows/Linux | Oui | Oui | Oui | Non |
| Web | Oui | Non | Non | Non |

La lecture Web est volontairement désactivée : la source externe n'offre pas
de contrat CORS stable et le stockage de fichiers natif n'existe pas dans le
navigateur.

## Prérequis

- Flutter 3.44.2 ou version compatible avec Dart 3.12.2.
- Android Studio/Xcode selon les plateformes ciblées.
- Le client OAuth AniList de Kumo configuré avec `mangaapp://callback`.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Connexion AniList

L'utilisateur ouvre l'écran Profil, appuie sur **Se connecter avec AniList**, puis
autorise Kumo avec son propre compte. Il n'a aucun identifiant développeur à
saisir : le Client ID public de Kumo est intégré à l'application.

Le Client ID est une information publique. Le token d'accès est enregistré
dans Keychain/Keystore par `flutter_secure_storage`, jamais dans les
préférences ordinaires. Le callback est validé par schéma, hôte et paramètre
`state`. Conformément au flux implicite AniList, la Redirect URL est lue depuis
la configuration du client et n'est pas envoyée comme paramètre d'autorisation.

Le Client ID par défaut est défini dans `lib/config/app_config.dart`. Le
mainteneur peut utiliser un autre client au moment du build sans modifier le
code :

```bash
flutter build apk --dart-define=ANILIST_CLIENT_ID=12345
```

Le client AniList correspondant doit avoir exactement `mangaapp://callback`
comme Redirect URL. Aucun Client Secret ne doit être ajouté à l'application.

## Source manga

L’adresse de la source de lecture se configure dans **Profil et paramètres >
Source manga**. Kumo valide et normalise l’URL, permet de tester la structure du
site, puis applique immédiatement le changement. La valeur est conservée dans
`SharedPreferences` sous la clé `manga_source_base_url_v1`. En l’absence de
préférence valide, `https://anime-sama.to/` est utilisée.

La source doit être une URL HTTPS publique sans identifiants, paramètres ni
fragment. Le client HTTP de lecture est distinct du client AniList et ne reçoit
aucun token ou cookie AniList.

## Builds

```bash
flutter build apk --debug
flutter build web
flutter build macos
```

La configuration Android ne signe plus les releases avec la clé debug. Avant
publication, créez un keystore privé et configurez la signature release sans
ajouter les secrets au dépôt.

L'identifiant applicatif par défaut est `com.ismaelsanogo.kumo`. Il doit être
confirmé avant la première publication, car les stores ne permettent pas de le
changer ensuite.

## Architecture

```text
lib/
├── models/       Modèles AniList
├── providers/    État applicatif et accès AniList
├── screens/      Écrans Flutter
├── services/     Stockage sécurisé et implémentations par plateforme
└── manga_sama_provider.dart  Adaptateur de la source de lecture
```

Les clients HTTP et le stockage du token sont injectables afin de permettre des
tests sans réseau. Les tests couvrent le parsing des modèles, l'ordre et la
numérotation des chapitres, le cache de pagination et le démarrage de
l'application.

## Données et responsabilité

Les favoris, l'historique et les liens manuels restent sur l'appareil. Le token
AniList est stocké de manière sécurisée. Les métadonnées des chapitres
téléchargés et leurs pages sont conservées localement afin de permettre leur
lecture après redémarrage. Les chapitres non téléchargés, les recherches et les
couvertures non présentes dans le cache nécessitent toujours une connexion.

L'adaptateur de lecture dépend d'une structure HTML et d'endpoints externes non
contractuels. Avant toute distribution publique, vérifiez les conditions
d'utilisation, les droits de diffusion du contenu, la politique de
confidentialité et les exigences des stores. Une source sous licence doit être
privilégiée pour un produit commercial.

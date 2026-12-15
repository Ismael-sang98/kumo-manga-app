# ADR-0003 : Verrouillage de l'Application (`AppLock`) par Empreinte Digitale & Code du Téléphone

- **Statut** : Accepted
- **Date** : 2026-12-15
- **Décideurs** : Utilisateur / Product Owner & Architecture Kumo
- **Documents liés** : [ADR-0001](0001-stack-and-architecture.md), [01_PRD.md](../01_PRD.md), [02_TRD_EXIGENCES_TECHNIQUES.md](../02_TRD_EXIGENCES_TECHNIQUES.md), [03_APPFLOW.md](../03_APPFLOW.md), [04_DATABASE_SCHEMA.md](../04_DATABASE_SCHEMA.md), [05_UI_UX_DESIGN.md](../05_UI_UX_DESIGN.md), [07_IMPLEMENTATION_PLAN.md](../07_IMPLEMENTATION_PLAN.md), [ERROR_CATALOG.md](../ERROR_CATALOG.md)

---

## 1. Contexte

Kumo conserve sur l'appareil une bibliothèque personnelle (favoris, historique de lecture, téléchargements, compte AniList). L'utilisateur souhaite pouvoir **empêcher l'accès à l'application** à toute personne qui emprunte son téléphone déverrouillé, en la déverrouillant d'un geste par **empreinte digitale**.

Contraintes existantes :
- Application Android native Flutter, aucune infrastructure serveur (ADR-0001) : l'authentification ne peut être que **locale à l'appareil**.
- Le token AniList reste exclusivement dans `flutter_secure_storage` ; le verrou ne doit introduire **aucun nouveau secret** à protéger.
- L'isolation plateforme `_io.dart` / `_stub.dart` (build Web de démonstration) doit être préservée.
- L'ouverture animée (`KumoLaunchSequence`) prend déjà le relais du splash natif : le verrou doit s'y raccorder sans flash du contenu.

---

## 2. Options Considérées

### Décision A — Mécanisme d'authentification
| Option | Avantages | Inconvénients |
| :--- | :--- | :--- |
| **A1 (Retenue) : `local_auth` (BiometricPrompt Android) avec repli sur le code du téléphone (PIN / schéma / mot de passe)** | Standard Android, dialogue système de confiance ; aucun secret stocké par Kumo ; impossible d'être bloqué hors de l'app tant que l'appareil a un verrouillage d'écran. | Exige `FlutterFragmentActivity`, la permission `USE_BIOMETRIC` et un `LaunchTheme` AppCompat. |
| A2 : PIN propre à Kumo (haché dans `flutter_secure_storage`) | Fonctionne sans verrouillage d'écran système. | Nouveau secret, risque d'oubli, écran de saisie et anti-bruteforce à maintenir. |
| A3 : Biométrie seule | Le plus simple. | Blocage définitif si le capteur échoue ou si l'empreinte est réenregistrée. |

### Décision B — Moment du verrouillage
| Option | Retenue |
| :--- | :---: |
| **B1 : À chaque lancement + au retour d'arrière-plan après un délai réglable (`Immédiat`, `1 min`, `5 min`, `15 min` ; défaut `1 min`)** | ✅ |
| B2 : Au lancement seulement | ❌ |
| B3 : Dès chaque passage en arrière-plan | ❌ (couvert par le délai `Immédiat`) |

### Décision C — Confidentialité de l'aperçu
| Option | Retenue |
| :--- | :---: |
| **C1 : Masquer l'aperçu dans les applications récentes uniquement ; captures d'écran autorisées** | ✅ |
| C2 : `FLAG_SECURE` (aperçu masqué + captures bloquées) | ❌ (gêne le partage de pages et l'enregistrement d'écran) |
| C3 : Aucun masquage | ❌ |

### Décision D — Activation
| Option | Retenue |
| :--- | :---: |
| **D1 : Proposé une seule fois au premier lancement (feuille « Protéger Kumo »), modifiable ensuite dans `ProfileScreen` (carte *Sécurité*) ; désactivé par défaut** | ✅ |
| D2 : Uniquement dans le Profil | ❌ |

---

## 3. Décision

1. **`BiometricAuthAdapter`** (couche Data, isolée `_io.dart` / `_stub.dart`) encapsule `local_auth` :
   - `isAvailable()` : vrai si l'appareil possède un verrouillage d'écran ou une biométrie enrôlée (`isDeviceSupported()`).
   - `authenticate(reason)` → `AppLockAuthResult` ∈ `{success, canceled, failed, unavailable, lockedOut}` ; appel avec `biometricOnly: false` (repli code du téléphone) et `persistAcrossBackgrounding: true`.
   - L'implémentation `_stub` (Web) renvoie toujours `unavailable`.
2. **`AppLockPolicy`** (couche Domain, pure et testable) : décide si l'application doit être verrouillée au retour (`shouldLockOnResume`) à partir de `isEnabled`, de l'instant de passage en arrière-plan (`pausedAt`), de l'instant courant et de `AppLockRelockDelay`.
3. **`AppLockController`** (couche Provider, `ChangeNotifier` + `WidgetsBindingObserver`) :
   - état `AppLockState` ∈ `{unlocked, locked, authenticating}` ; verrouillé au démarrage si `isEnabled` ;
   - mémorise `pausedAt` sur `AppLifecycleState.paused` (jamais sur `inactive`, que le dialogue biométrique lui-même déclenche) et ignore le cycle de vie pendant `authenticating` ;
   - `enable()` / `disable()` exigent une authentification réussie ; `setRelockDelay()` ; `markOnboardingPromptShown()`.
4. **Persistance** : clés `app_settings` écrites par `AppLockController` (même mécanisme que `SettingsProvider` : `SharedPreferences` + miroir `SettingsRepository`) — `app_lock_enabled` (`'false'`), `app_lock_relock_delay_seconds` (`'60'`), `app_lock_prompt_shown` (`'false'`). Aucun secret.
5. **UI** :
   - `AppLockGate` enveloppe tout le `Navigator` via `MaterialApp.builder` : couvre chaque route (lecteur, fiche…) ; l'arbre applicatif reste monté (chargements conservés) sous un écran opaque.
   - `AppLockScreen` reprend exactement le nuage centré du splash natif (même fond `#051424`) : continuité visuelle splash → verrou → Accueil. Le dialogue système est déclenché automatiquement à l'affichage, puis via le bouton *Déverrouiller*.
   - `AppLockPromptSheet` : proposée une seule fois après l'ouverture si l'appareil est compatible et que le verrou est désactivé.
   - `SecuritySettingsCard` dans `ProfileScreen` : interrupteur + délai de reverrouillage.
6. **Aperçu des récentes** : canal `kumo/privacy` → `Activity.setRecentsScreenshotEnabled(false)` (Android 13 / API 33+) tant que le verrou est actif ; sur les versions antérieures, `AppLockGate` affiche le voile de confidentialité dès `AppLifecycleState.inactive`. `FLAG_SECURE` n'est **pas** utilisé.

---

## 4. Conséquences & Compatibilité

- **Android** : `MainActivity` passe de `FlutterActivity` à `FlutterFragmentActivity` ; ajout de `android.permission.USE_BIOMETRIC` ; `LaunchTheme` / `NormalTheme` (jour et nuit) héritent de `Theme.AppCompat.*.NoActionBar` (prévention du crash Android ≤ 8). Le splash natif (`launch_background`) est inchangé.
- **Dépendance** : `local_auth: ^3.0.3` ajoutée à la matrice technologique (`02_TRD`).
- **Rétrocompatibilité** : clés absentes = verrou désactivé ; aucun impact pour les installations existantes en dehors de la feuille de proposition affichée une fois.
- **Sécurité** : le verrou est une barrière d'accès à l'interface, pas un chiffrement des données au repos (hors périmètre, cf. `01_PRD` §1.3). Si l'appareil perd tout verrouillage d'écran alors que le verrou est actif, `AppLockScreen` affiche l'erreur `ERR_LOCK_UNAVAILABLE` et propose *Désactiver le verrouillage* sans authentification : c'est sûr, car supprimer le verrouillage d'écran Android exige déjà le code de l'appareil. Aucun contournement silencieux n'est possible tant qu'un verrouillage système existe.
- **Tests** : `AppLockPolicy` (100 %), `AppLockController` (adaptateurs factices), widgets `AppLockGate` / `AppLockScreen` / feuille / carte.

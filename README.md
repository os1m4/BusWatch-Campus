# BusWatch Campus

Application collaborative de suivi des bus universitaires — Projet ILCS S3  
**Développement Mobile** — École Supérieure de Technologie

## Équipe

| Étudiant | Rôle |
|----------|------|
| **Yassir** | Interface utilisateur et navigation (Home, recherche, derniers signalements) |
| **Marouane** | Gestion des lignes et calcul ETA |
| **Taha** | Système de signalement (formulaire, états, affluence, anti-spam 2 min) |
| **Oussama** | Base de données SQLite + Firebase |

## Fonctionnalités

- Écran d'accueil avec liste des lignes + barre de recherche
- Derniers signalements synchronisés via Firestore et SQLite
- Écran détail de ligne avec position du bus et **ETA**
- Formulaire de signalement rapide :
  - Sélection ligne + arrêt
  - États : PASSAGE, COMPLET, RETARD, PANNE
  - Affluence 1–3
  - **Anti-spam** : blocage de 2 minutes sur la même ligne
- Base locale SQLite avec 4 lignes et 5 arrêts chacune

## Configuration et lancement (Android)

Prérequis : Flutter, Android SDK, Node.js, compte Firebase.
Le ZIP source ne contient pas le dossier Android ni les paramètres propres au projet Firebase.
Depuis la racine :

```cmd
flutter create --platforms=android .
flutter pub get
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Sélectionner le projet Firebase partagé et Android. Activer Email/Password dans Authentication,
créer Firestore en mode production et publier le contenu de `firestore.rules` dans la console.
Vérifier que le fichier `lib/firebase_options.dart` a été généré. Si nécessaire ajouter
`%LOCALAPPDATA%\Pub\Cache\bin` au PATH Windows. Vérifier la permission INTERNET dans
`android/app/src/main/AndroidManifest.xml` (enfant de manifest, hors application).

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

```cmd
flutter analyze
flutter run
flutter build apk --release
```

APK : `build/app/outputs/flutter-apk/app-release.apk`.

## Architecture

- `lib/models` : modèles partagés.
- `lib/data` : SQLite, données initiales et repository.
- `lib/services` : ETA, Authentication, Firestore.
- `lib/screens` et `lib/widgets` : interfaces.
- `firestore.rules` : contrôle des accès et validation des signalements.

Packages : sqflite, path, intl, firebase_core, firebase_auth, cloud_firestore.

## Validation avant remise

Tester inscription, connexion, déconnexion, recherche par arrêt, ETA, publication et réception
sur deux appareils, puis blocage d'un second signalement sur la même ligne pendant deux minutes.
Le contrôle anti-spam est effectué dans le repository local, pas garanti côté serveur ni entre
publications simultanées. Les règles Firestore limitent les écritures aux utilisateurs authentifiés.
Cette intégration source n'a pas été compilée dans l'environnement de préparation.
Ne pas publier de clés privées ni de comptes de test. Conserver les contributions réelles dans Git.

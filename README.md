# 🚌 BusWatch Campus

### Application collaborative de suivi des bus universitaires

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

---

## 📌 Présentation du projet

**BusWatch Campus** est une application mobile collaborative permettant aux étudiants de suivre les bus universitaires et de partager des informations sur leur état en temps réel.

L'application facilite les déplacements universitaires grâce aux signalements des utilisateurs, à la consultation des lignes de bus et à l'estimation du temps d'arrivée.

Ce projet est réalisé dans le cadre du module Développement Mobile.

| Information | Description |
|---|---|
| Établissement | École Supérieure de Technologie de Nador |
| Université | Université Mohammed Premier |
| Filière | Ingénierie Logicielle et Cybersécurité (ILCS) |
| Semestre | S3 |
| Module | Développement Mobile |
| Année universitaire | 2026-2027 |
| Plateforme | Android |
| Type de projet | Projet académique collaboratif |

---

## 🎯 Objectifs

- Faciliter les déplacements des étudiants.
- Réduire le temps d'attente aux arrêts de bus.
- Partager les informations en temps réel.
- Estimer le temps d'arrivée des bus.
- Assurer la sécurité des données.
- Mettre en pratique le développement mobile collaboratif.

---

## ✨ Fonctionnalités

### Authentification

- Création d'un compte utilisateur.
- Connexion avec email et mot de passe.
- Déconnexion sécurisée.
- Contrôle de l'accès à l'application.

### Consultation des lignes

- Affichage des quatre lignes de bus.
- Consultation des vingt arrêts.
- Recherche par ligne ou par arrêt.
- Consultation des détails d'une ligne.
- Estimation du temps d'arrivée (ETA).

### Signalements collaboratifs

Les utilisateurs peuvent signaler l'état d'un bus :

| État | Description |
|---|---|
| 🟢 PASSAGE | Le bus est passé à un arrêt |
| 🔴 COMPLET | Le bus est plein |
| 🟠 RETARD | Le bus est en retard |
| ⚠️ PANNE | Le bus est en panne |

Chaque signalement contient :

- La ligne de bus.
- L'arrêt concerné.
- L'état du bus.
- Le niveau d'affluence de 1 à 3.
- La date et l'heure.
- L'identifiant de l'utilisateur.

### Synchronisation des données

- Stockage local avec SQLite.
- Stockage distant avec Cloud Firestore.
- Réception des signalements en temps réel.
- Synchronisation automatique des signalements vers SQLite.
- Consultation locale des données déjà enregistrées.

---

## 🛠️ Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'application mobile |
| Dart | Langage de programmation |
| SQLite | Base de données locale |
| Firebase Authentication | Gestion des comptes utilisateurs |
| Cloud Firestore | Base de données distante |
| Firebase Security Rules | Protection des données |
| Android Studio | Développement et tests |
| Git | Gestion des versions |
| GitHub | Collaboration et partage du code |

### Dépendances principales

- `sqflite`
- `path`
- `intl`
- `firebase_core`
- `firebase_auth`
- `cloud_firestore`

---

## 🏗️ Architecture de l'application

L'application utilise une architecture organisée en plusieurs parties afin de séparer l'interface, la logique métier et la gestion des données.

```text
Interface utilisateur
         |
         v
   BusRepository
      /      \
     v        v
  SQLite    Firebase
   Local     Cloud
```

### Structure du projet

```text
BusWatch-Campus/
|
|-- android/
|
|-- lib/
|   |-- data/
|   |   |-- db_helper.dart
|   |   |-- demo_seeder.dart
|   |   |-- bus_repository.dart
|   |
|   |-- models/
|   |-- screens/
|   |-- widgets/
|   |
|   |-- services/
|   |   |-- auth_service.dart
|   |   |-- firestore_service.dart
|   |
|   |-- firebase_options.dart
|   |-- main.dart
|
|-- firestore.rules
|-- pubspec.yaml
|-- README.md
```

### Rôle des principaux fichiers

| Fichier | Rôle |
|---|---|
| `main.dart` | Initialisation et lancement de l'application |
| `db_helper.dart` | Création de la base SQLite |
| `demo_seeder.dart` | Insertion des données initiales |
| `bus_repository.dart` | Gestion et synchronisation des données |
| `auth_service.dart` | Authentification des utilisateurs |
| `firestore_service.dart` | Communication avec Firestore |
| `firebase_options.dart` | Configuration Firebase |
| `firestore.rules` | Règles de sécurité |
| `pubspec.yaml` | Gestion des dépendances |

---

## 🗄️ Base de données

### SQLite

La base de données locale contient trois tables principales :

| Table | Description |
|---|---|
| `bus_lines` | Informations des lignes de bus |
| `bus_stops` | Informations des arrêts |
| `reports` | Signalements des utilisateurs |

La base est initialisée avec :

- 4 lignes de bus.
- 20 arrêts.
- 5 arrêts par ligne.

### Cloud Firestore

Cloud Firestore permet de centraliser les signalements et de les partager entre les utilisateurs de l'application.

Les signalements sont enregistrés dans la collection `reports`.

---

## 🔄 Fonctionnement de la synchronisation

```text
Utilisateur A
      |
      v
Nouveau signalement
      |
      v
Cloud Firestore
      |
      v
Synchronisation en temps réel
      |
      v
SQLite - Utilisateur B
      |
      v
Affichage du signalement
```

Lorsqu'un utilisateur publie un signalement, celui-ci est enregistré dans Firestore et SQLite.

Les autres appareils connectés récupèrent automatiquement les signalements grâce à Firestore.

---

## 🔐 Sécurité

La sécurité constitue une partie importante du projet.

### Authentification

- Utilisation de Firebase Authentication.
- Identification unique des utilisateurs avec UID.
- Accès réservé aux utilisateurs authentifiés.

### Protection des données

- Vérification de l'identité de l'auteur du signalement.
- Validation des lignes et des arrêts.
- Validation des états et des niveaux d'affluence.
- Interdiction de modifier ou supprimer les signalements via les règles Firestore.
- Utilisation de requêtes SQLite paramétrées.

### Système anti-spam

L'application vérifie si un signalement récent existe sur la même ligne.

Un délai de deux minutes est appliqué côté application avant d'autoriser un nouveau signalement sur cette ligne.

---

## 👥 Équipe du projet

Le projet est réalisé par une équipe de quatre étudiants.

| Membre | Responsabilités |
|---|---|
| **Yassir** | Interface utilisateur, navigation, accueil et recherche |
| **Marouane** | Gestion des lignes, des arrêts et calcul ETA |
| **Taha** | Formulaire de signalement, états et affluence |
| **Oussama Bouazzaoui** | SQLite, Firebase Authentication, Firestore, synchronisation et sécurité |

### Organisation GitHub

| Branche | Responsable |
|---|---|
| `main` | Version principale du projet |
| `feature/ui-navigation` | Yassir |
| `feature/lines-eta` | Marouane |
| `feature/reports` | Taha |
| `feature/firebase-sqlite` | Oussama |

Les branches permettent d'organiser le travail par fonctionnalité et de faciliter la collaboration entre les membres.

---

## 🚀 Installation et lancement

### Prérequis

- Flutter SDK.
- Android Studio.
- Android SDK.
- Git.
- Un émulateur Android ou un téléphone Android.
- Une connexion Internet pour les fonctionnalités Firebase.

Firebase est déjà configuré dans le projet.

### 1. Cloner le repository

```bash
git clone https://github.com/os1m4/BusWatch-Campus.git
```

### 2. Accéder au projet

```bash
cd BusWatch-Campus
```

### 3. Installer les dépendances

```bash
flutter pub get
```

### 4. Vérifier l'environnement

```bash
flutter doctor
```

### 5. Lancer l'application

```bash
flutter run
```

---

## 📦 Génération de l'APK

Pour générer la version Release de l'application :

```bash
flutter build apk --release
```

Le fichier APK généré est disponible dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 Tests et validation

Les principaux scénarios de test du projet sont :

- Inscription d'un utilisateur.
- Connexion et déconnexion.
- Affichage des lignes et des arrêts.
- Recherche d'une ligne.
- Calcul du temps d'arrivée.
- Publication d'un signalement.
- Réception des signalements sur plusieurs appareils.
- Synchronisation entre Firestore et SQLite.
- Vérification du système anti-spam.
- Contrôle des accès aux données.

---

## 📈 Limites et perspectives

### Limites actuelles

- Les lignes et les arrêts utilisent des données de démonstration.
- Le suivi repose sur les signalements collaboratifs.
- L'ETA est une estimation et non une position GPS réelle.
- Le système anti-spam est appliqué côté application et non garanti côté serveur.
- La synchronisation distante nécessite une connexion Internet.

### Améliorations futures

- Intégration du GPS en temps réel.
- Affichage des bus sur une carte interactive.
- Notifications de passage et de retard.
- Renforcement du système anti-spam côté serveur.
- Tableau de bord d'administration.
- Ajout de nouvelles lignes universitaires.

---

## 🎓 Conclusion

BusWatch Campus propose une solution mobile collaborative pour améliorer les déplacements universitaires.

Le projet combine le développement mobile, les bases de données locales et distantes, la synchronisation en temps réel et la sécurité des applications.

Il permet également de mettre en pratique le travail en équipe et la gestion de projet avec Git et GitHub.

---

**BusWatch Campus — ILCS S3**

École Supérieure de Technologie de Nador  
Université Mohammed Premier  
Année universitaire 2026-2027

**Développé par Yassir, Marouane, Taha et Oussama.**

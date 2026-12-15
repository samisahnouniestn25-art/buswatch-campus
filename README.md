# BusWatch Campus 🚌

**Application mobile de suivi des bus universitaires – EST Nador**

## 1. Présentation du projet

BusWatch Campus est une application mobile développée avec Flutter dans le cadre d'un projet académique à l'École Supérieure de Technologie de Nador (EST Nador).

L'application permet aux étudiants de consulter les lignes de bus universitaires, de visualiser les arrêts dans leur ordre de passage et de partager des informations sur l'état du bus.

## 2. Problématique

Les étudiants rencontrent parfois des difficultés pour obtenir des informations sur le passage des bus, leur état et leur niveau de remplissage.

BusWatch Campus propose une solution mobile simple permettant de centraliser ces informations et de faciliter leur partage entre étudiants.

## 3. Objectifs

- Consulter les lignes de bus disponibles.
- Visualiser les arrêts de chaque ligne.
- Consulter les derniers signalements.
- Signaler l'état actuel du bus.
- Indiquer le niveau d'affluence.
- Limiter les signalements répétitifs grâce à un mécanisme anti-spam.

## 4. Fonctionnalités principales

- **Accueil :** affichage des lignes, recherche et derniers signalements.
- **Détails d'une ligne :** affichage des arrêts dans l'ordre et estimation théorique du temps restant.
- **Signalement :** sélection d'un arrêt, état du bus et niveau d'affluence.
- **Anti-spam :** délai de deux minutes entre deux signalements sur une même ligne.
- **Base de données locale :** stockage des lignes, arrêts et signalements avec SQLite.

## 5. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement mobile |
| Dart | Langage de programmation |
| SQLite | Base de données locale |
| sqflite | Accès à SQLite |
| Android Studio | Émulateur et environnement Android |
| Git & GitHub | Gestion de versions |

## 6. Architecture du projet

```text
lib/
├── data/
│   ├── db_helper.dart
│   └── demo_seeder.dart
├── models/
│   ├── bus_line.dart
│   ├── bus_stop.dart
│   └── report.dart
├── screens/
│   ├── home_screen.dart
│   ├── line_detail_screen.dart
│   └── add_report_screen.dart
├── services/
│   └── eta_calculator.dart
└── main.dart
```

## 7. Base de données

L'application utilise une base de données SQLite locale composée de trois tables principales :

- **bus_lines :** informations sur les lignes de bus.
- **bus_stops :** arrêts associés aux lignes et leur ordre de passage.
- **reports :** signalements effectués par les utilisateurs.

Les données initiales utilisées pour la démonstration sont des données fictives de test.

## 8. Installation et exécution

### Prérequis

- Flutter SDK
- Dart SDK
- Android Studio ou Visual Studio Code

### Étapes

```bash
git clone https://github.com/samisahnouniestn25-art/buswatch-campus.git
cd buswatch-campus
flutter pub get
flutter run
```

### Génération de l'APK

```bash
flutter build apk --release
```

Le fichier APK est généré dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 9. Équipe du projet

Projet réalisé par :

- Sami Sahnouni
- Othman Ben Othman
- Taha Layouni

**Établissement :** École Supérieure de Technologie de Nador (EST Nador)

## 10. Limites et perspectives

La version actuelle utilise une base de données locale et des données de démonstration. L'estimation du temps d'arrivée est théorique et repose sur les durées définies entre les arrêts.

Les perspectives d'amélioration comprennent :

- L'intégration d'une localisation GPS en temps réel.
- La synchronisation des données entre plusieurs appareils.
- L'ajout d'un système de comptes utilisateurs.
- L'intégration d'un service backend.

---

**BusWatch Campus — Projet académique EST Nador**
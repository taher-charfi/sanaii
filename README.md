<div align="center">

# Sanaï3i · صنايعي

**Un artisan fiable et disponible, près de chez vous.**

Application mobile Flutter qui met en relation les clients et les artisans du Grand Tunis
(plombiers, électriciens, mécaniciens…) : on cherche, on compare, on appelle, puis on note.

Projet de développement mobile · SUP'COM · 2025/2026

</div>

---

## Sommaire

1. [Aperçu en images](#1-aperçu-en-images)
2. [Ce que fait l'application](#2-ce-que-fait-lapplication)
3. [Organisation du dépôt](#3-organisation-du-dépôt)
4. [Installer et lancer le projet](#4-installer-et-lancer-le-projet)
5. [Comptes de démonstration](#5-comptes-de-démonstration)
6. [Architecture du code](#6-architecture-du-code)
7. [Firebase](#7-firebase)
8. [Travailler à plusieurs avec Git](#8-travailler-à-plusieurs-avec-git)
9. [Limites connues et pistes pour la suite](#9-limites-connues-et-pistes-pour-la-suite)
10. [Équipe](#10-équipe)

---

## 1. Aperçu en images

### Côté client

| Accueil | Résultats | Carte | Profil d'un artisan |
| :---: | :---: | :---: | :---: |
| <img src="docs/captures/01-accueil.png" width="200"> | <img src="docs/captures/02-resultats.png" width="200"> | <img src="docs/captures/03-carte.png" width="200"> | <img src="docs/captures/04-profil.png" width="200"> |
| Recherche par métier et zone, mode urgence | Liste triée par distance, disponibilité, note | Les mêmes résultats sur OpenStreetMap | Avis détaillés, photos, appel, WhatsApp, rendez-vous |

### Côté artisan

| Espace artisan | Tableau de bord (Ali) | Inscription en 3 étapes |
| :---: | :---: | :---: |
| <img src="docs/captures/05-espace-artisan.png" width="200"> | <img src="docs/captures/06-tableau-artisan.png" width="200"> | <img src="docs/captures/07-inscription.png" width="200"> |
| Accueil avant connexion | Statut « disponible » sur 24 h, demandes de rendez-vous | Métier, zone, photos |

### Compte, langue et vérification

| Compte | Interface en arabe | Vérification du numéro |
| :---: | :---: | :---: |
| <img src="docs/captures/08-compte.png" width="200"> | <img src="docs/captures/09-accueil-arabe.png" width="200"> | <img src="docs/captures/10-verification-numero.png" width="200"> |
| Favoris, contacts, rendez-vous, modération | Toute l'application passe en arabe, de droite à gauche | Demandée seulement pour un avis ou un rendez-vous |

> Les captures viennent de la version web en mode local. Les profils, avis et numéros sont fictifs.

---

## 2. Ce que fait l'application

**Client** (aucun compte à créer)
- chercher un artisan par métier et par zone, avec un rayon de 5 à 30 km ;
- filtrer sur « disponible maintenant » et « note ≥ 4 » ; mode **Urgence** ;
- voir les résultats en liste ou sur une carte ;
- consulter un profil : note détaillée (ponctualité, qualité, prix), réalisations, prix indicatifs ;
- appeler ou écrire sur WhatsApp directement, ajouter aux favoris, partager le profil ;
- demander un rendez-vous, laisser un avis (après vérification du numéro par SMS), signaler un avis.

**Artisan**
- créer son profil en 3 étapes (informations, zone, photos) ;
- activer le statut **Disponible maintenant**, qui s'éteint tout seul après 24 h ;
- accepter ou refuser les demandes de rendez-vous ;
- répondre aux avis, modifier ses photos et ses prix indicatifs.

**Équipe (modération)**
- valider les nouveaux profils, traiter les signalements ;
- réinitialiser les données de démonstration.

L'interface existe en **français** et en **arabe**.

---

## 3. Organisation du dépôt

```
sanaii/
├── README.md                     ← ce fichier
├── app/                          ← le code de l'application (projet Flutter)
│   ├── lib/                      ← le code Dart (détail en section 6)
│   ├── test/                     ← tests unitaires et tests d'écrans
│   ├── integration_test/         ← tests avec les émulateurs Firebase
│   ├── firebase/                 ← règles Firestore et leurs tests
│   ├── assets/fonts/             ← police Readex Pro
│   ├── android/  ios/  web/      ← fichiers propres à chaque plateforme
│   ├── pubspec.yaml              ← dépendances
│   └── README.md                 ← notes techniques (Firebase, tests)
└── docs/                         ← tous les livrables du cours, dans l'ordre
    ├── 01-cadrage/               ← objectif 1 : cahier des charges, présentation
    ├── 02-personas-mvp-swot/     ← objectif 2 : personas, MVP, SWOT, concurrence
    ├── 03-cas-utilisation-maquettes/ ← objectif 3 : cas d'utilisation, maquettes, prototype
    ├── 04-diagrammes-uml/        ← objectif 4 : diagramme de classes, séquences
    └── captures/                 ← les captures d'écran de ce README
```

Dans chaque dossier `docs/0x-…`, le fichier `consigne-objectif-0x.pdf` est l'énoncé de la séance,
les autres fichiers sont ce que l'équipe a rendu (`.pptx` modifiable, `.pdf` pour la lecture).

---

## 4. Installer et lancer le projet

### Prérequis

| Outil | Version utilisée | Remarque |
| --- | --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) | 3.50 (Dart 3.14) | `flutter doctor` doit être au vert pour Android |
| Android Studio | récent | pour le SDK Android et un émulateur |
| Git | toute version | |

### Étapes

```bash
# 1. Récupérer le projet
git clone https://github.com/taher-charfi/sanaii.git
cd sanaii/app

# 2. Installer les dépendances
flutter pub get

# 3. Lancer sur un téléphone branché ou un émulateur
flutter run

#    … ou dans le navigateur (mode local, sans Firebase)
flutter run -d chrome

# 4. Lancer les tests
flutter test

# 5. Construire l'APK
flutter build apk --release
```

### Problèmes fréquents

- **Erreur Kotlin « different roots » sous Windows** (projet sur `D:`, cache sur `C:`) :
  la ligne `kotlin.incremental=false` est déjà dans `app/android/gradle.properties`, ne pas l'enlever.
- **`material_ui` introuvable** : cette version de Flutter impose
  `import 'package:material_ui/material_ui.dart';` à la place de `package:flutter/material.dart`.
  Faire `flutter pub get` puis relancer.
- **Dépendances incohérentes** : `flutter clean` puis `flutter pub get`.

---

## 5. Comptes de démonstration

L'APK est disponible dans les [Releases](https://github.com/taher-charfi/sanaii/releases) du dépôt.

| Rôle | Comment entrer |
| --- | --- |
| Client | Rien à faire. Le numéro n'est demandé que pour un avis, un rendez-vous ou un signalement (test : Nour B. 60 000 555, Hamza K. 60 000 556). |
| Ali, artisan | Onglet *Espace artisan*, puis « Démonstration : entrer comme Ali » (60 000 101). |
| Équipe | *Compte*, puis *Modération* (60 000 999). |

- Les codes SMS des numéros de test sont réglés dans la console Firebase : les demander à Taher.
- Sans Firebase (web, iOS), le code s'affiche à l'écran et la modération s'ouvre avec `2026`.
- **Avant une démonstration** : *Compte*, puis « Réinitialiser la démonstration ».
  Les statuts « disponible » expirent après 24 h.

---

## 6. Architecture du code

Le code suit le **diagramme de classes de l'objectif 4** (`docs/04-diagrammes-uml/`) :
mêmes noms de classes et de méthodes.

```
Écrans (screens, widgets)
        │  lisent et écoutent
        ▼
AppState  ──►  Services (règles métier)
                    │
                    ▼
               Dépôts (repositories)  ──►  Stockage local  /  Firestore
                    │
                    ▼
               Modèles (models)
```

| Dossier | Contenu |
| --- | --- |
| `lib/main.dart` | Point d'entrée : ouvre le stockage, Firebase, les notifications |
| `lib/models/` | Les 11 classes métier : `Utilisateur`, `Client`, `Artisan`, `Administrateur`, `Metier`, `Zone`, `Disponibilite`, `ContactEvent`, `Avis`, `RendezVous`, `Signalement`, et les énumérations |
| `lib/repositories/` | Un dépôt par entité, au-dessus de `Stockage` (local ou Firebase) |
| `lib/services/` | Les 9 services : `RechercheService`, `ContactService`, `AuthService`, `AvisService`, `RendezVousService`, `InscriptionService`, `DisponibiliteService`, `ModerationService`, `NotificationService` ; `AppState` (session) ; `firebase_service.dart` |
| `lib/screens/` | Les écrans E1 à E10 des maquettes : accueil, résultats, profil, avis, vérification, inscription, espace artisan, rendez-vous, compte, modération |
| `lib/widgets/` | Composants réutilisés, dont le cadran de 24 h |
| `lib/l10n/` | Traductions arabes (le texte français sert de clé) |
| `lib/data/` | Métiers, zones, données de démonstration |
| `lib/theme.dart` | Couleurs et styles |

**Ajouter un écran** : créer le fichier dans `lib/screens/`, mettre la logique dans un service
(pas dans l'écran), ajouter les textes arabes dans `lib/l10n/traductions.dart`.
Le test `test/traductions_test.dart` signale un texte oublié.

**Écarts avec le diagramme de classes** : `prixIndicatif` est calculé à partir des `Prestation`
de l'écran E8 ; `ContactEvent.issue` garde la réponse donnée sur E4 ;
`NotificationApp` conserve les notifications.

---

## 7. Firebase

- Projet `sanai3i-e19cb` (forfait gratuit Spark) : **Authentication** (anonyme et téléphone) et **Firestore**.
- Seul Android est branché (`app/android/app/google-services.json`). Sur le web et iOS,
  l'application garde ses données sur l'appareil : pratique pour développer sans rien configurer.
- Règles de sécurité : `app/firebase/firestore.rules`. Après une modification,
  les coller dans la console (Firestore, Règles) et publier.
- Pour accéder à la console, demander à Taher de vous ajouter au projet.

Les commandes de test des règles et des tests d'intégration sont dans [`app/README.md`](app/README.md).

---

## 8. Travailler à plusieurs avec Git

```bash
git pull                              # récupérer le travail des autres
git checkout -b ecran-favoris         # une branche par tâche
# … coder, puis vérifier :
flutter analyze && flutter test
git add .
git commit -m "Ajoute l'écran des favoris"
git push -u origin ecran-favoris      # puis ouvrir une Pull Request sur GitHub
```

Quelques règles simples :
- ne pas travailler directement sur `main` ; passer par une Pull Request relue par un camarade ;
- ne pas versionner `build/`, `.dart_tool/` ni les APK (le `.gitignore` s'en charge) ;
- un livrable de cours va dans le dossier `docs/0x-…` de la séance correspondante.

---

## 9. Limites connues et pistes pour la suite

**Limites actuelles**
- Forfait gratuit : pas de vrais SMS (numéros de test seulement), et les notifications
  n'arrivent que si l'application est ouverte.
- Une seule session par téléphone : entrer comme artisan remplace le client connecté.
- Un visiteur anonyme peut créer des contacts sans limite : il faudrait App Check ou une fonction serveur.
- Les photos sont stockées dans le document Firestore de l'artisan (1 Mo au plus), donc réduites à 640 px.
- L'APK est signé avec la clé de débogage : bon pour une démonstration, pas pour le Play Store.
- La carte utilise les serveurs publics d'OpenStreetMap.

**Idées pour continuer**
- Avis vérifié par QR code (prévu, pas encore fait).
- Photos dans Firebase Storage au lieu de Firestore.
- Notifications push avec Firebase Cloud Messaging.
- Brancher Firebase sur iOS et le web.

---

## 10. Équipe

Taher Charfi · Lina Fakhfakh · Jesser Slimi · Nour El Houda Maatallah · Adem Sahraoui

SUP'COM · Année universitaire 2025/2026

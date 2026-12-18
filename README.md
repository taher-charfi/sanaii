<div align="center">

# Sanaï3i · صنايعي

**Un artisan fiable et disponible, près de chez vous.**

Application mobile Flutter qui met en relation les clients et les artisans du Grand Tunis
(plombiers, électriciens, mécaniciens…) : on cherche, on compare, on appelle, puis on note.

Projet de développement mobile · SUP'COM · 2025/2026

[**Télécharger l'APK**](https://github.com/taher-charfi/sanaii/releases/latest) ·
[Support vidéo 1](docs/05-livrable-final/Sanai3i_Support_Video1.pdf) ·
[Support vidéo 2](docs/05-livrable-final/Sanai3i_Support_Video2.pdf)

</div>

---

## Livrable final

| Élément | Lien |
| --- | --- |
| Code source | ce dépôt |
| APK fonctionnel | [Releases → Sanai3i-v1.1.apk](https://github.com/taher-charfi/sanaii/releases/latest) |
| Vidéo 1 · Vision, conception et business (≤ 15 min) | *lien à ajouter après l'enregistrement* |
| Vidéo 2 · Démonstration technique et exécution (≤ 30 min) | *lien à ajouter après l'enregistrement* |
| Support de la vidéo 1 | [PDF](docs/05-livrable-final/Sanai3i_Support_Video1.pdf) · [PowerPoint](docs/05-livrable-final/Sanai3i_Support_Video1.pptx) |
| Support de la vidéo 2 | [PDF](docs/05-livrable-final/Sanai3i_Support_Video2.pdf) · [PowerPoint](docs/05-livrable-final/Sanai3i_Support_Video2.pptx) |

---

## Sommaire

1. [Aperçu en images](#1-aperçu-en-images)
2. [Fonctionnalités](#2-fonctionnalités)
3. [Technologies](#3-technologies)
4. [Organisation du dépôt](#4-organisation-du-dépôt)
5. [Installation et exécution du frontend (Flutter)](#5-installation-et-exécution-du-frontend-flutter)
6. [Installation et exécution du backend (Firebase)](#6-installation-et-exécution-du-backend-firebase)
7. [API](#7-api)
8. [Architecture du code](#8-architecture-du-code)
9. [Tests](#9-tests)
10. [Comptes de démonstration](#10-comptes-de-démonstration)
11. [Travailler à plusieurs avec Git](#11-travailler-à-plusieurs-avec-git)
12. [Limites connues et pistes pour la suite](#12-limites-connues-et-pistes-pour-la-suite)
13. [Équipe](#13-équipe)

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

## 2. Fonctionnalités

**Client** (aucun compte à créer)
- chercher un artisan par métier et par zone, avec un rayon de 5 à 30 km ;
- filtrer sur « disponible maintenant » et « note ≥ 4 » ; mode **Urgence** ;
- voir les résultats en liste ou sur une carte ;
- consulter un profil : note détaillée (ponctualité, qualité, prix), réalisations, prix indicatifs ;
- appeler ou écrire sur WhatsApp (message pré-rempli), ajouter aux favoris, partager le profil ;
- demander un rendez-vous, laisser un avis (après vérification du numéro par SMS), signaler un avis.

**Artisan**
- créer son profil en 3 étapes (informations, zone, photos) ;
- activer le statut **Disponible maintenant**, qui s'éteint tout seul après 24 h ;
- accepter ou refuser les demandes de rendez-vous ;
- répondre aux avis, voir ses statistiques de contacts, modifier ses photos et ses prix indicatifs.

**Équipe (modération)**
- valider ou refuser les nouveaux profils, traiter les signalements ;
- réinitialiser les données de démonstration.

L'interface existe en **français** et en **arabe**.

---

## 3. Technologies

| Partie | Technologies |
| --- | --- |
| Frontend | Flutter 3.50, Dart 3.14, Provider, flutter_map (OpenStreetMap), geolocator, url_launcher, flutter_local_notifications, intl |
| Backend | Firebase Authentication (anonyme et téléphone), Firestore Security Rules |
| Base de données | Cloud Firestore (NoSQL, temps réel, cache hors ligne) ; shared_preferences en mode local |
| Outils | VS Code, Android Studio, Git et GitHub, Firebase CLI et émulateurs, Figma, PowerPoint |

Le backend est **Firebase**, un « Backend as a Service » : il n'y a pas de serveur à héberger.
La logique exécutée côté serveur est dans `app/firebase/firestore.rules`.

---

## 4. Organisation du dépôt

```
sanaii/
├── README.md                     ← ce fichier
├── app/                          ← le code de l'application (projet Flutter)
│   ├── lib/                      ← le code Dart (détail en section 8)
│   ├── test/                     ← tests unitaires et tests d'écrans
│   ├── integration_test/         ← tests avec les émulateurs Firebase
│   ├── firebase/                 ← règles Firestore (backend) et leurs tests
│   ├── assets/fonts/             ← police Readex Pro
│   ├── android/  ios/  web/      ← fichiers propres à chaque plateforme
│   └── pubspec.yaml              ← dépendances
└── docs/                         ← tous les livrables du cours, dans l'ordre
    ├── 01-cadrage/               ← objectif 1 : cahier des charges, présentation
    ├── 02-personas-mvp-swot/     ← objectif 2 : personas, MVP, SWOT, concurrence
    ├── 03-cas-utilisation-maquettes/ ← objectif 3 : cas d'utilisation, maquettes, prototype
    ├── 04-diagrammes-uml/        ← objectif 4 : diagramme de classes, séquences
    ├── 05-livrable-final/        ← supports des vidéos 1 et 2 (.pptx et .pdf)
    └── captures/                 ← les captures d'écran de ce README
```

Dans `docs/01` à `docs/04`, `consigne-objectif-0x.pdf` est l'énoncé de la séance ;
les autres fichiers sont les rendus de l'équipe.

---

## 5. Installation et exécution du frontend (Flutter)

### Prérequis

| Outil | Version | Remarque |
| --- | --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) | 3.50 (Dart 3.14) | `flutter doctor` doit être au vert pour Android |
| Android Studio | récent | SDK Android et un émulateur |
| Git | toute version | |

### Étapes

```bash
# 1. Récupérer le projet
git clone https://github.com/taher-charfi/sanaii.git
cd sanaii/app

# 2. Installer les dépendances
flutter pub get

# 3. Lancer sur un téléphone branché ou un émulateur (branché sur Firebase)
flutter devices
flutter run

#    … ou dans le navigateur (mode local, sans Firebase)
flutter run -d chrome

# 4. Construire l'APK
flutter build apk --release
#    → build/app/outputs/flutter-apk/app-release.apk
```

Sur Android, l'application se connecte au projet Firebase grâce à
`app/android/app/google-services.json`. Sur le web et iOS, elle garde ses données sur l'appareil :
pratique pour développer sans rien configurer.

### Problèmes fréquents

- **Erreur Kotlin « different roots » sous Windows** (projet sur `D:`, cache sur `C:`) :
  la ligne `kotlin.incremental=false` est déjà dans `app/android/gradle.properties`, ne pas l'enlever.
- **`material_ui` introuvable** : cette version de Flutter impose
  `import 'package:material_ui/material_ui.dart';`. Faire `flutter pub get` puis relancer.
- **Dépendances incohérentes** : `flutter clean` puis `flutter pub get`.

---

## 6. Installation et exécution du backend (Firebase)

Le backend tourne chez Google (projet `sanai3i-e19cb`, forfait gratuit Spark) : il n'y a pas de
serveur à démarrer en production. Les étapes ci-dessous servent à **déployer la logique serveur**
(les règles) et à **faire tourner le backend en local** avec les émulateurs.

### Prérequis

| Outil | Version |
| --- | --- |
| Node.js | 20 ou plus |
| Java | 21 ou plus (pour les émulateurs) |
| Firebase CLI | `npm install -g firebase-tools` |
| Accès au projet | demander à Taher d'ajouter votre compte Google dans la console Firebase |

### Déployer les règles de sécurité

```bash
firebase login
cd sanaii/app
firebase use sanai3i-e19cb               # déjà défini dans .firebaserc
firebase deploy --only firestore:rules   # publie firebase/firestore.rules
```

### Faire tourner le backend en local

```bash
cd sanaii/app
firebase emulators:start --only auth,firestore
# interface des émulateurs : http://localhost:4000
```

Pour brancher l'application sur ces émulateurs (test d'intégration) :

```bash
flutter test integration_test/firebase_test.dart -d <appareil> --dart-define=EMULATEUR=10.0.2.2
```

### Configuration de la console (déjà faite)

1. Authentication : fournisseurs **Anonyme** et **Téléphone**, numéros de test (section 10).
2. Firestore : règles publiées depuis `app/firebase/firestore.rules`.
3. Données : dans l'application, *Compte*, puis « Réinitialiser la démonstration » recharge les profils fictifs.

---

## 7. API

L'application appelle les API Firebase par leurs SDK officiels ; seul `lib/services/firebase_service.dart`
les connaît.

### Firebase Authentication · `https://identitytoolkit.googleapis.com/v1`

| Endpoint | Méthode Flutter | Rôle |
| --- | --- | --- |
| `POST accounts:signUp` | `signInAnonymously()` | Le visiteur reçoit un identifiant anonyme : pas de compte à créer |
| `POST accounts:sendVerificationCode` | `verifyPhoneNumber()` | Envoi du code SMS |
| `POST accounts:signInWithPhoneNumber` | `signInWithCredential()`, `linkWithCredential()` | Vérification du code ; le compte anonyme devient vérifié |

### Cloud Firestore · `…/projects/sanai3i-e19cb/databases/(default)/documents`

| Ressource | Opérations | Autorisé par les règles |
| --- | --- | --- |
| `/artisans/{id}` | lecture en temps réel, inscription, profil, disponibilité | Lecture : profils validés · écriture : l'artisan · validation : l'équipe |
| `/avis/{id}` | avis publiés, nouvel avis, réponse | Création : client vérifié, notes de 1 à 5 · réponse : l'artisan |
| `/contacts/{id}` | création à chaque appel ou WhatsApp | Utilisateur connecté · lecture : auteur et artisan |
| `/rendezVous/{id}` | demande, accepter / refuser | Création : client vérifié · réponse : l'artisan |
| `/signalements/{id}` | signaler, décision | Création : client vérifié · décision : l'équipe |
| `/clients/{uid}` | son propre profil | Uniquement soi-même |

Les lectures passent par des flux temps réel (`snapshots()`) : un changement dans la base
apparaît dans l'application sans rafraîchir.

### API interne : les 9 services (`lib/services`)

| Service | Méthodes principales |
| --- | --- |
| `RechercheService` | `rechercher(metier, lieu, dispoMaintenant, noteMin, rayonKm, tri)` |
| `AuthService` | `demanderCode()`, `verifierCode()` : code valable 5 min, 5 essais |
| `ContactService` | `enregistrerContact()`, `compterContacts()`, `parSemaine()` |
| `AvisService` | `peutNoter()`, `publier()`, `repondre()`, `synthese()` |
| `RendezVousService` | `demander()`, `repondre()` |
| `InscriptionService` | `inscrire()`, `modifier()` |
| `DisponibiliteService` | `activer()`, `desactiver()`, `expirerEchues()` |
| `ModerationService` | `signaler()`, `validerProfil()`, `refuserProfil()`, `traiterSignalement()` |
| `NotificationService` | `notifier()`, `nonLues()`, `toutLire()` |

### API externes

OpenStreetMap (`tile.openstreetmap.org`), appel (`tel:`), WhatsApp (`wa.me`), géolocalisation, partage.

---

## 8. Architecture du code

Le code suit le **diagramme de classes de l'objectif 4** (`docs/04-diagrammes-uml/`) :
mêmes noms de classes et de méthodes.

```
Écrans (screens, widgets)
        │  lisent et écoutent
        ▼
AppState  ──►  Services (règles métier)
                    │
                    ▼
               Dépôts (repositories)  ──►  Stockage local  /  Firestore (ServiceFirebase)
                    │
                    ▼
               Modèles (models)
```

| Dossier | Contenu |
| --- | --- |
| `lib/main.dart` | Point d'entrée : ouvre le stockage, Firebase, les notifications |
| `lib/models/` | Les 11 classes métier et les énumérations |
| `lib/repositories/` | Un dépôt par entité, au-dessus de l'interface `Stockage` |
| `lib/services/` | Les 9 services, `AppState` (session), `firebase_service.dart` |
| `lib/screens/` | Les écrans E1 à E10 des maquettes, rendez-vous, compte, modération |
| `lib/widgets/` | Composants réutilisés, dont le cadran de 24 h |
| `lib/l10n/` | Traductions arabes (le texte français sert de clé) |
| `lib/data/` | Métiers, zones, données de démonstration |

**Ajouter un écran** : créer le fichier dans `lib/screens/`, mettre la logique dans un service,
ajouter les textes arabes dans `lib/l10n/traductions.dart` (le test `test/traductions_test.dart`
signale un texte oublié).

**Écarts avec le diagramme de classes** : `prixIndicatif` est calculé à partir des `Prestation` ;
`ContactEvent.issue` garde la réponse donnée après un contact ; `NotificationApp` conserve les notifications.

---

## 9. Tests

| Tests | Commande | Ce qui est vérifié |
| --- | --- | --- |
| 38 tests Flutter | `cd app && flutter test` | Règles métier, parcours d'écrans, débordements en arabe et en grand texte, traductions |
| 15 tests des règles | voir ci-dessous | Ce qu'un utilisateur n'a pas le droit de lire ou d'écrire |
| 1 test d'intégration | section 6 | L'application réelle contre les émulateurs Auth et Firestore |

```bash
cd sanaii/app/firebase
npm install @firebase/rules-unit-testing firebase
firebase emulators:exec --only firestore --project demo-sanai3i "node --test regles.test.mjs"
```

---

## 10. Comptes de démonstration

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

## 11. Travailler à plusieurs avec Git

```bash
git pull                              # récupérer le travail des autres
git checkout -b ma-tache              # une branche par tâche
# … modifier, puis vérifier :
cd app && flutter analyze && flutter test && cd ..
git add .
git commit -m "Décrit la modification"
git push -u origin ma-tache           # puis ouvrir une Pull Request sur GitHub
```

- Ne pas travailler directement sur `main` ; passer par une Pull Request relue par un camarade.
- Ne pas versionner `build/`, `.dart_tool/` ni les APK (le `.gitignore` s'en charge).
- Un livrable de cours va dans le dossier `docs/0x-…` correspondant.

---

## 12. Limites connues et pistes pour la suite

**Limites actuelles**
- Forfait gratuit : pas de vrais SMS (numéros de test seulement), et les notifications
  n'arrivent que si l'application est ouverte.
- Une seule session par téléphone : entrer comme artisan remplace le client connecté.
- Un visiteur anonyme peut créer des contacts sans limite : il faudrait App Check ou une fonction serveur.
- Les photos sont stockées dans le document Firestore de l'artisan (1 Mo au plus), donc réduites à 640 px.
- L'APK est signé avec la clé de débogage : bon pour une démonstration, pas pour le Play Store.
- La carte utilise les serveurs publics d'OpenStreetMap.

**Pistes**
- Avis vérifié par QR code.
- Photos dans Firebase Storage.
- Notifications push avec Firebase Cloud Messaging.
- Firebase sur iOS et le web, publication sur le Play Store.

---

## 13. Équipe

Taher Charfi · Lina Fakhfakh · Jesser Slimi · Nour El Houda Maatallah · Adem Sahraoui

Encadrement : Dr. Takwa Omri · SUP'COM · Année universitaire 2025/2026

# Sanaï3i

Application Flutter (Android, iOS, web) qui met en relation clients et artisans du Grand Tunis.

## Lancer

```
flutter pub get
flutter run
flutter test
flutter build apk --release
```

## Firebase

Android utilise le projet `sanai3i-e19cb` (Authentication et Firestore). Sans configuration (web, iOS), l'application garde ses données sur l'appareil.

1. Authentication : fournisseurs Anonyme et Téléphone, numéros de test ci-dessous.
2. Firestore, Règles : coller `firebase/firestore.rules`, puis Publier.
3. Dans l'application : Compte, Modération (numéro de l'équipe), puis Compte, « Réinitialiser la démonstration » pour charger les profils fictifs.

Tests, avec les émulateurs Firebase (`firebase-tools`, Java 21 ou plus) :

```
firebase emulators:exec --only firestore --project demo-sanai3i "node --test regles.test.mjs"
flutter test integration_test/firebase_test.dart -d <appareil> --dart-define=EMULATEUR=10.0.2.2
```

Le premier demande `@firebase/rules-unit-testing` et `firebase` (npm), depuis `firebase/`. Le second part d'émulateurs Auth et Firestore vides, projet `sanai3i-e19cb`.

## Démonstration

| Rôle | Accès |
| --- | --- |
| Client | Aucun compte. Le numéro est demandé pour un avis, un rendez-vous ou un signalement (test : Nour B. 60 000 555, Hamza K. 60 000 556). |
| Ali, artisan | Espace artisan, « Démonstration : entrer comme Ali » (60 000 101) |
| Équipe | Compte, Modération (60 000 999). Garder son code privé. |

- Les codes des numéros de test sont définis dans la console.
- Les profils, avis et numéros (60 000 xxx) sont fictifs.
- Avant une démonstration : « Réinitialiser la démonstration ». Les statuts « disponible » expirent après 24 h.
- Sans Firebase : le code s'affiche à l'écran et la modération s'ouvre avec `2026`.

## Organisation

Elle suit l'objectif 04.

| Dossier | Contenu |
| --- | --- |
| `lib/models` | Les 11 classes et les énumérations |
| `lib/repositories` | Un dépôt par entité, au-dessus de `Stockage` |
| `lib/services` | Les 9 services et `AppState` (session, planificateur) |
| `lib/screens` | Écrans E1 à E10, rendez-vous, compte |
| `lib/widgets` | Composants communs, dont le cadran de 24 h |
| `lib/l10n` | Textes arabes ; le français sert de clé |
| `lib/data` | Métiers, zones, données de démonstration |
| `test` | Règles métier, traductions, parcours et débordements |

Écarts avec le diagramme de classes : `prixIndicatif` est calculé à partir des `Prestation` de E8 ; `ContactEvent.issue` garde la réponse donnée sur E4 ; `NotificationApp` conserve les notifications.

## Limites

- Forfait gratuit : pas de vrais SMS, et les notifications n'arrivent que si l'application tourne.
- Une session par téléphone : se connecter comme artisan remplace le client connecté.
- Un visiteur anonyme peut créer des contacts sans limite de nombre : il faudrait App Check ou une fonction serveur.
- Les photos sont dans le document de l'artisan (1 Mo au plus), donc réduites à 640 px.
- L'APK est signé avec la clé de débogage : il convient à une démonstration, pas au Play Store.
- La carte utilise les serveurs publics d'OpenStreetMap, adaptés à une démonstration.

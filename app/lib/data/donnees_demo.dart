import 'dart:math';

import '../models/models.dart';
import '../repositories/depots.dart';
import 'referentiels.dart';

/// Données fictives. Les numéros commencent par 60 000, une plage choisie
/// pour qu'un essai n'appelle personne.
abstract final class DonneesDemo {
  static const idClientLocal = 900;
  static const telAli = '60000101';
  static const codeAdmin = '2026';

  /// Comptes clients de test, importés dans Firebase Authentication.
  static const comptes = [
    (uid: 'demo-nour', telephone: '60000555', nom: 'Nour B.'),
    (uid: 'demo-hamza', telephone: '60000556', nom: 'Hamza K.'),
  ];

  static void charger(Depots d, DateTime maintenant) {
    final alea = Random(7);
    final artisans = <Artisan>[];
    final avis = <Avis>[];
    var id = 100;

    void ajouter(
      String nom,
      int metier,
      int zone, {
      String titre = '',
      String description = '',
      double note = 4.5,
      int nbAvis = 0,
      int? heuresRestantes,
      List<Prestation> prix = const [],
      int photos = 3,
      StatutProfil statut = StatutProfil.valide,
      Duration anciennete = const Duration(days: 60),
    }) {
      id++;
      final z = Referentiels.zone(zone);
      final specs = Referentiels.specialites[metier]!;
      artisans.add(Artisan(
        id: id,
        telephone: '60000$id',
        nom: nom,
        metier: Referentiels.metier(metier),
        zone: z,
        titre: titre,
        description: description,
        inscritLe: maintenant.subtract(anciennete),
        specialites: specs.take(2 + alea.nextInt(2)).toList(),
        photos: [for (var i = 0; i < photos; i++) 'demo:$i'],
        prestations: prix,
        statutProfil: statut,
        latitude: z.latitude + (alea.nextDouble() - .5) * .014,
        longitude: z.longitude + (alea.nextDouble() - .5) * .014,
        disponibilite: heuresRestantes == null
            ? null
            : Disponibilite.depuis(maintenant
                .subtract(Duration(hours: 24 - heuresRestantes))
                .add(const Duration(minutes: 20))),
      ));
      for (var i = 0; i < nbAvis; i++) {
        int tirer(double ecart) =>
            (note + ecart + (alea.nextDouble() - .5) * 1.2).round().clamp(1, 5);
        final c = i < _commentaires.length ? _commentaires[i] : '';
        avis.add(Avis(
          id: avis.length + 1,
          clientId: -(avis.length + 1),
          auteur: _auteurs[(i + id) % _auteurs.length],
          artisanId: id,
          ponctualite: tirer(.15),
          qualite: tirer(.05),
          respectPrix: tirer(-.2),
          commentaire: c,
          date: maintenant.subtract(Duration(days: 2 + i * 4)),
          reponse: i == 1 ? 'Merci pour votre confiance.' : '',
        ));
      }
    }

    // Ali, la persona de l'objectif 02 : identifiant 101.
    ajouter('Ali', 1, 1,
        titre: 'Mécanicien indépendant',
        description:
            "Douze ans d'expérience. Je me déplace avec mon outillage pour les pannes courantes.",
        note: 4.7,
        nbAvis: 23,
        heuresRestantes: 18,
        photos: 5,
        prix: const [Prestation('Diagnostic', 20), Prestation('Vidange', 60)]);
    ajouter('Karim B.', 1, 2,
        titre: 'Garage auto',
        description: 'Garage équipé, toutes marques.',
        note: 4.5,
        nbAvis: 41,
        heuresRestantes: 6,
        prix: const [Prestation('Diagnostic', 30), Prestation('Freins', 90)]);
    ajouter('Sami T.', 1, 3,
        note: 4.2,
        nbAvis: 9,
        heuresRestantes: 22,
        prix: const [Prestation('Vidange', 55)]);
    ajouter('Garage Nour', 1, 8, titre: 'Garage auto', note: 3.6, nbAvis: 12);
    ajouter('Nabil G.', 1, 4,
        note: 4.6, nbAvis: 7, prix: const [Prestation('Diagnostic', 25)]);
    ajouter('Mourad C.', 2, 1,
        description: 'Fuites et chauffe-eau, sept jours sur sept.',
        note: 4.6,
        nbAvis: 18,
        heuresRestantes: 11,
        prix: const [Prestation('Déplacement', 25), Prestation('Fuite', 45)]);
    ajouter('Hichem L.', 2, 3,
        note: 4.1,
        nbAvis: 6,
        heuresRestantes: 3,
        prix: const [Prestation('Débouchage', 50)]);
    ajouter('Walid S.', 2, 6, note: 4.8, nbAvis: 14);
    ajouter('Mohamed B.', 3, 3,
        description: "Dix ans d'expérience, installations et dépannage.",
        note: 4.8,
        nbAvis: 23,
        heuresRestantes: 20,
        prix: const [Prestation('Dépannage', 40), Prestation('Prise', 25)]);
    ajouter('Slim T.', 3, 1, note: 4.5, nbAvis: 11);
    ajouter('Anis R.', 3, 4,
        note: 4.3,
        nbAvis: 8,
        heuresRestantes: 9,
        prix: const [Prestation('Dépannage', 35)]);
    ajouter('Ridha M.', 4, 1,
        note: 4.7,
        nbAvis: 10,
        heuresRestantes: 15,
        prix: const [Prestation('Pose de porte', 80)]);
    ajouter('Fethi K.', 4, 8, note: 4.0, nbAvis: 5);
    ajouter('Lotfi J.', 5, 2,
        note: 4.4,
        nbAvis: 13,
        heuresRestantes: 21,
        prix: const [Prestation('Pièce de 12 m²', 180)]);
    ajouter('Bilel H.', 5, 4, note: 4.2, nbAvis: 4);
    ajouter('Chokri D.', 6, 1,
        note: 4.6,
        nbAvis: 19,
        heuresRestantes: 5,
        prix: const [Prestation('Ouverture de porte', 50)]);
    ajouter('Imed F.', 6, 5, note: 4.1, nbAvis: 7, heuresRestantes: 13);
    ajouter('Zied A.', 7, 1,
        note: 4.5,
        nbAvis: 16,
        heuresRestantes: 8,
        prix: const [Prestation('Entretien', 60)]);
    ajouter('Hatem N.', 8, 3, note: 4.3, nbAvis: 6);
    ajouter('Rafik E.', 9, 1,
        note: 4.4,
        nbAvis: 9,
        heuresRestantes: 17,
        prix: const [Prestation('Diagnostic', 30)]);

    // En attente de validation (E10).
    ajouter('Karim Z.', 3, 1,
        statut: StatutProfil.enAttente,
        anciennete: const Duration(hours: 2),
        prix: const [Prestation('Dépannage', 40), Prestation('Éclairage', 30)]);
    ajouter('Sofiene W.', 2, 8,
        statut: StatutProfil.enAttente,
        anciennete: const Duration(hours: 5),
        photos: 2,
        prix: const [Prestation('Fuite', 40)]);
    ajouter('Atef O.', 5, 5,
        statut: StatutProfil.enAttente,
        anciennete: const Duration(days: 1),
        photos: 0);

    // Avis injurieux signalé (E10).
    final sami = artisans.firstWhere((a) => a.nom == 'Sami T.');
    final litigieux = Avis(
      id: avis.length + 1,
      clientId: -(avis.length + 1),
      auteur: 'Anonyme',
      artisanId: sami.id,
      ponctualite: 1,
      qualite: 1,
      respectPrix: 1,
      commentaire: 'Contenu injurieux (exemple de démonstration).',
      date: maintenant.subtract(const Duration(hours: 9)),
      statut: StatutAvis.masque,
    );
    avis.add(litigieux);
    final nour = artisans.firstWhere((a) => a.nom == 'Garage Nour');

    d.clients.sauvegarder(Client(id: idClientLocal));
    d.artisans.sauvegarderTous(artisans);
    d.avis.sauvegarderTous(avis);
    d.signalements.sauvegarderTous([
      for (var i = 0; i < 2; i++)
        Signalement(
            id: i + 1,
            clientId: -1 - i,
            cibleType: CibleType.avis,
            cibleId: litigieux.id,
            motif: 'Propos injurieux',
            date: maintenant.subtract(Duration(hours: 4 + i))),
      for (var i = 0; i < 3; i++)
        Signalement(
            id: 10 + i,
            clientId: -10 - i,
            cibleType: CibleType.profil,
            cibleId: nour.id,
            motif: 'Disponibilité trompeuse',
            date: maintenant.subtract(Duration(days: 1 + i))),
    ]);
    // Contacts reçus par Ali sur les quatre dernières semaines.
    d.contacts.sauvegarderTous([
      for (var i = 0; i < 34; i++)
        ContactEvent(
            id: i + 1,
            canal: alea.nextInt(5) < 3 ? Canal.appel : Canal.whatsapp,
            date: maintenant
                .subtract(Duration(days: alea.nextInt(28), hours: 2)),
            clientId: -100 - i,
            artisanId: 101,
            issue: IssueContact.joint),
    ]);
    final jour = DateTime(maintenant.year, maintenant.month, maintenant.day);
    d.rendezVous.sauvegarderTous([
      RendezVous(
          id: 1,
          clientId: -201,
          nomClient: 'Sarra M.',
          artisanId: 101,
          date: jour.add(const Duration(days: 1)),
          creneau: 'matin',
          besoin: 'La voiture ne démarre plus, batterie changée récemment.'),
      RendezVous(
          id: 2,
          clientId: -202,
          nomClient: 'Youssef A.',
          artisanId: 101,
          date: jour.add(const Duration(days: 3)),
          creneau: 'apresMidi',
          besoin: 'Vidange',
          statut: StatutRdv.accepte),
    ]);
  }

  static const _auteurs = [
    'Sarra M.', 'Youssef A.', 'Ines K.', 'Mehdi R.', 'Amal B.', 'Nader S.',
    'Rim T.', 'Oussama H.', 'Salma D.', 'Aymen L.',
  ];

  static const _commentaires = [
    'Rapide et honnête, il a trouvé la panne en dix minutes.',
    'Ponctuel et propre.',
    'Bon travail, le prix annoncé a été respecté.',
    'Un peu de retard mais il a prévenu.',
    'Très professionnel, je le recommande.',
    'Explique bien ce qu\'il fait.',
  ];
}

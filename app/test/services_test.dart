import 'package:flutter_test/flutter_test.dart';
import 'package:sanai3i/data/donnees_demo.dart';
import 'package:sanai3i/data/referentiels.dart';
import 'package:sanai3i/models/models.dart';
import 'package:sanai3i/repositories/stockage.dart';
import 'package:sanai3i/services/app_state.dart';
import 'package:sanai3i/services/services.dart';

void main() {
  late DateTime t;
  late StockageMemoire stockage;
  late AppState app;
  Artisan ali() => app.depots.artisans.parId(101)!;
  const notes = (ponctualite: 5, qualite: 4, respectPrix: 4);
  Matcher regle(String m) => throwsA(
      isA<RegleException>().having((e) => e.message, 'message', contains(m)));

  setUp(() {
    t = DateTime(2026, 11, 30, 9, 41);
    stockage = StockageMemoire();
    app = AppState(stockage, horloge: () => t);
  });

  group('Recherche', () {
    test('filtre par métier et trie par distance', () {
      final r = app.recherche.rechercher(Referentiels.metier(1), app.lieu);
      expect(r, isNotEmpty);
      expect(r.every((x) => x.artisan.metier.id == 1), isTrue);
      for (var i = 1; i < r.length; i++) {
        expect(r[i].distanceKm >= r[i - 1].distanceKm, isTrue);
      }
    });
    test('un profil non validé reste invisible', () {
      final r = app.recherche.rechercher(null, app.lieu, rayonKm: 99);
      expect(r.any((x) => x.artisan.nom == 'Karim Z.'), isFalse);
    });
    test('disponible maintenant, note minimale, prix', () {
      final r = app.recherche.rechercher(null, app.lieu,
          rayonKm: 99, dispoMaintenant: true, noteMin: 4, tri: Tri.prix);
      expect(r, isNotEmpty);
      expect(r.every((x) => x.artisan.estDisponible(t) && x.note >= 4), isTrue);
    });
    test('reconnaît un métier sans accent', () {
      expect(app.recherche.reconnaitreMetier('electri', (s) => s)?.id, 3);
      expect(app.recherche.reconnaitreMetier('zzz', (s) => s), isNull);
    });
    test('recherche une prestation en texte libre', () {
      final r = app.recherche
          .rechercher(null, app.lieu, rayonKm: 99, texte: 'vidange');
      expect(r.map((x) => x.artisan.nom), contains('Ali'));
    });
  });

  group('Disponibilité', () {
    test('expire seule après 24 h', () {
      app.disponibilites.activer(ali());
      t = t.add(const Duration(hours: 23, minutes: 59));
      expect(ali().estDisponible(t), isTrue);
      t = t.add(const Duration(minutes: 1));
      expect(ali().estDisponible(t), isFalse);
      app.disponibilites.expirerEchues();
      expect(ali().disponibilite!.active, isFalse);
    });
    test('refusée à un profil en attente', () {
      final a = app.moderation.enAttente().first;
      expect(() => app.disponibilites.activer(a), regle('validé'));
    });
    test('la suspension éteint le statut', () {
      ali().changerStatut(StatutProfil.suspendu);
      expect(ali().estDisponible(t), isFalse);
    });
    test("prévient une seule fois l'artisan connecté", () {
      app.connecterArtisan(ali());
      app.disponibilites.activer(ali());
      t = t.add(const Duration(hours: 25));
      app.tic();
      expect(app.notifications.nonLues(101), 1);
      app.tic();
      expect(app.notifications.nonLues(101), 1);
    });
  });

  group('Code SMS', () {
    test('bon code, mauvais code, code expiré', () {
      final c = app.auth.demanderCode('60000555');
      expect(app.auth.verifierCode('60000555', 'xxxxxx'), isFalse);
      expect(app.auth.verifierCode('60000555', c), isTrue);
      final c2 = app.auth.demanderCode('60000555');
      t = t.add(const Duration(minutes: 6));
      expect(() => app.auth.verifierCode('60000555', c2), regle('expiré'));
    });
    test('bloqué après cinq essais', () {
      final c = app.auth.demanderCode('60000555');
      for (var i = 0; i < 5; i++) {
        app.auth.verifierCode('60000555', 'x');
      }
      expect(() => app.auth.verifierCode('60000555', c), regle('essais'));
    });
    test('numéro invalide', () {
      expect(() => app.auth.demanderCode('123'), regle('8 chiffres'));
    });
  });

  group('Avis', () {
    test('exige un numéro vérifié puis un contact', () {
      expect(() => app.avis.publier(app.client, ali(), notes, ''),
          regle('numéro'));
      app.identifierClient('60000555', 'Taher');
      expect(() => app.avis.publier(app.client, ali(), notes, ''),
          regle('Contactez'));
    });
    test('un seul par client et par artisan', () {
      app.identifierClient('60000555', 'Taher');
      app.contacts.enregistrerContact(app.client, ali(), Canal.appel);
      final avant = app.avis.synthese(ali()).nombre;
      app.avis.publier(app.client, ali(), notes, 'Bien');
      expect(app.avis.synthese(ali()).nombre, avant + 1);
      expect(
          () => app.avis.publier(app.client, ali(), notes, ''), regle('déjà'));
    });
    test('un contact non abouti ne suffit pas', () {
      app.identifierClient('60000555', 'Taher');
      final c = app.contacts.enregistrerContact(app.client, ali(), Canal.appel);
      app.contacts.definirIssue(c, IssueContact.nonJoint);
      expect(app.avis.peutNoter(app.client, ali()), isFalse);
    });
    test('un rendez-vous accepté suffit', () {
      app.identifierClient('60000555', 'Taher');
      final r = app.rendezVous.demander(
          app.client, ali(), t.add(const Duration(days: 1)), 'matin');
      expect(app.avis.peutNoter(app.client, ali()), isFalse);
      app.rendezVous.repondre(r, true);
      expect(app.avis.peutNoter(app.client, ali()), isTrue);
    });
    test('un artisan ne se note pas', () {
      app.identifierClient(DonneesDemo.telAli, 'Ali');
      app.contacts.enregistrerContact(app.client, ali(), Canal.appel);
      expect(() => app.avis.publier(app.client, ali(), notes, ''),
          regle('votre profil'));
    });
    test('changer de numéro ne permet pas un second avis', () {
      app.identifierClient('60000555', 'Taher');
      app.contacts.enregistrerContact(app.client, ali(), Canal.appel);
      app.avis.publier(app.client, ali(), notes, '');
      app.deconnecterClient();
      app.identifierClient('60000556', 'Autre');
      expect(
          () => app.avis.publier(app.client, ali(), notes, ''), regle('déjà'));
    });
  });

  group('Rendez-vous', () {
    test("notifie l'artisan puis le client", () {
      app.identifierClient('60000555', 'Taher');
      final r = app.rendezVous.demander(
          app.client, ali(), t.add(const Duration(days: 1)), 'matin');
      expect(app.notifications.nonLues(101), 1);
      app.rendezVous.repondre(r, false);
      expect(app.notifications.nonLues(app.client.id), 1);
    });
    test('refuse une date passée et un doublon', () {
      app.identifierClient('60000555', 'Taher');
      expect(
          () => app.rendezVous.demander(
              app.client, ali(), t.subtract(const Duration(days: 1)), 'matin'),
          regle('venir'));
      app.rendezVous.demander(app.client, ali(), t, 'matin');
      expect(() => app.rendezVous.demander(app.client, ali(), t, 'soir'),
          regle('attente'));
    });
  });

  group('Inscription et modération', () {
    DonneesInscription donnees() => DonneesInscription()
      ..metier = Referentiels.metier(2)
      ..nom = 'Test'
      ..telephone = '60000777'
      ..zone = Referentiels.zone(1)
      ..consentement = true;

    test('un nouveau profil attend la validation', () {
      final a = app.inscription.inscrire(donnees());
      expect(a.estVisible(), isFalse);
      app.moderation.validerProfil(app.administrateur, a);
      expect(a.estVisible(), isTrue);
      expect(app.notifications.nonLues(a.id), 1);
    });
    test('refus puis renvoi', () {
      final a = app.inscription.inscrire(donnees());
      app.moderation.refuserProfil(app.administrateur, a, 'Profil en double');
      expect(a.statutProfil, StatutProfil.refuse);
      app.inscription.renvoyer(a);
      expect(app.moderation.enAttente(), contains(a));
    });
    test('consentement et numéro unique obligatoires', () {
      expect(() => app.inscription.inscrire(donnees()..consentement = false),
          regle('publication'));
      app.inscription.inscrire(donnees());
      expect(() => app.inscription.inscrire(donnees()), regle('déjà'));
    });
    test('deux signalements masquent un avis, ignorer le rétablit', () {
      final v = app.avis.publies(ali()).first;
      app.moderation.signaler(app.client, CibleType.avis, v.id, 'Publicité');
      expect(v.statut, StatutAvis.publie);
      expect(
          () => app.moderation
              .signaler(app.client, CibleType.avis, v.id, 'Publicité'),
          regle('déjà'));
      app.moderation.signaler(Client(id: 5), CibleType.avis, v.id, 'Publicité');
      expect(v.statut, StatutAvis.masque);
      app.moderation.traiterSignalement(
          app.moderation.ouverts(CibleType.avis, v.id), Decision.ignorer);
      expect(v.statut, StatutAvis.publie);
    });
    test('suspendre retire le profil des résultats', () {
      final g = app.moderation
          .groupes()
          .firstWhere((g) => g.first.cibleType == CibleType.profil);
      app.moderation.traiterSignalement(g, Decision.suspendre);
      expect(
          app.recherche
              .rechercher(null, app.lieu, rayonKm: 99)
              .any((r) => r.artisan.id == g.first.cibleId),
          isFalse);
    });
  });

  test('tout survit à un redémarrage', () {
    app.identifierClient('60000555', 'Taher');
    app.basculerFavori(ali());
    app.connecterArtisan(ali());
    app.disponibilites.activer(ali());
    final b = AppState(stockage, horloge: () => t);
    expect(b.client.nom, 'Taher');
    expect(b.favoris, {101});
    expect(b.artisan!.estDisponible(t), isTrue);
    expect(b.depots.avis.tous.length, app.depots.avis.tous.length);
  });

  test('la réinitialisation recharge la démonstration', () async {
    app.identifierClient('60000555', 'Taher');
    await app.reinitialiser();
    expect(app.client.verifie, isFalse);
    expect(app.depots.artisans.tous, isNotEmpty);
  });
}

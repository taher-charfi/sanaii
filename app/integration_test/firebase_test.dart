// Parcours complet sur les émulateurs Firebase (voir README). Ne jamais lancer
// sur la vraie base : le test s'arrête si EMULATEUR n'est pas défini.
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sanai3i/data/referentiels.dart';
import 'package:sanai3i/models/models.dart';
import 'package:sanai3i/repositories/stockage.dart';
import 'package:sanai3i/services/app_state.dart';
import 'package:sanai3i/services/firebase_service.dart';
import 'package:sanai3i/services/services.dart';

const hote = String.fromEnvironment('EMULATEUR');

Future<void> attendre(String quoi, bool Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  fail('délai dépassé : $quoi');
}

Future<String> dernierCode(String tel) async {
  final r = await (await HttpClient().getUrl(Uri.parse(
          'http://$hote:9099/emulator/v1/projects/sanai3i-e19cb/verificationCodes')))
      .close();
  final j = jsonDecode(await utf8.decodeStream(r)) as Map<String, dynamic>;
  return (j['verificationCodes'] as List)
      .lastWhere((c) => c['phoneNumber'] == '+216$tel')['code'] as String;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parcours partagé', (tester) async {
    await tester.runAsync(() async {
      expect(hote, isNotEmpty, reason: 'émulateurs requis');
      final service = (await ServiceFirebase.ouvrir())!;
      if (FirebaseAuth.instance.currentUser != null) {
        await FirebaseAuth.instance.signOut();
      }
      final app = AppState(StockageMemoire(), distant: service);
      final erreurs = <String>[];
      app.surErreur = erreurs.add;

      Future<void> pret() =>
          attendre('base prête', () => service.etat == EtatBase.pret);
      Future<void> entrer(String tel) async {
        await app.demanderCode(tel, surAuto: () {});
        expect(await app.verifierCode(tel, await dernierCode(tel)), isTrue);
        await pret();
      }

      Future<void> sortir() async {
        await service.deconnecter();
        await pret();
      }

      Future<void> envoye() =>
          FirebaseFirestore.instance.waitForPendingWrites();

      Artisan artisan(int id) => app.depots.artisans.parId(id)!;

      await pret();

      // L'équipe charge la démonstration.
      await entrer(ServiceFirebase.telEquipe);
      expect(app.estAdmin, isTrue);
      await app.reinitialiser();
      await attendre('artisans', () => app.depots.artisans.tous.length >= 23);
      expect(app.moderation.enAttente(), hasLength(3));
      expect(app.moderation.groupes(), hasLength(2));
      await sortir();
      expect(app.estAdmin, isFalse);

      // Visiteur : profils validés seulement.
      await attendre('validés', () => app.depots.artisans.tous.length == 20);
      expect(app.client.verifie, isFalse);
      app.contacts.enregistrerContact(app.client, artisan(101), Canal.appel);
      await envoye();

      // Mauvais code, puis bon code : le visiteur garde son contact.
      await app.demanderCode('60000555', surAuto: () {});
      expect(await app.verifierCode('60000555', '000000'), isFalse);
      final uid = service.uid;
      await entrer('60000555');
      expect(service.uid, uid);
      app.identifierClient('60000555', 'Taher');
      expect(app.contacts.duClient(app.client), hasLength(1));
      const notes = (ponctualite: 5, qualite: 4, respectPrix: 4);
      app.avis.publier(app.client, artisan(101), notes, 'Très bien');
      expect(() => app.avis.publier(app.client, artisan(101), notes, ''),
          throwsA(isA<RegleException>()));
      expect(() => app.avis.publier(app.client, artisan(102), notes, ''),
          throwsA(isA<RegleException>()));
      app.rendezVous.demander(app.client, artisan(101),
          DateTime.now().add(const Duration(days: 2)), 'matin');
      final cible = app.avis.publies(artisan(104)).first;
      app.moderation.signaler(
          app.client, CibleType.avis, cible.id, 'Publicité');
      app.moderation.signaler(
          app.client, CibleType.profil, 105, 'Faux profil');
      await envoye();
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(erreurs, isEmpty);
      expect(app.avis.deClient(app.client, artisan(101)), isNotNull);
      await sortir();

      // Deuxième signalement par un autre client : l'avis est masqué.
      await entrer('60000556');
      app.identifierClient('60000556', 'Ines');
      app.moderation.signaler(
          app.client, CibleType.avis, cible.id, 'Publicité');
      await attendre('avis masqué',
          () => app.avis.publies(artisan(104)).every((a) => a.id != cible.id));
      await envoye();
      await sortir();

      // Ali reçoit la demande, répond, se rend disponible.
      await entrer('60000101');
      app.connecterArtisan(app.inscription.parTelephone('60000101')!);
      await attendre(
          'demande reçue',
          () => app.rendezVous
              .pourArtisan(app.artisan!)
              .any((r) => r.nomClient == 'Taher'));
      await attendre('notification', () => app.notifications.nonLues(101) >= 2);
      final r = app.rendezVous
          .pourArtisan(app.artisan!)
          .firstWhere((r) => r.nomClient == 'Taher');
      app.rendezVous.repondre(r, true);
      app.disponibilites.activer(app.artisan!);
      app.avis.repondre(
          app.avis.publies(app.artisan!).firstWhere((a) => a.auteur == 'Taher'),
          'Merci');
      app.artisan!.description = 'Atelier ouvert';
      app.inscription.modifier(app.artisan!);
      await envoye();
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(erreurs, isEmpty);
      await sortir();
      expect(app.artisan, isNull);

      // Retour du client : le contact du visiteur rejoint son compte.
      app.contacts.enregistrerContact(app.client, artisan(102), Canal.whatsapp);
      await envoye();
      await entrer('60000555');
      expect(app.client.nom, 'Taher');
      await attendre('contacts réunis',
          () => app.contacts.duClient(app.client).length == 2);
      await attendre('acceptation annoncée',
          () => app.notifications.nonLues(app.client.id) == 1);
      expect(artisan(101).description, 'Atelier ouvert');
      expect(artisan(101).estDisponible(DateTime.now()), isTrue);
      app.avis.publier(app.client, artisan(102), notes, '');
      await envoye();
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(erreurs, isEmpty);
      await sortir();

      // Nouvel artisan, validé par l'équipe.
      await entrer('60000777');
      final neuf = app.inscription.inscrire(DonneesInscription()
        ..metier = Referentiels.metiers.first
        ..zone = Referentiels.zones.first
        ..nom = 'Nouveau'
        ..telephone = '60000777'
        ..consentement = true);
      app.connecterArtisan(neuf);
      await envoye();
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(app.artisan!.statutProfil, StatutProfil.enAttente);
      await sortir();
      expect(app.depots.artisans.parId(neuf.id), isNull);
      await entrer(ServiceFirebase.telEquipe);
      await attendre('profil à valider',
          () => app.depots.artisans.parId(neuf.id) != null);
      app.moderation.validerProfil(app.administrateur, artisan(neuf.id));
      for (final g in app.moderation.groupes()) {
        if (g.first.cibleId == cible.id) {
          app.moderation.traiterSignalement(g, Decision.ignorer);
        }
      }
      await envoye();
      await sortir();
      await attendre('avis rétabli',
          () => app.avis.publies(artisan(104)).any((a) => a.id == cible.id));
      await entrer('60000777');
      app.connecterArtisan(app.inscription.parTelephone('60000777')!);
      await attendre(
          'validation annoncée', () => app.notifications.nonLues(neuf.id) == 1);

      // Écriture interdite : refusée et signalée.
      artisan(102).nom = 'Piraté';
      app.depots.artisans.sauvegarder(artisan(102));
      await attendre('refus', () => erreurs.length == 1);
      await attendre('retour', () => artisan(102).nom != 'Piraté');
      await sortir();
      app.dispose();
    });
  }, timeout: const Timeout(Duration(minutes: 5)));
}

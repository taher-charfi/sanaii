import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/donnees_demo.dart';
import '../data/referentiels.dart';
import '../l10n/traductions.dart';
import '../models/models.dart';
import '../repositories/depots.dart';
import '../repositories/stockage.dart';
import 'firebase_service.dart';
import 'services.dart';

/// Contrôleur : session de l'utilisateur et accès aux services.
class AppState extends ChangeNotifier {
  AppState(Stockage stockage,
      {Emetteur? emetteur, Horloge? horloge, this.distant})
      : depots = Depots(stockage, partage: distant),
        horloge = horloge ?? DateTime.now {
    notifications =
        NotificationService(depots, this.horloge, emetteur, _traduire);
    auth = AuthService(this.horloge, (tel, code) {
      notifications.systeme(_traduire('Votre code Sanaï3i : {code}', {'code': code}));
    });
    recherche = RechercheService(depots, this.horloge);
    contacts = ContactService(depots, this.horloge);
    avis = AvisService(depots, this.horloge, notifications);
    rendezVous = RendezVousService(depots, this.horloge, notifications);
    inscription = InscriptionService(depots, this.horloge);
    disponibilites =
        DisponibiliteService(depots, this.horloge, notifications);
    moderation = ModerationService(depots, this.horloge, notifications);

    if (distant == null && depots.artisans.tous.isEmpty) {
      DonneesDemo.charger(depots, this.horloge());
    }
    _lireSession();
    if (distant == null) disponibilites.expirerEchues();
    depots.addListener(notifyListeners);
    distant?.demarrer(depots,
        surSession: _sessionChangee,
        surDonnees: _donneesRecues,
        surErreur: (m) => surErreur?.call(m));
  }

  final Depots depots;
  final Horloge horloge;

  /// `null` : données gardées sur ce téléphone.
  final ServiceFirebase? distant;

  /// Affiche une erreur survenue hors d'un écran.
  void Function(String message)? surErreur;
  final administrateur = Administrateur(id: 1, nom: 'Équipe Sanaï3i');

  late final NotificationService notifications;
  late final AuthService auth;
  late final RechercheService recherche;
  late final ContactService contacts;
  late final AvisService avis;
  late final RendezVousService rendezVous;
  late final InscriptionService inscription;
  late final DisponibiliteService disponibilites;
  late final ModerationService moderation;

  Timer? _planificateur;

  /// Onglet ouvert, conservé quand la langue change.
  int onglet = 0;
  Langue langue = Langue.fr;
  Lieu lieu = Lieu.deZone(Referentiels.zones.first);
  bool dispoSeulement = false;
  Set<int> favoris = {};
  int? artisanId;
  bool estAdmin = false;

  /// Contact en cours, pour proposer un avis au retour (E4).
  int? contactEnAttente;

  Client get client {
    final d = distant;
    final id = d?.idClient ?? DonneesDemo.idClientLocal;
    final connu = depots.clients.parId(id);
    if (connu != null) return connu;
    // Un artisan connecté a déjà confirmé son numéro.
    final a = d == null ? null : artisan;
    return a == null
        ? Client(id: id)
        : Client(id: id, telephone: a.telephone, nom: a.nom, verifie: true);
  }

  Artisan? get artisan =>
      artisanId == null ? null : depots.artisans.parId(artisanId!);

  DateTime get maintenant => horloge();

  String _traduire(String cle, Map<String, String> p) =>
      traduire(langue, cle, p);

  // --- Planificateur -----------------------------------------------------

  void demarrerPlanificateur() {
    _planificateur ??= Timer.periodic(const Duration(minutes: 1), (_) => tic());
  }

  void tic() {
    final a = artisan;
    final etaitActif = a?.disponibilite?.active ?? false;
    // Les autres profils expirent d'eux-mêmes : l'heure de fin fait foi.
    disponibilites.expirerEchues(seulement: distant == null ? null : [?a]);
    if (a != null && etaitActif && !a.disponibilite!.active) {
      disponibilites.prevenirExpiration(a);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _planificateur?.cancel();
    distant?.arreter();
    depots.removeListener(notifyListeners);
    super.dispose();
  }

  // --- Session -----------------------------------------------------------

  void changerLangue(Langue l) {
    langue = l;
    _sauver();
  }

  void changerOnglet(int i) {
    onglet = i;
    notifyListeners();
  }

  void changerLieu(Lieu l) {
    lieu = l;
    _sauver();
  }

  void changerDispoSeulement(bool v) {
    dispoSeulement = v;
    _sauver();
  }

  void basculerFavori(Artisan a) {
    favoris.contains(a.id) ? favoris.remove(a.id) : favoris.add(a.id);
    _sauver();
  }

  /// Renvoie le code à afficher en démonstration, ou `null` si un SMS part.
  Future<String?> demanderCode(String tel,
      {required VoidCallback surAuto}) async {
    final d = distant;
    if (d == null) return auth.demanderCode(tel);
    await d.demanderCode(tel, surAuto: surAuto);
    return null;
  }

  Future<bool> verifierCode(String tel, String? code) async =>
      distant?.verifierCode(code) ?? auth.verifierCode(tel, code ?? '');

  void _sessionChangee() {
    final d = distant!;
    estAdmin = d.estEquipe;
    final a = artisan;
    // Tant que les données arrivent, le profil ouvert est gardé.
    if (d.telephone == null || (a != null && a.telephone != d.telephone)) {
      artisanId = null;
    }
    _sauver();
  }

  void _donneesRecues() {
    final a = artisan;
    if (a != null && a.telephone != distant?.telephone) artisanId = null;
    _annoncerNouveautes();
    notifyListeners();
  }

  /// Sans serveur, chaque téléphone déduit ses notifications de ce qui a
  /// changé depuis sa dernière lecture.
  void _annoncerNouveautes() {
    if (distant == null || distant!.etat != EtatBase.pret) return;
    final a = artisan;
    if (a != null) {
      _annoncer(a, {
        'p${a.statutProfil.name}': switch (a.statutProfil) {
          StatutProfil.valide => (
              'Votre profil est validé. Les clients peuvent vous trouver.',
              const {}
            ),
          StatutProfil.refuse => (
              'Votre profil n\'a pas été validé. Motif : {motif}',
              {'motif': a.motifRefus}
            ),
          StatutProfil.suspendu => (
              'Votre profil est suspendu par l\'équipe Sanaï3i.',
              const {}
            ),
          StatutProfil.enAttente => null,
        },
        for (final r in rendezVous.pourArtisan(a))
          if (r.statut == StatutRdv.enAttente)
            'r${r.id}': (
              'Nouvelle demande de rendez-vous de {nom}.',
              {'nom': r.nomClient}
            ),
        for (final v in avis.publies(a))
          'a${v.id}': (
            '{nom} a laissé un avis sur votre travail.',
            {'nom': v.auteur}
          ),
      }, premiers: (cle) => cle.startsWith('r'), unSeul: 'p');
    }
    final c = client;
    if (!c.verifie) return;
    _annoncer(c, {
      for (final r in rendezVous.pourClient(c))
        if (r.statut != StatutRdv.enAttente)
          's${r.id}': (
            r.statut == StatutRdv.accepte
                ? '{nom} a accepté votre rendez-vous.'
                : '{nom} n\'est pas libre à ce créneau.',
            {'nom': depots.artisans.parId(r.artisanId)?.nom ?? ''}
          ),
    });
  }

  /// [premiers] : ce qui mérite une annonce dès la première lecture.
  /// [unSeul] : préfixe dont seule la dernière valeur est retenue.
  void _annoncer(Utilisateur u, Map<String, (String, Map<String, String>)?> etat,
      {bool Function(String)? premiers, String? unSeul}) {
    final cle = 'vus${u.id}';
    final brut = depots.stockage.lire(cle);
    final vus = brut == null
        ? <String>{}
        : (jsonDecode(brut) as List).cast<String>().toSet();
    final nouveaux = etat.keys.where((k) => !vus.contains(k)).toList();
    if (brut != null && nouveaux.isEmpty) return;
    if (unSeul != null && nouveaux.any((k) => k.startsWith(unSeul))) {
      vus.removeWhere((k) => k.startsWith(unSeul));
    }
    vus.addAll(nouveaux);
    // Écrit avant d'annoncer : une annonce redessine et repasse ici.
    depots.stockage.ecrire(cle, jsonEncode(vus.toList()));
    for (final k in nouveaux) {
      if (brut == null && !(premiers?.call(k) ?? false)) continue;
      if (etat[k] case (final message, final parametres)) {
        notifications.enregistrer(u, message, parametres);
      }
    }
  }

  void identifierClient(String telephone, String nom) {
    final c = client;
    // Un compte déjà connu garde son nom.
    if (distant == null || !c.verifie || c.nom.isEmpty) c.nom = nom.trim();
    c
      ..telephone = telephone
      ..marquerVerifie();
    depots.clients.sauvegarder(c);
  }

  void deconnecterClient() {
    if (distant != null) {
      _quitter();
      return;
    }
    depots.clients.sauvegarder(Client(id: DonneesDemo.idClientLocal));
  }

  void connecterArtisan(Artisan a) {
    artisanId = a.id;
    _sauver();
    _annoncerNouveautes();
  }

  void deconnecterArtisan() {
    artisanId = null;
    _sauver();
    if (distant != null) _quitter();
  }

  Future<void> _quitter() async {
    artisanId = null;
    estAdmin = false;
    contactEnAttente = null;
    try {
      await distant!.deconnecter();
    } catch (e) {
      debugPrint('déconnexion : $e');
    }
  }

  bool ouvrirAdmin(String code) {
    if (code != DonneesDemo.codeAdmin) return false;
    estAdmin = true;
    _sauver();
    return true;
  }

  void fermerAdmin() {
    estAdmin = false;
    _sauver();
    if (distant != null) _quitter();
  }

  Future<void> reinitialiser() async {
    if (distant case final d?) {
      await d.rechargerDemo(maintenant);
      return;
    }
    final l = langue;
    await depots.vider();
    DonneesDemo.charger(depots, maintenant);
    favoris = {};
    artisanId = null;
    estAdmin = false;
    contactEnAttente = null;
    dispoSeulement = false;
    lieu = Lieu.deZone(Referentiels.zones.first);
    langue = l;
    _sauver();
  }

  void _sauver() {
    depots.stockage.ecrire(
        'session',
        jsonEncode({
          'langue': langue.name,
          'zone': lieu.zone.id,
          'dispo': dispoSeulement,
          'favoris': favoris.toList(),
          'artisan': artisanId,
          'admin': estAdmin,
        }));
    notifyListeners();
  }

  void _lireSession() {
    final brut = depots.stockage.lire('session');
    if (brut == null) return;
    final j = jsonDecode(brut) as Map<String, dynamic>;
    langue = Langue.values.byName(j['langue'] as String);
    lieu = Lieu.deZone(Referentiels.zone(j['zone'] as int));
    dispoSeulement = j['dispo'] as bool;
    favoris = (j['favoris'] as List).cast<int>().toSet();
    artisanId = j['artisan'] as int?;
    estAdmin = j['admin'] as bool;
  }
}

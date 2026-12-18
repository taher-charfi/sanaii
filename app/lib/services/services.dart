import 'dart:math';

import '../models/models.dart';
import '../repositories/depots.dart';

export 'recherche_service.dart';

typedef Horloge = DateTime Function();

/// Règle métier non respectée. [message] est une clé de traduction.
class RegleException implements Exception {
  const RegleException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Affiche une notification système ; remplaçable par FCM.
abstract interface class Emetteur {
  Future<void> emettre(String titre, String corps);
}

class NotificationService {
  NotificationService(this._d, this._h, this._emetteur, this._traduire);
  final Depots _d;
  final Horloge _h;
  final Emetteur? _emetteur;
  final String Function(String, Map<String, String>) _traduire;

  /// Prévient un autre utilisateur. Avec la base partagée, c'est son propre
  /// téléphone qui détecte le changement (`AppState`).
  void notifier(Utilisateur destinataire, String message,
      [Map<String, String> parametres = const {}]) {
    if (_d.partage == null) enregistrer(destinataire, message, parametres);
  }

  void enregistrer(Utilisateur destinataire, String message,
      [Map<String, String> parametres = const {}]) {
    _d.notifications.sauvegarder(NotificationApp(
      id: _d.notifications.prochainId(),
      destinataireId: destinataire.id,
      message: message,
      parametres: parametres,
      date: _h(),
    ));
    _emetteur?.emettre(
        destinataire is Artisan ? 'Sanaï3i · ${destinataire.nom}' : 'Sanaï3i',
        _traduire(message, parametres));
  }

  void systeme(String corps) => _emetteur?.emettre('Sanaï3i', corps);

  List<NotificationApp> pour(int id) =>
      _d.notifications.tous.where((n) => n.destinataireId == id).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  int nonLues(int id) => pour(id).where((n) => !n.lue).length;

  void toutLire(int id) {
    final liste = pour(id).where((n) => !n.lue).toList();
    if (liste.isEmpty) return;
    for (final n in liste) {
      n.lue = true;
    }
    _d.notifications.sauvegarderTous(liste);
  }
}

class AuthService {
  AuthService(this._h, this._envoyerSms, {Random? alea})
      : _alea = alea ?? Random.secure();
  final Horloge _h;

  /// Simulé en V1 : le code arrive par notification locale.
  final void Function(String telephone, String code) _envoyerSms;
  final Random _alea;

  static const validite = Duration(minutes: 5);
  static const delaiRenvoi = Duration(seconds: 45);
  static const essaisMax = 5;

  final _codes = <String, ({String code, DateTime expire})>{};
  final _essais = <String, int>{};

  static final _format = RegExp(r'^[2-9]\d{7}$');
  static bool telephoneValide(String t) => _format.hasMatch(t);

  bool estVerifie(Client c) => c.estIdentifie();

  String demanderCode(String telephone) {
    if (!telephoneValide(telephone)) {
      throw const RegleException('Saisissez un numéro à 8 chiffres.');
    }
    final code = (100000 + _alea.nextInt(900000)).toString();
    _codes[telephone] = (code: code, expire: _h().add(validite));
    _essais[telephone] = 0;
    _envoyerSms(telephone, code);
    return code;
  }

  bool verifierCode(String telephone, String code) {
    final attendu = _codes[telephone];
    if (attendu == null || _h().isAfter(attendu.expire)) {
      throw const RegleException('Ce code a expiré. Demandez-en un nouveau.');
    }
    final essais = (_essais[telephone] ?? 0) + 1;
    _essais[telephone] = essais;
    if (essais > essaisMax) {
      throw const RegleException('Trop d\'essais. Demandez un nouveau code.');
    }
    if (attendu.code != code) return false;
    _codes.remove(telephone);
    return true;
  }
}

class ContactService {
  ContactService(this._d, this._h);
  final Depots _d;
  final Horloge _h;

  ContactEvent enregistrerContact(Client client, Artisan artisan, Canal canal) {
    final c = ContactEvent(
      id: _d.contacts.prochainId(),
      canal: canal,
      date: _h(),
      clientId: client.id,
      artisanId: artisan.id,
    );
    _d.contacts.sauvegarder(c);
    return c;
  }

  void annuler(ContactEvent c) => _d.contacts.supprimer(c.id);

  void definirIssue(ContactEvent c, IssueContact issue) {
    c.issue = issue;
    _d.contacts.sauvegarder(c);
  }

  List<ContactEvent> duClient(Client c) =>
      _d.contacts.tous.where((e) => e.clientId == c.id).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  int compterContacts(Artisan a, Duration periode, {Canal? canal}) {
    final limite = _h().subtract(periode);
    return _d.contacts.tous
        .where((e) =>
            e.artisanId == a.id &&
            e.date.isAfter(limite) &&
            (canal == null || e.canal == canal))
        .length;
  }

  /// Contacts par tranche de 7 jours, de la plus ancienne à la plus récente.
  List<int> parSemaine(Artisan a, {int semaines = 4}) {
    final t = _h();
    final res = List.filled(semaines, 0);
    for (final e in _d.contacts.tous.where((e) => e.artisanId == a.id)) {
      final i = t.difference(e.date).inDays ~/ 7;
      if (i >= 0 && i < semaines) res[semaines - 1 - i]++;
    }
    return res;
  }
}

class AvisService {
  AvisService(this._d, this._h, this._notifications);
  final Depots _d;
  final Horloge _h;
  final NotificationService _notifications;

  static const longueurMax = 300;

  List<Avis> publies(Artisan a) => _d.avis.tous
      .where((v) => v.artisanId == a.id && v.statut == StatutAvis.publie)
      .toList()
    ..sort((x, y) => y.date.compareTo(x.date));

  Avis? deClient(Client c, Artisan a) => _d.avis.tous
      .where((v) => v.clientId == c.id && v.artisanId == a.id)
      .firstOrNull;

  /// Il faut un contact abouti ou un rendez-vous accepté.
  bool aContacte(Client c, Artisan a) =>
      _d.contacts.tous.any((e) =>
          e.clientId == c.id &&
          e.artisanId == a.id &&
          e.issue != IssueContact.nonJoint) ||
      _d.rendezVous.tous.any((r) =>
          r.clientId == c.id &&
          r.artisanId == a.id &&
          r.statut == StatutRdv.accepte);

  bool peutNoter(Client c, Artisan a) =>
      aContacte(c, a) && deClient(c, a) == null;

  Avis publier(Client client, Artisan artisan,
      ({int ponctualite, int qualite, int respectPrix}) notes,
      String commentaire) {
    if (!client.estIdentifie()) {
      throw const RegleException('Confirmez d\'abord votre numéro.');
    }
    if (client.telephone == artisan.telephone) {
      throw const RegleException('Vous ne pouvez pas noter votre profil.');
    }
    if (!aContacte(client, artisan)) {
      throw const RegleException(
          'Contactez cet artisan avant de laisser un avis.');
    }
    if (deClient(client, artisan) != null) {
      throw const RegleException('Vous avez déjà noté cet artisan.');
    }
    for (final n in [notes.ponctualite, notes.qualite, notes.respectPrix]) {
      if (n < 1 || n > 5) {
        throw const RegleException('Notez les trois critères.');
      }
    }
    final texte = commentaire.trim();
    if (texte.length > longueurMax) {
      throw const RegleException('Le commentaire est trop long.');
    }
    final avis = Avis(
      id: _d.avis.prochainId(),
      clientId: client.id,
      auteur: client.getNomAffiche(),
      artisanId: artisan.id,
      ponctualite: notes.ponctualite,
      qualite: notes.qualite,
      respectPrix: notes.respectPrix,
      commentaire: texte,
      date: _h(),
    );
    _d.avis.sauvegarder(avis);
    _notifications.notifier(artisan, '{nom} a laissé un avis sur votre travail.',
        {'nom': client.getNomAffiche()});
    return avis;
  }

  void repondre(Avis a, String reponse) {
    a.reponse = reponse.trim();
    _d.avis.sauvegarder(a);
  }

  ({double ponctualite, double qualite, double prix, double globale, int nombre})
      synthese(Artisan artisan) {
    final l = publies(artisan);
    double moyenne(int Function(Avis) f) =>
        l.isEmpty ? 0 : l.map(f).reduce((a, b) => a + b) / l.length;
    return (
      ponctualite: moyenne((a) => a.ponctualite),
      qualite: moyenne((a) => a.qualite),
      prix: moyenne((a) => a.respectPrix),
      globale: artisan.noteMoyenne(l),
      nombre: l.length,
    );
  }
}

class RendezVousService {
  RendezVousService(this._d, this._h, this._notifications);
  final Depots _d;
  final Horloge _h;
  final NotificationService _notifications;

  /// Clé -> libellé à traduire.
  static const creneaux = {
    'matin': 'Matin, 8 h à 12 h',
    'apresMidi': 'Après-midi, 13 h à 17 h',
    'soir': 'Soir, 17 h à 20 h',
  };

  RendezVous demander(
      Client client, Artisan artisan, DateTime date, String creneau,
      {String besoin = ''}) {
    if (!client.estIdentifie()) {
      throw const RegleException('Confirmez d\'abord votre numéro.');
    }
    final t = _h();
    if (date.isBefore(DateTime(t.year, t.month, t.day))) {
      throw const RegleException('Choisissez une date à venir.');
    }
    final enCours = _d.rendezVous.tous.any((r) =>
        r.clientId == client.id &&
        r.artisanId == artisan.id &&
        r.statut == StatutRdv.enAttente);
    if (enCours) {
      throw const RegleException(
          'Une demande est déjà en attente chez cet artisan.');
    }
    final r = RendezVous(
      id: _d.rendezVous.prochainId(),
      clientId: client.id,
      nomClient: client.getNomAffiche(),
      artisanId: artisan.id,
      date: date,
      creneau: creneau,
      besoin: besoin.trim(),
    );
    _d.rendezVous.sauvegarder(r);
    _notifications.notifier(artisan, 'Nouvelle demande de rendez-vous de {nom}.',
        {'nom': client.getNomAffiche()});
    return r;
  }

  void repondre(RendezVous r, bool accepte) {
    if (r.statut != StatutRdv.enAttente) return;
    accepte ? r.accepter() : r.refuser();
    _d.rendezVous.sauvegarder(r);
    final client = _d.clients.parId(r.clientId);
    final artisan = _d.artisans.parId(r.artisanId);
    if (client != null && artisan != null) {
      _notifications.notifier(
          client,
          accepte
              ? '{nom} a accepté votre rendez-vous.'
              : '{nom} n\'est pas libre à ce créneau.',
          {'nom': artisan.nom});
    }
  }

  List<RendezVous> pourArtisan(Artisan a) =>
      _d.rendezVous.tous.where((r) => r.artisanId == a.id).toList()
        ..sort((x, y) => x.date.compareTo(y.date));

  List<RendezVous> pourClient(Client c) =>
      _d.rendezVous.tous.where((r) => r.clientId == c.id).toList()
        ..sort((x, y) => y.date.compareTo(x.date));
}

/// Réponses collectées sur E7 et E8.
class DonneesInscription {
  Metier? metier;
  String nom = '';
  String telephone = '';
  Zone? zone;
  int rayonKm = 10;
  bool whatsapp = true;
  bool consentement = false;
  String description = '';
  List<String> specialites = [];
  List<String> photos = [];
  List<Prestation> prestations = [];
}

class InscriptionService {
  InscriptionService(this._d, this._h);
  final Depots _d;
  final Horloge _h;

  Artisan? parTelephone(String t) =>
      _d.artisans.tous.where((a) => a.telephone == t).firstOrNull;

  Artisan inscrire(DonneesInscription s) {
    if (s.metier == null || s.zone == null || s.nom.trim().length < 2) {
      throw const RegleException('Complétez le métier, le nom et la zone.');
    }
    if (!AuthService.telephoneValide(s.telephone)) {
      throw const RegleException('Saisissez un numéro à 8 chiffres.');
    }
    if (!s.consentement) {
      throw const RegleException(
          'Acceptez la publication de votre numéro pour continuer.');
    }
    if (parTelephone(s.telephone) != null) {
      throw const RegleException(
          'Ce numéro a déjà un profil. Connectez-vous.');
    }
    final a = Artisan(
      // Base partagée : un profil par numéro, garanti par les règles.
      id: _d.partage != null
          ? int.parse(s.telephone)
          : max(_d.artisans.prochainId(), 101),
      telephone: s.telephone,
      nom: s.nom.trim(),
      metier: s.metier!,
      zone: s.zone!,
      rayonKm: s.rayonKm,
      whatsapp: s.whatsapp,
      description: s.description.trim(),
      specialites: [...s.specialites],
      photos: [...s.photos],
      prestations: [...s.prestations],
      inscritLe: _h(),
    );
    _d.artisans.sauvegarder(a);
    return a;
  }

  void modifier(Artisan a) => _d.artisans.sauvegarder(a);

  /// Après un refus, l'artisan corrige son profil et le renvoie.
  void renvoyer(Artisan a) {
    a.changerStatut(StatutProfil.enAttente);
    a.motifRefus = '';
    _d.artisans.sauvegarder(a);
  }
}

class DisponibiliteService {
  DisponibiliteService(this._d, this._h, this._notifications);
  final Depots _d;
  final Horloge _h;
  final NotificationService _notifications;

  Disponibilite activer(Artisan a) {
    if (!a.estVisible()) {
      throw const RegleException(
          'Votre profil doit être validé avant d\'activer ce statut.');
    }
    final dispo = a.disponibilite ?? Disponibilite.depuis(_h());
    dispo.renouveler(_h());
    a.disponibilite = dispo;
    _d.artisans.sauvegarder(a);
    return dispo;
  }

  void desactiver(Artisan a) {
    a.disponibilite?.desactiver();
    _d.artisans.sauvegarder(a);
  }

  /// Appelée chaque minute par le planificateur de l'application.
  int expirerEchues({List<Artisan>? seulement}) {
    final t = _h();
    final echues = (seulement ?? _d.artisans.tous).where((a) {
      final d = a.disponibilite;
      return d != null && d.active && !d.estActive(t);
    }).toList();
    for (final a in echues) {
      a.disponibilite!.desactiver();
    }
    if (echues.isNotEmpty) _d.artisans.sauvegarderTous(echues);
    return echues.length;
  }

  /// Prévient l'artisan dont le statut vient d'expirer.
  void prevenirExpiration(Artisan a) => _notifications.enregistrer(a,
      'Votre statut « Disponible maintenant » a expiré. Réactivez-le si besoin.');
}

class ModerationService {
  ModerationService(this._d, this._h, this._notifications);
  final Depots _d;
  final Horloge _h;
  final NotificationService _notifications;

  /// À partir de deux signalements, un avis est masqué en attendant l'équipe.
  static const seuilMasquage = 2;

  static const motifsProfil = [
    'Disponibilité trompeuse',
    'Numéro injoignable',
    'Faux profil',
    'Comportement inapproprié',
  ];
  static const motifsAvis = [
    'Propos injurieux',
    'Avis mensonger',
    'Publicité',
  ];

  Signalement signaler(
      Client client, CibleType type, int cibleId, String motif) {
    final deja = _d.signalements.tous.any((s) =>
        s.cibleType == type &&
        s.cibleId == cibleId &&
        s.clientId == client.id &&
        // Base partagée : un seul signalement par client, même traité.
        (_d.partage != null || s.statut == StatutSignalement.ouvert));
    if (deja) {
      throw const RegleException('Vous avez déjà envoyé ce signalement.');
    }
    final s = Signalement(
      id: _d.signalements.prochainId(),
      clientId: client.id,
      cibleType: type,
      cibleId: cibleId,
      motif: motif,
      date: _h(),
    );
    _d.signalements.sauvegarder(s);
    // Base partagée : le compteur de l'avis décide, sous contrôle des règles.
    if (_d.partage == null &&
        type == CibleType.avis &&
        ouverts(type, cibleId).length >= seuilMasquage) {
      final avis = _d.avis.parId(cibleId);
      if (avis != null) {
        avis.masquer();
        _d.avis.sauvegarder(avis);
      }
    }
    return s;
  }

  List<Signalement> ouverts(CibleType type, int cibleId) => _d.signalements.tous
      .where((s) =>
          s.statut == StatutSignalement.ouvert &&
          s.cibleType == type &&
          s.cibleId == cibleId)
      .toList();

  /// Un groupe par profil ou avis signalé.
  List<List<Signalement>> groupes() {
    final m = <String, List<Signalement>>{};
    for (final s in _d.signalements.tous
        .where((s) => s.statut == StatutSignalement.ouvert)) {
      (m['${s.cibleType.name}${s.cibleId}'] ??= []).add(s);
    }
    return m.values.toList();
  }

  List<Artisan> enAttente() => _d.artisans.tous
      .where((a) => a.statutProfil == StatutProfil.enAttente)
      .toList()
    ..sort((a, b) => a.inscritLe.compareTo(b.inscritLe));

  void validerProfil(Administrateur admin, Artisan a) {
    admin.validerProfil(a);
    _d.artisans.sauvegarder(a);
    _notifications.notifier(
        a, 'Votre profil est validé. Les clients peuvent vous trouver.');
  }

  void refuserProfil(Administrateur admin, Artisan a, String motif) {
    admin.refuserProfil(a, motif);
    _d.artisans.sauvegarder(a);
    _notifications.notifier(
        a, 'Votre profil n\'a pas été validé. Motif : {motif}', {'motif': motif});
  }

  void traiterSignalement(List<Signalement> groupe, Decision decision) {
    final premier = groupe.first;
    if (premier.cibleType == CibleType.avis) {
      final avis = _d.avis.parId(premier.cibleId);
      if (avis != null) {
        avis.statut = decision == Decision.masquer
            ? StatutAvis.masque
            : StatutAvis.publie;
        _d.avis.sauvegarder(avis);
      }
    } else if (decision == Decision.suspendre) {
      final a = _d.artisans.parId(premier.cibleId);
      if (a != null) {
        a.changerStatut(StatutProfil.suspendu);
        _d.artisans.sauvegarder(a);
        _notifications.notifier(
            a, 'Votre profil est suspendu par l\'équipe Sanaï3i.');
      }
    }
    for (final s in groupe) {
      s.cloturer(decision);
    }
    _d.signalements.sauvegarderTous(groupe);
  }
}

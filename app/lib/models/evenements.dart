import 'enregistrable.dart';
import 'enums.dart';

class ContactEvent implements Enregistrable {
  ContactEvent({
    required this.id,
    required this.canal,
    required this.date,
    required this.clientId,
    required this.artisanId,
    this.issue = IssueContact.inconnue,
  });

  @override
  final int id;
  final Canal canal;
  final DateTime date;
  final int clientId;
  final int artisanId;
  IssueContact issue;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'canal': canal.name,
        'date': date.toIso8601String(),
        'clientId': clientId,
        'artisanId': artisanId,
        'issue': issue.name,
      };

  factory ContactEvent.fromJson(Map<String, dynamic> j) => ContactEvent(
        id: j['id'] as int,
        canal: Canal.values.byName(j['canal'] as String),
        date: DateTime.parse(j['date'] as String),
        clientId: j['clientId'] as int,
        artisanId: j['artisanId'] as int,
        issue: IssueContact.values.byName(j['issue'] as String),
      );
}

/// Simple demande : date, créneau, acceptée ou refusée.
class RendezVous implements Enregistrable {
  RendezVous({
    required this.id,
    required this.clientId,
    required this.nomClient,
    required this.artisanId,
    required this.date,
    required this.creneau,
    this.besoin = '',
    this.statut = StatutRdv.enAttente,
  });

  @override
  final int id;
  final int clientId;
  final String nomClient;
  final int artisanId;
  final DateTime date;

  /// Clé d'un créneau, voir `RendezVousService.creneaux`.
  final String creneau;
  final String besoin;
  StatutRdv statut;

  void accepter() => statut = StatutRdv.accepte;
  void refuser() => statut = StatutRdv.refuse;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'nomClient': nomClient,
        'artisanId': artisanId,
        'date': date.toIso8601String(),
        'creneau': creneau,
        'besoin': besoin,
        'statut': statut.name,
      };

  factory RendezVous.fromJson(Map<String, dynamic> j) => RendezVous(
        id: j['id'] as int,
        clientId: j['clientId'] as int,
        nomClient: j['nomClient'] as String,
        artisanId: j['artisanId'] as int,
        date: DateTime.parse(j['date'] as String),
        creneau: j['creneau'] as String,
        besoin: j['besoin'] as String,
        statut: StatutRdv.values.byName(j['statut'] as String),
      );
}

class Signalement implements Enregistrable {
  Signalement({
    required this.id,
    required this.clientId,
    required this.cibleType,
    required this.cibleId,
    required this.motif,
    required this.date,
    this.statut = StatutSignalement.ouvert,
    this.decision,
  });

  @override
  final int id;
  final int clientId;
  final CibleType cibleType;
  final int cibleId;
  final String motif;
  final DateTime date;
  StatutSignalement statut;
  Decision? decision;

  void cloturer(Decision d) {
    decision = d;
    statut = StatutSignalement.traite;
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'cibleType': cibleType.name,
        'cibleId': cibleId,
        'motif': motif,
        'date': date.toIso8601String(),
        'statut': statut.name,
        'decision': decision?.name,
      };

  factory Signalement.fromJson(Map<String, dynamic> j) => Signalement(
        id: j['id'] as int,
        clientId: j['clientId'] as int,
        cibleType: CibleType.values.byName(j['cibleType'] as String),
        cibleId: j['cibleId'] as int,
        motif: j['motif'] as String,
        date: DateTime.parse(j['date'] as String),
        statut: StatutSignalement.values.byName(j['statut'] as String),
        decision: j['decision'] == null
            ? null
            : Decision.values.byName(j['decision'] as String),
      );
}

/// Message conservé dans l'application pour un client ou un artisan.
class NotificationApp implements Enregistrable {
  NotificationApp({
    required this.id,
    required this.destinataireId,
    required this.message,
    required this.parametres,
    required this.date,
    this.lue = false,
  });

  @override
  final int id;
  final int destinataireId;

  /// Clé de traduction, complétée par [parametres] à l'affichage.
  final String message;
  final Map<String, String> parametres;
  final DateTime date;
  bool lue;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'destinataireId': destinataireId,
        'message': message,
        'parametres': parametres,
        'date': date.toIso8601String(),
        'lue': lue,
      };

  factory NotificationApp.fromJson(Map<String, dynamic> j) => NotificationApp(
        id: j['id'] as int,
        destinataireId: j['destinataireId'] as int,
        message: j['message'] as String,
        parametres: (j['parametres'] as Map).cast<String, String>(),
        date: DateTime.parse(j['date'] as String),
        lue: j['lue'] as bool,
      );
}

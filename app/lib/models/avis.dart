import 'enregistrable.dart';
import 'enums.dart';

class Avis implements Enregistrable {
  Avis({
    required this.id,
    required this.clientId,
    required this.auteur,
    required this.artisanId,
    required this.ponctualite,
    required this.qualite,
    required this.respectPrix,
    this.commentaire = '',
    required this.date,
    this.statut = StatutAvis.publie,
    this.reponse = '',
  });

  @override
  final int id;
  final int clientId;
  final String auteur;
  final int artisanId;
  final int ponctualite;
  final int qualite;
  final int respectPrix;
  final String commentaire;
  final DateTime date;
  StatutAvis statut;
  String reponse;

  double noteGlobale() => (ponctualite + qualite + respectPrix) / 3;

  void masquer() => statut = StatutAvis.masque;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'auteur': auteur,
        'artisanId': artisanId,
        'ponctualite': ponctualite,
        'qualite': qualite,
        'respectPrix': respectPrix,
        'commentaire': commentaire,
        'date': date.toIso8601String(),
        'statut': statut.name,
        'reponse': reponse,
      };

  factory Avis.fromJson(Map<String, dynamic> j) => Avis(
        id: j['id'] as int,
        clientId: j['clientId'] as int,
        auteur: j['auteur'] as String,
        artisanId: j['artisanId'] as int,
        ponctualite: j['ponctualite'] as int,
        qualite: j['qualite'] as int,
        respectPrix: j['respectPrix'] as int,
        commentaire: j['commentaire'] as String,
        date: DateTime.parse(j['date'] as String),
        statut: StatutAvis.values.byName(j['statut'] as String),
        reponse: j['reponse'] as String,
      );
}

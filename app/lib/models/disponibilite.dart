/// « Disponible maintenant » : le statut ne dure jamais plus de 24 h.
class Disponibilite {
  Disponibilite({required this.debut, required this.fin, this.active = true});

  static const duree = Duration(hours: 24);

  factory Disponibilite.depuis(DateTime debut) =>
      Disponibilite(debut: debut, fin: debut.add(duree));

  DateTime debut;
  DateTime fin;
  bool active;

  bool estActive(DateTime t) => active && t.isBefore(fin);

  Duration restante(DateTime t) =>
      estActive(t) ? fin.difference(t) : Duration.zero;

  /// Part des 24 h encore disponible, entre 0 et 1.
  double fraction(DateTime t) =>
      (restante(t).inSeconds / duree.inSeconds).clamp(0.0, 1.0);

  void renouveler(DateTime t) {
    debut = t;
    fin = t.add(duree);
    active = true;
  }

  void desactiver() => active = false;

  Map<String, dynamic> toJson() => {
        'debut': debut.toIso8601String(),
        'fin': fin.toIso8601String(),
        'active': active,
      };

  factory Disponibilite.fromJson(Map<String, dynamic> j) => Disponibilite(
        debut: DateTime.parse(j['debut'] as String),
        fin: DateTime.parse(j['fin'] as String),
        active: j['active'] as bool,
      );
}

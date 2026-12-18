import '../data/referentiels.dart';
import 'avis.dart';
import 'disponibilite.dart';
import 'enregistrable.dart';
import 'enums.dart';
import 'metier.dart';
import 'zone.dart';

abstract class Utilisateur implements Enregistrable {
  Utilisateur({
    required this.id,
    required this.telephone,
    required this.nom,
    this.langue = Langue.fr,
  });

  @override
  final int id;

  /// Huit chiffres, sans l'indicatif +216.
  String telephone;
  String nom;
  Langue langue;

  String getNomAffiche() => nom;
}

/// Un visiteur est un client dont [verifie] vaut faux.
class Client extends Utilisateur {
  Client({
    required super.id,
    super.telephone = '',
    super.nom = '',
    super.langue,
    this.verifie = false,
  });

  bool verifie;

  void marquerVerifie() => verifie = true;
  bool estIdentifie() => verifie;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'telephone': telephone,
        'nom': nom,
        'langue': langue.name,
        'verifie': verifie,
      };

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        id: j['id'] as int,
        telephone: j['telephone'] as String,
        nom: j['nom'] as String,
        langue: Langue.values.byName(j['langue'] as String),
        verifie: j['verifie'] as bool,
      );
}

/// Ligne « dès … DT » du profil (écran E8).
class Prestation {
  const Prestation(this.libelle, this.prix);
  final String libelle;
  final int prix;
}

class Artisan extends Utilisateur {
  Artisan({
    required super.id,
    required super.telephone,
    required super.nom,
    super.langue,
    required this.metier,
    required this.zone,
    required this.inscritLe,
    this.titre = '',
    this.description = '',
    this.whatsapp = true,
    this.rayonKm = 10,
    List<String>? specialites,
    List<String>? photos,
    List<Prestation>? prestations,
    this.statutProfil = StatutProfil.enAttente,
    this.motifRefus = '',
    this.disponibilite,
    double? latitude,
    double? longitude,
  })  : specialites = specialites ?? [],
        photos = photos ?? [],
        prestations = prestations ?? [],
        latitude = latitude ?? zone.latitude,
        longitude = longitude ?? zone.longitude;

  Metier metier;
  Zone zone;
  DateTime inscritLe;

  /// Intitulé libre, ex. « Garage auto ». Vide : nom du métier.
  String titre;
  String description;
  bool whatsapp;
  int rayonKm;
  List<String> specialites;

  /// Images encodées en base64, ou « demo:n » pour les données d'exemple.
  List<String> photos;
  List<Prestation> prestations;
  StatutProfil statutProfil;
  String motifRefus;
  Disponibilite? disponibilite;
  double latitude;
  double longitude;

  /// Plus petit prix annoncé ; nul si l'artisan n'en a pas indiqué.
  double? get prixIndicatif => prestations.isEmpty
      ? null
      : prestations
          .map((p) => p.prix)
          .reduce((a, b) => a < b ? a : b)
          .toDouble();

  bool estVisible() => statutProfil == StatutProfil.valide;

  bool estDisponible(DateTime t) =>
      estVisible() && (disponibilite?.estActive(t) ?? false);

  void changerStatut(StatutProfil s) {
    statutProfil = s;
    if (s != StatutProfil.valide) disponibilite?.desactiver();
  }

  /// Moyenne des notes globales des avis publiés.
  double noteMoyenne(Iterable<Avis> avis) {
    final publies =
        avis.where((a) => a.artisanId == id && a.statut == StatutAvis.publie);
    if (publies.isEmpty) return 0;
    return publies.map((a) => a.noteGlobale()).reduce((a, b) => a + b) /
        publies.length;
  }

  double distanceKm(double lat, double lon) =>
      Zone.distanceEntre(latitude, longitude, lat, lon);

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'telephone': telephone,
        'nom': nom,
        'langue': langue.name,
        'metier': metier.id,
        'zone': zone.id,
        'inscritLe': inscritLe.toIso8601String(),
        'titre': titre,
        'description': description,
        'whatsapp': whatsapp,
        'rayonKm': rayonKm,
        'specialites': specialites,
        'photos': photos,
        'prestations': [
          for (final p in prestations) {'libelle': p.libelle, 'prix': p.prix}
        ],
        'statutProfil': statutProfil.name,
        'motifRefus': motifRefus,
        'disponibilite': disponibilite?.toJson(),
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Artisan.fromJson(Map<String, dynamic> j) => Artisan(
        id: j['id'] as int,
        telephone: j['telephone'] as String,
        nom: j['nom'] as String,
        langue: Langue.values.byName(j['langue'] as String),
        metier: Referentiels.metier(j['metier'] as int),
        zone: Referentiels.zone(j['zone'] as int),
        inscritLe: DateTime.parse(j['inscritLe'] as String),
        titre: j['titre'] as String,
        description: j['description'] as String,
        whatsapp: j['whatsapp'] as bool,
        rayonKm: j['rayonKm'] as int,
        specialites: (j['specialites'] as List).cast<String>(),
        photos: (j['photos'] as List).cast<String>(),
        prestations: [
          for (final p in j['prestations'] as List)
            Prestation(p['libelle'] as String, p['prix'] as int)
        ],
        statutProfil: StatutProfil.values.byName(j['statutProfil'] as String),
        motifRefus: j['motifRefus'] as String,
        disponibilite: j['disponibilite'] == null
            ? null
            : Disponibilite.fromJson(
                j['disponibilite'] as Map<String, dynamic>),
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
      );
}

class Administrateur extends Utilisateur {
  Administrateur({required super.id, super.telephone = '', super.nom = ''});

  void validerProfil(Artisan a) => a.changerStatut(StatutProfil.valide);

  void refuserProfil(Artisan a, String motif) {
    a.changerStatut(StatutProfil.refuse);
    a.motifRefus = motif;
  }

  @override
  Map<String, dynamic> toJson() => {'id': id, 'nom': nom};
}

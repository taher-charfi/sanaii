import '../models/metier.dart';
import '../models/zone.dart';

/// Métiers et zones proposés par l'application (Grand Tunis).
abstract final class Referentiels {
  static const metiers = [
    Metier(id: 1, nom: 'Mécanicien', icone: 'auto'),
    Metier(id: 2, nom: 'Plombier', icone: 'eau'),
    Metier(id: 3, nom: 'Électricien', icone: 'eclair'),
    Metier(id: 4, nom: 'Menuisier', icone: 'bois'),
    Metier(id: 5, nom: 'Peintre', icone: 'peinture'),
    Metier(id: 6, nom: 'Serrurier', icone: 'cle'),
    Metier(id: 7, nom: 'Climatisation', icone: 'froid'),
    Metier(id: 8, nom: 'Maçon', icone: 'mur'),
    Metier(id: 9, nom: 'Électroménager', icone: 'machine'),
  ];

  static const zones = [
    Zone(id: 1, nom: 'Ariana', latitude: 36.8625, longitude: 10.1956),
    Zone(id: 2, nom: 'El Ghazala', latitude: 36.8930, longitude: 10.1870),
    Zone(id: 3, nom: 'Ennasr', latitude: 36.8570, longitude: 10.1600),
    Zone(id: 4, nom: 'El Menzah', latitude: 36.8400, longitude: 10.1750),
    Zone(id: 5, nom: 'Tunis Centre', latitude: 36.8008, longitude: 10.1800),
    Zone(id: 6, nom: 'Le Bardo', latitude: 36.8092, longitude: 10.1400),
    Zone(id: 7, nom: 'La Manouba', latitude: 36.8080, longitude: 10.0970),
    Zone(id: 8, nom: 'La Soukra', latitude: 36.8760, longitude: 10.2500),
    Zone(id: 9, nom: 'La Marsa', latitude: 36.8782, longitude: 10.3247),
    Zone(id: 10, nom: 'Carthage', latitude: 36.8545, longitude: 10.3306),
    Zone(id: 11, nom: 'Ben Arous', latitude: 36.7531, longitude: 10.2189),
    Zone(id: 12, nom: 'Mégrine', latitude: 36.7690, longitude: 10.2330),
    Zone(id: 13, nom: 'Ezzahra', latitude: 36.7440, longitude: 10.3080),
  ];

  static Metier metier(int id) => metiers.firstWhere((m) => m.id == id);
  static Zone zone(int id) => zones.firstWhere((z) => z.id == id);

  static Zone zoneLaPlusProche(double lat, double lon) {
    final triees = [...zones]..sort((a, b) =>
        Zone.distanceEntre(a.latitude, a.longitude, lat, lon).compareTo(
            Zone.distanceEntre(b.latitude, b.longitude, lat, lon)));
    return triees.first;
  }

  static const specialites = <int, List<String>>{
    1: ['Moteur', 'Freins', 'Électricité auto', 'Dépannage sur place'],
    2: ['Fuite', 'Chauffe-eau', 'Débouchage', 'Sanitaires'],
    3: ['Panne générale', 'Tableau électrique', 'Éclairage', 'Prises'],
    4: ['Cuisine', 'Portes', 'Réparation de meubles', 'Placards'],
    5: ['Intérieur', 'Façade', 'Enduit', 'Étanchéité'],
    6: ['Porte claquée', 'Changement de serrure', 'Blindage'],
    7: ['Installation', 'Entretien', 'Recharge de gaz'],
    8: ['Carrelage', 'Cloison', 'Rénovation'],
    9: ['Lave-linge', 'Réfrigérateur', 'Four'],
  };
}

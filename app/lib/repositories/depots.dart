import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'stockage.dart';

/// Envoi des sauvegardes vers la base partagée.
abstract interface class Partage {
  void ecrire(String cle, Enregistrable e);
  void supprimer(String cle, int id);
}

/// Un dépôt par entité (diapo 8 de l'objectif 04).
///
/// Avec [_partage], les données viennent de la base ; sans lui, elles restent
/// dans [_stockage].
class Depot<T extends Enregistrable> {
  Depot(this._stockage, this.cle, this._depuisJson, this._surChangement,
      [this._partage]) {
    charger();
  }

  final Stockage _stockage;
  final Partage? _partage;
  final String cle;
  final T Function(Map<String, dynamic>) _depuisJson;
  final VoidCallback _surChangement;
  final _elements = <int, T>{};
  static final _alea = Random.secure();

  void charger() {
    _elements.clear();
    if (_partage != null) return;
    final brut = _stockage.lire(cle);
    if (brut == null) return;
    for (final j in jsonDecode(brut) as List) {
      final e = _depuisJson(j as Map<String, dynamic>);
      _elements[e.id] = e;
    }
  }

  List<T> get tous => _elements.values.toList();

  T? parId(int id) => _elements[id];

  /// Plusieurs téléphones créent des objets en même temps : au hasard si
  /// partagé, à la suite sinon.
  int prochainId() {
    if (_partage != null) {
      return (_alea.nextInt(1 << 20) + 1) * (1 << 31) + _alea.nextInt(1 << 31);
    }
    return _elements.isEmpty ? 1 : _elements.keys.reduce(max) + 1;
  }

  void sauvegarder(T e) => sauvegarderTous([e]);

  void sauvegarderTous(Iterable<T> liste) {
    for (final e in liste) {
      _elements[e.id] = e;
    }
    if (_partage case final p?) {
      for (final e in liste) {
        p.ecrire(cle, e);
      }
    } else {
      _persister();
    }
    _surChangement();
  }

  void supprimer(int id) {
    if (_elements.remove(id) == null) return;
    _partage == null ? _persister() : _partage.supprimer(cle, id);
    _surChangement();
  }

  T lire(Map<String, dynamic> json) => _depuisJson(json);

  /// Contenu reçu de la base.
  void remplacer(Iterable<Enregistrable> liste) {
    _elements.clear();
    for (final e in liste) {
      _elements[e.id] = e as T;
    }
  }

  void _persister() => _stockage.ecrire(
      cle, jsonEncode([for (final e in _elements.values) e.toJson()]));
}

class Depots extends ChangeNotifier {
  Depots(this.stockage, {this.partage});

  final Stockage stockage;
  final Partage? partage;

  late final clients = Depot<Client>(
      stockage, 'clients', Client.fromJson, notifyListeners, partage);
  late final artisans = Depot<Artisan>(
      stockage, 'artisans', Artisan.fromJson, notifyListeners, partage);
  late final avis =
      Depot<Avis>(stockage, 'avis', Avis.fromJson, notifyListeners, partage);
  late final contacts = Depot<ContactEvent>(
      stockage, 'contacts', ContactEvent.fromJson, notifyListeners, partage);
  late final rendezVous = Depot<RendezVous>(
      stockage, 'rendezVous', RendezVous.fromJson, notifyListeners, partage);
  late final signalements = Depot<Signalement>(stockage, 'signalements',
      Signalement.fromJson, notifyListeners, partage);

  /// Toujours sur le téléphone : déduites des changements reçus.
  late final notifications = Depot<NotificationApp>(
      stockage, 'notifications', NotificationApp.fromJson, notifyListeners);

  List<Depot> get _tous => [
        clients, artisans, avis, contacts, rendezVous, signalements,
        notifications,
      ];

  Depot parCle(String cle) => _tous.firstWhere((d) => d.cle == cle);

  Future<void> vider() async {
    await stockage.effacer();
    for (final d in _tous) {
      d.charger();
    }
  }
}

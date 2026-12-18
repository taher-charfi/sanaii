import 'package:shared_preferences/shared_preferences.dart';

/// Frontière unique entre l'application et le support de données.
///
/// Pour passer à Firestore, il suffit d'écrire une autre implémentation :
/// une clé correspond à une collection, et ni les services ni les écrans
/// ne changent.
abstract interface class Stockage {
  String? lire(String cle);
  Future<void> ecrire(String cle, String valeur);
  Future<void> effacer();
}

class StockageLocal implements Stockage {
  StockageLocal._(this._prefs);
  final SharedPreferences _prefs;

  static Future<StockageLocal> ouvrir() async =>
      StockageLocal._(await SharedPreferences.getInstance());

  @override
  String? lire(String cle) => _prefs.getString(cle);

  @override
  Future<void> ecrire(String cle, String valeur) async =>
      _prefs.setString(cle, valeur);

  @override
  Future<void> effacer() async => _prefs.clear();
}

/// Utilisé par les tests.
class StockageMemoire implements Stockage {
  final _donnees = <String, String>{};

  @override
  String? lire(String cle) => _donnees[cle];

  @override
  Future<void> ecrire(String cle, String valeur) async =>
      _donnees[cle] = valeur;

  @override
  Future<void> effacer() async => _donnees.clear();
}

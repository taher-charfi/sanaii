/// Tout objet qu'un dépôt sait sauvegarder.
abstract interface class Enregistrable {
  int get id;
  Map<String, dynamic> toJson();
}

class Metier {
  const Metier({required this.id, required this.nom, required this.icone});

  final int id;
  final String nom;

  /// Nom logique de l'icône, traduit en pictogramme par la couche visuelle.
  final String icone;
}

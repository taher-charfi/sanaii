import '../data/referentiels.dart';
import '../models/models.dart';
import '../repositories/depots.dart';
import 'services.dart';

enum Tri { distance, note, prix }

/// Point de départ de la recherche : une zone, ou la position du téléphone.
class Lieu {
  const Lieu(this.zone, this.latitude, this.longitude, {this.gps = false});
  Lieu.deZone(Zone z) : this(z, z.latitude, z.longitude);

  final Zone zone;
  final double latitude;
  final double longitude;
  final bool gps;
}

class Resultat {
  const Resultat(this.artisan, this.distanceKm, this.note, this.nbAvis);
  final Artisan artisan;
  final double distanceKm;
  final double note;
  final int nbAvis;
}

class RechercheService {
  RechercheService(this._d, this._h);
  final Depots _d;
  final Horloge _h;

  List<Resultat> rechercher(
    Metier? metier,
    Lieu lieu, {
    bool dispoMaintenant = false,
    double noteMin = 0,
    double rayonKm = 10,
    Tri tri = Tri.distance,
    String texte = '',
  }) {
    final t = _h();
    final mots = normaliser(texte);
    final res = <Resultat>[];
    // Une seule passe sur les avis pour tous les artisans.
    final parArtisan = <int, List<Avis>>{};
    for (final a in _d.avis.tous) {
      if (a.statut == StatutAvis.publie) {
        (parArtisan[a.artisanId] ??= []).add(a);
      }
    }
    for (final a in _d.artisans.tous) {
      if (!a.estVisible()) continue;
      if (metier != null && a.metier.id != metier.id) continue;
      if (dispoMaintenant && !a.estDisponible(t)) continue;
      final distance = a.distanceKm(lieu.latitude, lieu.longitude);
      if (distance > rayonKm) continue;
      if (mots.isNotEmpty && !_correspond(a, mots)) continue;
      final avis = parArtisan[a.id] ?? const <Avis>[];
      final note = a.noteMoyenne(avis);
      if (note < noteMin) continue;
      res.add(Resultat(a, distance, note, avis.length));
    }
    res.sort((x, y) => switch (tri) {
          Tri.distance => x.distanceKm.compareTo(y.distanceKm),
          Tri.note => y.note.compareTo(x.note),
          Tri.prix => (x.artisan.prixIndicatif ?? double.infinity)
              .compareTo(y.artisan.prixIndicatif ?? double.infinity),
        });
    return res;
  }

  bool _correspond(Artisan a, String mots) => normaliser(
          '${a.nom} ${a.metier.nom} ${a.titre} ${a.specialites.join(' ')} '
          '${a.prestations.map((p) => p.libelle).join(' ')}')
      .contains(mots);

  /// Métier reconnu dans un texte libre : « plomb » donne Plombier.
  Metier? reconnaitreMetier(String texte, String Function(String) traduire) {
    final mots = normaliser(texte);
    if (mots.length < 2) return null;
    for (final m in Referentiels.metiers) {
      if (normaliser(m.nom).startsWith(mots) ||
          traduire(m.nom).contains(texte.trim())) {
        return m;
      }
    }
    return null;
  }

  static String normaliser(String s) {
    const de = 'àâäéèêëîïôöùûüç', vers = 'aaaeeeeiioouuuc';
    final b = StringBuffer();
    for (final c in s.trim().toLowerCase().split('')) {
      final i = de.indexOf(c);
      b.write(i < 0 ? c : vers[i]);
    }
    return b.toString();
  }
}

import 'dart:math';

class Zone {
  const Zone({
    required this.id,
    required this.nom,
    required this.latitude,
    required this.longitude,
  });

  final int id;
  final String nom;
  final double latitude;
  final double longitude;

  double distanceKm(Zone z) =>
      distanceEntre(latitude, longitude, z.latitude, z.longitude);

  /// Formule de haversine.
  static double distanceEntre(
      double lat1, double lon1, double lat2, double lon2) {
    const rayonTerre = 6371.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
    final a = pow(sin(dLat / 2), 2) +
        cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLon / 2), 2);
    return 2 * rayonTerre * asin(min(1, sqrt(a)));
  }
}

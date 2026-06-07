import 'dart:math' as math;

/// Utilidades geográficas.
class Geo {
  Geo._();

  static const double earthRadiusKm = 6371.0;

  /// Distância em quilômetros entre dois pontos (fórmula de Haversine).
  static double distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _rad(double deg) => deg * (math.pi / 180.0);
}

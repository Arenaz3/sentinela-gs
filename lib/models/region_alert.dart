import 'hotspot.dart';
import 'monitored_region.dart';
import 'risk_level.dart';
import '../utils/geo.dart';
import '../utils/risk.dart';

/// Resultado do cruzamento entre uma região monitorada e os focos de calor:
/// focos que caem dentro do raio da região, com o risco agregado.
class RegionAlert {
  final MonitoredRegion region;
  final List<Hotspot> hotspots;
  final RiskLevel risk;

  /// Distância (km) do foco mais próximo ao centro da região.
  final double nearestKm;

  const RegionAlert({
    required this.region,
    required this.hotspots,
    required this.risk,
    required this.nearestKm,
  });

  bool get hasFire => hotspots.isNotEmpty;

  /// Cruza uma região com a lista de focos, mantendo os que estão dentro
  /// do raio configurado.
  static RegionAlert evaluate(MonitoredRegion region, List<Hotspot> all) {
    final inside = <Hotspot>[];
    var nearest = double.infinity;
    for (final h in all) {
      final d = Geo.distanceKm(
        region.latitude,
        region.longitude,
        h.latitude,
        h.longitude,
      );
      if (d <= region.radiusKm) {
        inside.add(h);
        if (d < nearest) nearest = d;
      }
    }
    return RegionAlert(
      region: region,
      hotspots: inside,
      risk: RiskClassifier.forCluster(inside),
      nearestKm: nearest == double.infinity ? 0 : nearest,
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/models/hotspot.dart';
import 'package:sentinela/models/monitored_region.dart';
import 'package:sentinela/models/region_alert.dart';
import 'package:sentinela/utils/geo.dart';

void main() {
  group('Geo.distanceKm', () {
    test('mesmo ponto => 0 km', () {
      expect(Geo.distanceKm(-10, -55, -10, -55), closeTo(0, 0.001));
    });

    test('São Paulo -> Rio (~360 km)', () {
      final d = Geo.distanceKm(-23.5505, -46.6333, -22.9068, -43.1729);
      expect(d, closeTo(360, 15));
    });
  });

  group('RegionAlert.evaluate', () {
    final region = const MonitoredRegion(
      id: 'r1',
      name: 'Teste',
      latitude: -16.5,
      longitude: -56.6,
      radiusKm: 60,
    );

    Hotspot at(double lat, double lon) => Hotspot(
          latitude: lat,
          longitude: lon,
          brightness: 340,
          frp: 70,
          confidence: 90,
          acquiredAt: DateTime.utc(2026, 6, 7),
          satellite: 'NOAA-20',
          instrument: 'VIIRS',
          dayNight: 'N',
        );

    test('inclui apenas focos dentro do raio', () {
      final dentro = at(-16.55, -56.65); // ~7 km
      final fora = at(-10.0, -50.0); // muito longe
      final alert = RegionAlert.evaluate(region, [dentro, fora]);
      expect(alert.hotspots.length, 1);
      expect(alert.hasFire, isTrue);
      expect(alert.nearestKm, lessThan(60));
    });

    test('sem focos no raio => sem alerta', () {
      final fora = at(-2.0, -40.0);
      final alert = RegionAlert.evaluate(region, [fora]);
      expect(alert.hasFire, isFalse);
    });
  });
}

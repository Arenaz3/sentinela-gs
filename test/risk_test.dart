import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/models/hotspot.dart';
import 'package:sentinela/models/risk_level.dart';
import 'package:sentinela/utils/risk.dart';

Hotspot _h({required double frp, required int confidence}) => Hotspot(
      latitude: -10,
      longitude: -55,
      brightness: 330,
      frp: frp,
      confidence: confidence,
      acquiredAt: DateTime.utc(2026, 6, 7),
      satellite: 'NOAA-20',
      instrument: 'VIIRS',
      dayNight: 'N',
    );

void main() {
  group('RiskClassifier.forHotspot', () {
    test('FRP >= 50 => alto', () {
      expect(RiskClassifier.forHotspot(_h(frp: 60, confidence: 65)),
          RiskLevel.alto);
    });

    test('FRP >= 20 com alta confiança => alto', () {
      expect(RiskClassifier.forHotspot(_h(frp: 25, confidence: 85)),
          RiskLevel.alto);
    });

    test('FRP entre 10 e 50 => medio', () {
      expect(RiskClassifier.forHotspot(_h(frp: 15, confidence: 65)),
          RiskLevel.medio);
    });

    test('FRP baixo => baixo', () {
      expect(RiskClassifier.forHotspot(_h(frp: 5, confidence: 65)),
          RiskLevel.baixo);
    });

    test('baixa confiança nunca escala para alto', () {
      expect(RiskClassifier.forHotspot(_h(frp: 200, confidence: 30)),
          RiskLevel.baixo);
    });
  });

  group('RiskClassifier.forCluster', () {
    test('lista vazia => baixo', () {
      expect(RiskClassifier.forCluster([]), RiskLevel.baixo);
    });

    test('usa o foco mais severo', () {
      final cluster = [
        _h(frp: 5, confidence: 65), // baixo
        _h(frp: 60, confidence: 65), // alto
      ];
      expect(RiskClassifier.forCluster(cluster), RiskLevel.alto);
    });

    test('densidade de focos médios escala para alto', () {
      final cluster = List.generate(5, (_) => _h(frp: 15, confidence: 65));
      expect(RiskClassifier.forCluster(cluster), RiskLevel.alto);
    });
  });
}

import '../models/hotspot.dart';
import '../models/risk_level.dart';

/// Classificação de risco a partir de atributos do foco de calor.
///
/// Heurística simples e auditável que combina **FRP** (Fire Radiative
/// Power, em MW — proxy da intensidade do fogo) com a **confiança** da
/// detecção do satélite. Documentada no relatório técnico (seção
/// "Classificação de risco").
class RiskClassifier {
  RiskClassifier._();

  static RiskLevel forHotspot(Hotspot h) {
    // Detecções de baixa confiança nunca escalam para risco alto.
    if (h.confidence < 40) return RiskLevel.baixo;

    if (h.frp >= 50 || (h.frp >= 20 && h.confidence >= 80)) {
      return RiskLevel.alto;
    }
    if (h.frp >= 10) return RiskLevel.medio;
    return RiskLevel.baixo;
  }

  /// Risco agregado de uma lista de focos (ex.: dentro de uma região):
  /// usa o foco de maior severidade, com escalonamento por densidade.
  static RiskLevel forCluster(List<Hotspot> hotspots) {
    if (hotspots.isEmpty) return RiskLevel.baixo;
    var maxLevel = RiskLevel.baixo;
    for (final h in hotspots) {
      if (h.risk.weight > maxLevel.weight) maxLevel = h.risk;
    }
    // Muitos focos médios concentrados elevam o risco da região.
    if (maxLevel == RiskLevel.medio && hotspots.length >= 5) {
      return RiskLevel.alto;
    }
    return maxLevel;
  }
}

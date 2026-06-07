import 'package:flutter/foundation.dart';
import '../data/hotspot_repository.dart';
import '../models/hotspot.dart';
import '../models/risk_level.dart';

/// Estado dos focos de calor: carrega da NASA FIRMS (ou amostra), expõe
/// status de carregamento, fonte do dado e agregações para o dashboard.
class HotspotsProvider extends ChangeNotifier {
  HotspotsProvider(this._repo);

  final HotspotRepository _repo;

  List<Hotspot> _hotspots = [];
  bool _loading = false;
  DataSource _source = DataSource.sample;
  String? _notice;
  DateTime? _lastUpdated;

  List<Hotspot> get hotspots => _hotspots;
  bool get loading => _loading;
  DataSource get source => _source;
  String? get notice => _notice;
  DateTime? get lastUpdated => _lastUpdated;
  bool get isLive => _source == DataSource.live;

  int get total => _hotspots.length;

  int countByRisk(RiskLevel level) =>
      _hotspots.where((h) => h.risk == level).length;

  /// FRP total (energia radiativa somada) — proxy da intensidade geral.
  double get totalFrp =>
      _hotspots.fold(0.0, (sum, h) => sum + h.frp);

  /// Focos ordenados por severidade (maior FRP primeiro) — apoio à
  /// priorização da Defesa Civil.
  List<Hotspot> get bySeverity {
    final list = [..._hotspots];
    list.sort((a, b) {
      final r = b.risk.weight.compareTo(a.risk.weight);
      return r != 0 ? r : b.frp.compareTo(a.frp);
    });
    return list;
  }

  Future<void> refresh({required String mapKey, required int dayRange}) async {
    _loading = true;
    notifyListeners();
    final result = await _repo.fetchHotspots(mapKey: mapKey, dayRange: dayRange);
    _hotspots = result.hotspots;
    _source = result.source;
    _notice = result.notice;
    _lastUpdated = DateTime.now();
    _loading = false;
    notifyListeners();
  }
}

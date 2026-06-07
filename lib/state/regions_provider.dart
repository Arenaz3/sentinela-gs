import 'package:flutter/foundation.dart';
import '../data/region_store.dart';
import '../models/hotspot.dart';
import '../models/monitored_region.dart';
import '../models/region_alert.dart';

/// Estado das regiões monitoradas: CRUD persistido e cruzamento com os
/// focos de calor para gerar alertas.
class RegionsProvider extends ChangeNotifier {
  RegionsProvider(this._store);

  final RegionStore _store;

  List<MonitoredRegion> _regions = [];
  List<MonitoredRegion> get regions => List.unmodifiable(_regions);

  Future<void> load() async {
    _regions = await _store.loadRegions();
    notifyListeners();
  }

  Future<void> add(MonitoredRegion region) async {
    _regions = [..._regions, region];
    await _store.saveRegions(_regions);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _regions = _regions.where((r) => r.id != id).toList();
    await _store.saveRegions(_regions);
    notifyListeners();
  }

  Future<void> update(MonitoredRegion region) async {
    _regions = _regions.map((r) => r.id == region.id ? region : r).toList();
    await _store.saveRegions(_regions);
    notifyListeners();
  }

  /// Avalia todas as regiões contra os focos atuais e devolve os alertas
  /// ordenados por severidade (mais grave primeiro).
  List<RegionAlert> alerts(List<Hotspot> hotspots) {
    final list =
        _regions.map((r) => RegionAlert.evaluate(r, hotspots)).toList();
    list.sort((a, b) {
      final r = b.risk.weight.compareTo(a.risk.weight);
      return r != 0 ? r : b.hotspots.length.compareTo(a.hotspots.length);
    });
    return list;
  }

  /// Quantidade de regiões com pelo menos um foco no raio.
  int activeAlertCount(List<Hotspot> hotspots) =>
      alerts(hotspots).where((a) => a.hasFire).length;

  String newId() =>
      'reg-${DateTime.now().microsecondsSinceEpoch}';
}

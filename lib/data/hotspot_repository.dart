import '../models/hotspot.dart';
import 'firms_api.dart';

/// Orquestra a obtenção de focos de calor via API NASA FIRMS.
class HotspotRepository {
  HotspotRepository({FirmsApi? api}) : _api = api ?? FirmsApi();

  final FirmsApi _api;

  Future<List<Hotspot>> fetchHotspots({
    required String mapKey,
    int dayRange = 1,
  }) =>
      _api.fetchArea(mapKey: mapKey, dayRange: dayRange);
}

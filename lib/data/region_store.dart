import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/monitored_region.dart';

/// Persistência local das regiões monitoradas e da `MAP_KEY` da FIRMS,
/// usando `shared_preferences`.
class RegionStore {
  static const _kRegions = 'monitored_regions';
  static const _kMapKey = 'firms_map_key';

  Future<List<MonitoredRegion>> loadRegions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kRegions);
    if (raw == null || raw.isEmpty) return _seed();
    final list = (jsonDecode(raw) as List<dynamic>);
    return list
        .map((e) => MonitoredRegion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRegions(List<MonitoredRegion> regions) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(regions.map((r) => r.toJson()).toList());
    await prefs.setString(_kRegions, raw);
  }

  Future<String> loadMapKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kMapKey) ?? '';
  }

  Future<void> saveMapKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMapKey, key.trim());
  }

  /// Regiões iniciais para a primeira execução (demonstração).
  List<MonitoredRegion> _seed() => const [
        MonitoredRegion(
          id: 'seed-pantanal',
          name: 'Pantanal — Poconé (MT)',
          latitude: -16.567,
          longitude: -56.622,
          radiusKm: 60,
        ),
        MonitoredRegion(
          id: 'seed-amazonia',
          name: 'Amazônia — Porto Velho (RO)',
          latitude: -8.761,
          longitude: -63.902,
          radiusKm: 80,
        ),
      ];
}

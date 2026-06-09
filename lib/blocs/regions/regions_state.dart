part of 'regions_bloc.dart';

class RegionsState extends Equatable {
  const RegionsState({this.regions = const []});

  final List<MonitoredRegion> regions;

  List<RegionAlert> alerts(List<Hotspot> hotspots) {
    final list = regions.map((r) => RegionAlert.evaluate(r, hotspots)).toList();
    list.sort((a, b) {
      final r = b.risk.weight.compareTo(a.risk.weight);
      return r != 0 ? r : b.hotspots.length.compareTo(a.hotspots.length);
    });
    return list;
  }

  int activeAlertCount(List<Hotspot> hotspots) =>
      alerts(hotspots).where((a) => a.hasFire).length;

  @override
  List<Object?> get props => [regions];
}

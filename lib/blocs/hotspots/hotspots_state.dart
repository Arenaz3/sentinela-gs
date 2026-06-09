part of 'hotspots_bloc.dart';

sealed class HotspotsState extends Equatable {
  const HotspotsState();
}

class HotspotsInitial extends HotspotsState {
  @override
  List<Object?> get props => [];
}

class HotspotsLoading extends HotspotsState {
  @override
  List<Object?> get props => [];
}

class HotspotsLoaded extends HotspotsState {
  const HotspotsLoaded({
    required this.hotspots,
    required this.lastUpdated,
  });

  final List<Hotspot> hotspots;
  final DateTime lastUpdated;

  int get total => hotspots.length;

  int countByRisk(RiskLevel level) =>
      hotspots.where((h) => h.risk == level).length;

  double get totalFrp => hotspots.fold(0.0, (sum, h) => sum + h.frp);

  double get maxFrp =>
      hotspots.isEmpty ? 0 : hotspots.map((h) => h.frp).reduce((a, b) => a > b ? a : b);

  List<double> get hourlyFrp {
    final buckets = List<double>.filled(24, 0);
    for (final h in hotspots) {
      buckets[h.acquiredAt.hour] += h.frp;
    }
    return buckets;
  }

  int get peakHour {
    final b = hourlyFrp;
    var idx = 0;
    for (var i = 1; i < b.length; i++) {
      if (b[i] > b[idx]) idx = i;
    }
    return idx;
  }

  List<Hotspot> get bySeverity {
    final list = [...hotspots];
    list.sort((a, b) {
      final r = b.risk.weight.compareTo(a.risk.weight);
      return r != 0 ? r : b.frp.compareTo(a.frp);
    });
    return list;
  }

  @override
  List<Object?> get props => [hotspots, lastUpdated];
}

class HotspotsEmpty extends HotspotsState {
  const HotspotsEmpty({required this.lastUpdated});

  final DateTime lastUpdated;

  @override
  List<Object?> get props => [lastUpdated];
}

class HotspotsMissingKey extends HotspotsState {
  @override
  List<Object?> get props => [];
}

class HotspotsError extends HotspotsState {
  const HotspotsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

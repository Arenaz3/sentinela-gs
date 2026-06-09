part of 'regions_bloc.dart';

sealed class RegionsEvent extends Equatable {
  const RegionsEvent();
}

class RegionsLoadRequested extends RegionsEvent {
  @override
  List<Object?> get props => [];
}

class RegionAdded extends RegionsEvent {
  const RegionAdded(this.region);
  final MonitoredRegion region;
  @override
  List<Object?> get props => [region];
}

class RegionRemoved extends RegionsEvent {
  const RegionRemoved(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class RegionUpdated extends RegionsEvent {
  const RegionUpdated(this.region);
  final MonitoredRegion region;
  @override
  List<Object?> get props => [region];
}

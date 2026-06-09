part of 'hotspots_bloc.dart';

sealed class HotspotsEvent extends Equatable {
  const HotspotsEvent();
}

class HotspotsRefreshRequested extends HotspotsEvent {
  const HotspotsRefreshRequested({required this.mapKey, required this.dayRange});

  final String mapKey;
  final int dayRange;

  @override
  List<Object?> get props => [mapKey, dayRange];
}

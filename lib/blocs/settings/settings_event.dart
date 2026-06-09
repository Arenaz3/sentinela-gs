part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
}

class SettingsLoadRequested extends SettingsEvent {
  @override
  List<Object?> get props => [];
}

class MapKeyChanged extends SettingsEvent {
  const MapKeyChanged(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
}

class DayRangeChanged extends SettingsEvent {
  const DayRangeChanged(this.days);
  final int days;
  @override
  List<Object?> get props => [days];
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/region_store.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._store) : super(const SettingsState()) {
    on<SettingsLoadRequested>(_onLoad);
    on<MapKeyChanged>(_onMapKeyChanged);
    on<DayRangeChanged>(_onDayRangeChanged);
  }

  final RegionStore _store;

  Future<void> _onLoad(SettingsLoadRequested event, Emitter<SettingsState> emit) async {
    final mapKey = await _store.loadMapKey();
    emit(state.copyWith(mapKey: mapKey, loaded: true));
  }

  Future<void> _onMapKeyChanged(MapKeyChanged event, Emitter<SettingsState> emit) async {
    final key = event.key.trim();
    await _store.saveMapKey(key);
    emit(state.copyWith(mapKey: key));
  }

  void _onDayRangeChanged(DayRangeChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(dayRange: event.days));
  }
}

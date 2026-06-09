import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/region_store.dart';
import '../../models/hotspot.dart';
import '../../models/monitored_region.dart';
import '../../models/region_alert.dart';

part 'regions_event.dart';
part 'regions_state.dart';

class RegionsBloc extends Bloc<RegionsEvent, RegionsState> {
  RegionsBloc(this._store) : super(const RegionsState()) {
    on<RegionsLoadRequested>(_onLoad);
    on<RegionAdded>(_onAdded);
    on<RegionRemoved>(_onRemoved);
    on<RegionUpdated>(_onUpdated);
  }

  final RegionStore _store;

  Future<void> _onLoad(RegionsLoadRequested event, Emitter<RegionsState> emit) async {
    final regions = await _store.loadRegions();
    emit(RegionsState(regions: regions));
  }

  Future<void> _onAdded(RegionAdded event, Emitter<RegionsState> emit) async {
    final updated = [...state.regions, event.region];
    await _store.saveRegions(updated);
    emit(RegionsState(regions: updated));
  }

  Future<void> _onRemoved(RegionRemoved event, Emitter<RegionsState> emit) async {
    final updated = state.regions.where((r) => r.id != event.id).toList();
    await _store.saveRegions(updated);
    emit(RegionsState(regions: updated));
  }

  Future<void> _onUpdated(RegionUpdated event, Emitter<RegionsState> emit) async {
    final updated = state.regions
        .map((r) => r.id == event.region.id ? event.region : r)
        .toList();
    await _store.saveRegions(updated);
    emit(RegionsState(regions: updated));
  }

  static String newId() => 'reg-${DateTime.now().microsecondsSinceEpoch}';
}

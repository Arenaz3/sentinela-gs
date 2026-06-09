import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/firms_api.dart';
import '../../data/hotspot_repository.dart';
import '../../models/hotspot.dart';
import '../../models/risk_level.dart';

part 'hotspots_event.dart';
part 'hotspots_state.dart';

class HotspotsBloc extends Bloc<HotspotsEvent, HotspotsState> {
  HotspotsBloc(this._repo) : super(HotspotsInitial()) {
    on<HotspotsRefreshRequested>(_onRefresh);
  }

  final HotspotRepository _repo;

  Future<void> _onRefresh(
    HotspotsRefreshRequested event,
    Emitter<HotspotsState> emit,
  ) async {
    if (event.mapKey.trim().isEmpty) {
      emit(HotspotsMissingKey());
      return;
    }
    emit(HotspotsLoading());
    try {
      final hotspots = await _repo.fetchHotspots(
        mapKey: event.mapKey,
        dayRange: event.dayRange,
      );
      if (hotspots.isEmpty) {
        emit(HotspotsEmpty(lastUpdated: DateTime.now()));
      } else {
        emit(HotspotsLoaded(
          hotspots: hotspots,
          lastUpdated: DateTime.now(),
        ));
      }
    } on FirmsException catch (ex) {
      emit(HotspotsError(ex.message));
    } catch (_) {
      emit(const HotspotsError('Falha ao consultar a FIRMS'));
    }
  }
}

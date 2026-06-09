import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sentinela/blocs/hotspots/hotspots_bloc.dart';
import 'package:sentinela/data/firms_api.dart';
import 'package:sentinela/data/hotspot_repository.dart';
import 'package:sentinela/models/hotspot.dart';
import 'package:sentinela/models/risk_level.dart';

class _FakeRepo implements HotspotRepository {
  _FakeRepo(this._result);
  final Future<List<Hotspot>> Function() _result;

  static _FakeRepo throwIfCalled() =>
      _FakeRepo(() => throw StateError('repo should not be called'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<Hotspot>> fetchHotspots({
    required String mapKey,
    int dayRange = 1,
  }) =>
      _result();
}

Hotspot _fakeHotspot() => Hotspot(
      latitude: -15.0,
      longitude: -47.0,
      brightness: 350.0,
      frp: 20.0,
      confidence: 80,
      acquiredAt: DateTime(2024),
      satellite: 'N',
      instrument: 'VIIRS',
      dayNight: 'D',
    );

void main() {
  group('HotspotsBloc', () {
    blocTest<HotspotsBloc, HotspotsState>(
      'emits [MissingKey] on empty mapKey without calling repo',
      build: () => HotspotsBloc(_FakeRepo.throwIfCalled()),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: '', dayRange: 1)),
      expect: () => [isA<HotspotsMissingKey>()],
    );

    blocTest<HotspotsBloc, HotspotsState>(
      'emits [MissingKey] on whitespace-only mapKey without calling repo',
      build: () => HotspotsBloc(_FakeRepo.throwIfCalled()),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: '   ', dayRange: 1)),
      expect: () => [isA<HotspotsMissingKey>()],
    );

    blocTest<HotspotsBloc, HotspotsState>(
      'emits [Loading, Loaded] on successful non-empty fetch',
      build: () => HotspotsBloc(_FakeRepo(
        () async => [_fakeHotspot()],
      )),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: 'key', dayRange: 1)),
      expect: () => [isA<HotspotsLoading>(), isA<HotspotsLoaded>()],
    );

    blocTest<HotspotsBloc, HotspotsState>(
      'emits [Loading, Empty] when live fetch returns empty list',
      build: () => HotspotsBloc(_FakeRepo(
        () async => [],
      )),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: 'key', dayRange: 1)),
      expect: () => [isA<HotspotsLoading>(), isA<HotspotsEmpty>()],
    );

    blocTest<HotspotsBloc, HotspotsState>(
      'emits [Loading, Error] on FirmsException',
      build: () => HotspotsBloc(_FakeRepo(
        () async => throw const FirmsException('Chave inválida'),
      )),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: 'bad', dayRange: 1)),
      expect: () => [
        isA<HotspotsLoading>(),
        isA<HotspotsError>().having((e) => e.message, 'message', 'Chave inválida'),
      ],
    );

    blocTest<HotspotsBloc, HotspotsState>(
      'emits [Loading, Error] on generic exception',
      build: () => HotspotsBloc(_FakeRepo(
        () async => throw Exception('network error'),
      )),
      act: (b) => b.add(const HotspotsRefreshRequested(mapKey: 'key', dayRange: 1)),
      expect: () => [
        isA<HotspotsLoading>(),
        isA<HotspotsError>()
            .having((e) => e.message, 'message', 'Falha ao consultar a FIRMS'),
      ],
    );

    test('HotspotsLoaded computed getters work correctly', () {
      final h = _fakeHotspot();
      final state = HotspotsLoaded(
        hotspots: [h],
        lastUpdated: DateTime(2024),
      );
      expect(state.total, 1);
      expect(state.totalFrp, 20.0);
      expect(state.maxFrp, 20.0);
      expect(state.hourlyFrp.length, 24);
      expect(state.bySeverity.length, 1);
      expect(state.countByRisk(RiskLevel.alto), greaterThanOrEqualTo(0));
    });
  });
}

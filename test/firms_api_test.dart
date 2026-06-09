import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sentinela/data/firms_api.dart';

const _csvHeader =
    'latitude,longitude,brightness,frp,confidence,acq_date,acq_time,satellite,instrument,daynight\n';
const _csvRow =
    '-9.412,-63.118,348.2,92.4,90,2026-06-07,0214,NOAA-20,VIIRS,N\n';

FirmsApi _apiWith(http.Client client) => FirmsApi(client: client);

void main() {
  group('FirmsApi', () {
    test('returns hotspots on valid CSV response', () async {
      final api = _apiWith(MockClient((_) async =>
          http.Response('$_csvHeader$_csvRow', 200)));
      final result = await api.fetchArea(mapKey: 'valid-key', sources: ['VIIRS_NOAA20_NRT']);
      expect(result, isNotEmpty);
      expect(result.first.latitude, closeTo(-9.412, 0.001));
    });

    test('throws FirmsException on HTTP != 200', () async {
      final api = _apiWith(MockClient((_) async => http.Response('Not found', 404)));
      expect(
        () => api.fetchArea(mapKey: 'key', sources: ['VIIRS_NOAA20_NRT']),
        throwsA(isA<FirmsException>().having((e) => e.message, 'message', contains('404'))),
      );
    });

    test('throws FirmsException on invalid key response', () async {
      final api = _apiWith(MockClient(
          (_) async => http.Response('Invalid MAP_KEY provided', 200)));
      expect(
        () => api.fetchArea(mapKey: 'bad-key', sources: ['VIIRS_NOAA20_NRT']),
        throwsA(isA<FirmsException>()),
      );
    });

    test('throws FirmsException on timeout', () async {
      final api = _apiWith(MockClient((_) async {
        await Future.delayed(const Duration(seconds: 30));
        return http.Response('', 200);
      }));
      expect(
        () => api.fetchArea(mapKey: 'key', sources: ['VIIRS_NOAA20_NRT']),
        throwsA(isA<FirmsException>()
            .having((e) => e.message, 'message', contains('Tempo esgotado'))),
      );
    }, timeout: const Timeout(Duration(seconds: 25)));

    test('throws FirmsException on ClientException (offline)', () async {
      final api = _apiWith(MockClient((_) async => throw http.ClientException('no route')));
      expect(
        () => api.fetchArea(mapKey: 'key', sources: ['VIIRS_NOAA20_NRT']),
        throwsA(isA<FirmsException>()
            .having((e) => e.message, 'message', contains('Sem conexão'))),
      );
    });

    test('throws FirmsException on empty mapKey', () async {
      final api = _apiWith(MockClient((_) async => http.Response('', 200)));
      expect(
        () => api.fetchArea(mapKey: '', sources: ['VIIRS_NOAA20_NRT']),
        throwsA(isA<FirmsException>()),
      );
    });

    test('returns partial data when 1 source fails and 2 succeed', () async {
      var callCount = 0;
      final api = _apiWith(MockClient((_) async {
        callCount++;
        if (callCount == 1) return http.Response('Service Unavailable', 500);
        return http.Response('$_csvHeader$_csvRow', 200);
      }));
      final result = await api.fetchArea(
        mapKey: 'key',
        sources: ['VIIRS_NOAA20_NRT', 'VIIRS_SNPP_NRT', 'MODIS_NRT'],
      );
      expect(result, isNotEmpty);
    });

    test('throws when all 3 sources fail', () async {
      final api = _apiWith(MockClient((_) async => http.Response('error', 500)));
      expect(
        () => api.fetchArea(
          mapKey: 'key',
          sources: ['VIIRS_NOAA20_NRT', 'VIIRS_SNPP_NRT', 'MODIS_NRT'],
        ),
        throwsA(isA<FirmsException>()),
      );
    });
  });
}

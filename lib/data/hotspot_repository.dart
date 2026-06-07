import '../models/hotspot.dart';
import 'firms_api.dart';
import 'sample_data.dart';

enum DataSource { live, sample }

class HotspotResult {
  final List<Hotspot> hotspots;
  final DataSource source;

  /// Mensagem opcional (ex.: motivo do fallback) para feedback ao usuário.
  final String? notice;

  const HotspotResult(this.hotspots, this.source, {this.notice});
}

/// Orquestra a obtenção de focos de calor: tenta a API NASA FIRMS em tempo
/// real e, em qualquer falha, recorre ao dataset de amostra embarcado.
class HotspotRepository {
  HotspotRepository({FirmsApi? api}) : _api = api ?? FirmsApi();

  final FirmsApi _api;

  Future<HotspotResult> fetchHotspots({
    required String mapKey,
    int dayRange = 1,
  }) async {
    if (mapKey.trim().isEmpty) {
      final sample = await SampleData.load();
      return HotspotResult(
        sample,
        DataSource.sample,
        notice: 'Sem MAP_KEY — exibindo dados de amostra (NASA FIRMS).',
      );
    }
    try {
      final live = await _api.fetchArea(mapKey: mapKey, dayRange: dayRange);
      if (live.isEmpty) {
        final sample = await SampleData.load();
        return HotspotResult(
          sample,
          DataSource.sample,
          notice: 'Nenhum foco retornado — exibindo amostra.',
        );
      }
      return HotspotResult(live, DataSource.live);
    } catch (e) {
      final sample = await SampleData.load();
      return HotspotResult(
        sample,
        DataSource.sample,
        notice: 'Falha ao consultar a FIRMS — exibindo amostra.',
      );
    }
  }
}

import 'dart:async';

import 'package:http/http.dart' as http;
import '../models/hotspot.dart';

/// Cliente da API **NASA FIRMS** (Fire Information for Resource Management
/// System) — focos de calor detectados por satélite, quase em tempo real.
///
/// Endpoint de área (CSV):
/// https://firms.modaps.eosdis.nasa.gov/api/area/csv/{MAP_KEY}/{SOURCE}/{BBOX}/{DAY_RANGE}
///
/// A `MAP_KEY` é gratuita: https://firms.modaps.eosdis.nasa.gov/api/map_key/
class FirmsApi {
  FirmsApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _base = 'https://firms.modaps.eosdis.nasa.gov/api/area/csv';

  /// Bounding box do Brasil: oeste, sul, leste, norte.
  static const String brazilBbox = '-74,-34,-34,6';

  /// Sensores usados (a bordo de Suomi-NPP, NOAA-20, Terra e Aqua).
  static const List<String> sources = [
    'VIIRS_NOAA20_NRT',
    'VIIRS_SNPP_NRT',
    'MODIS_NRT',
  ];

  /// Busca focos de calor para o [bbox] informado nos últimos [dayRange] dias.
  ///
  /// Lança [FirmsException] em caso de falha (sem chave, rede, quota, etc.).
  Future<List<Hotspot>> fetchArea({
    required String mapKey,
    String bbox = brazilBbox,
    int dayRange = 1,
    List<String>? sources,
  }) async {
    if (mapKey.trim().isEmpty) {
      throw const FirmsException('MAP_KEY ausente.');
    }
    final srcs = sources ?? FirmsApi.sources;
    final all = <Hotspot>[];

    FirmsException? firstError;
    for (final source in srcs) {
      try {
        all.addAll(await _fetchSource(mapKey, source, bbox, dayRange));
      } on FirmsException catch (e) {
        firstError ??= e;
      }
    }
    if (all.isEmpty && firstError != null) throw firstError;
    return all;
  }

  Future<List<Hotspot>> _fetchSource(
      String mapKey, String source, String bbox, int dayRange) async {
    final uri = Uri.parse('$_base/$mapKey/$source/$bbox/$dayRange');
    final http.Response resp;
    try {
      resp = await _client.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const FirmsException(
          'Tempo esgotado ao consultar a FIRMS. Verifique sua conexão.');
    } on http.ClientException {
      throw const FirmsException(
          'Sem conexão com a FIRMS. Verifique sua internet.');
    }
    if (resp.statusCode != 200) {
      throw FirmsException('HTTP ${resp.statusCode} em $source');
    }
    final body = resp.body;
    final firstLine = body.split('\n').first;
    if (firstLine.contains('Invalid') || firstLine.contains('error')) {
      throw FirmsException('Resposta inválida da FIRMS: ${_first(body)}');
    }
    return _parseCsv(body);
  }

  List<Hotspot> _parseCsv(String csv) {
    final lines = csv
        .split(RegExp(r'\r?\n'))
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.length < 2) return const [];

    final headerCols = lines.first.split(',');
    final header = <String, int>{
      for (var i = 0; i < headerCols.length; i++)
        headerCols[i].trim().toLowerCase(): i,
    };

    final out = <Hotspot>[];
    for (final line in lines.skip(1)) {
      final row = line.split(',');
      final h = Hotspot.fromCsvRow(row, header);
      if (h != null) out.add(h);
    }
    return out;
  }

  String _first(String s) => s.length > 80 ? '${s.substring(0, 80)}…' : s;

  void close() => _client.close();
}

class FirmsException implements Exception {
  final String message;
  const FirmsException(this.message);
  @override
  String toString() => 'FirmsException: $message';
}

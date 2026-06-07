import 'risk_level.dart';
import '../utils/risk.dart';

/// Um foco de calor detectado por satélite (NASA FIRMS).
///
/// Normaliza os campos vindos dos sensores MODIS e VIIRS, que possuem
/// nomes de coluna ligeiramente diferentes (`brightness`/`bright_ti4`,
/// `bright_t31`/`bright_ti5`).
class Hotspot {
  final double latitude;
  final double longitude;

  /// Temperatura de brilho (Kelvin) — proxy de intensidade.
  final double brightness;

  /// Fire Radiative Power (MW) — energia radiativa do fogo.
  final double frp;

  /// Confiança da detecção normalizada (0–100).
  final int confidence;

  final DateTime acquiredAt;

  /// Satélite/sensor de origem (ex.: "N", "Aqua", "Terra", "NOAA-20").
  final String satellite;
  final String instrument;

  /// "D" (dia) ou "N" (noite).
  final String dayNight;

  const Hotspot({
    required this.latitude,
    required this.longitude,
    required this.brightness,
    required this.frp,
    required this.confidence,
    required this.acquiredAt,
    required this.satellite,
    required this.instrument,
    required this.dayNight,
  });

  RiskLevel get risk => RiskClassifier.forHotspot(this);

  bool get isNight => dayNight.toUpperCase().startsWith('N');

  /// Constrói a partir de uma linha de CSV da API FIRMS.
  ///
  /// [header] mapeia nome da coluna -> índice, tornando o parsing
  /// resiliente a diferenças entre MODIS e VIIRS.
  static Hotspot? fromCsvRow(List<String> row, Map<String, int> header) {
    double col(String name, [double fallback = 0]) {
      final i = header[name];
      if (i == null || i >= row.length) return fallback;
      return double.tryParse(row[i].trim()) ?? fallback;
    }

    String text(String name) {
      final i = header[name];
      if (i == null || i >= row.length) return '';
      return row[i].trim();
    }

    final lat = col('latitude');
    final lon = col('longitude');
    if (lat == 0 && lon == 0) return null;

    // MODIS usa "brightness"; VIIRS usa "bright_ti4".
    final brightness = header.containsKey('brightness')
        ? col('brightness')
        : col('bright_ti4');

    final dateStr = text('acq_date'); // yyyy-MM-dd
    final timeStr = text('acq_time').padLeft(4, '0'); // HHmm
    DateTime acquiredAt;
    try {
      final h = int.parse(timeStr.substring(0, 2));
      final m = int.parse(timeStr.substring(2, 4));
      final d = DateTime.parse(dateStr);
      acquiredAt = DateTime.utc(d.year, d.month, d.day, h, m);
    } catch (_) {
      acquiredAt = DateTime.tryParse(dateStr) ?? DateTime.utc(2026, 1, 1);
    }

    return Hotspot(
      latitude: lat,
      longitude: lon,
      brightness: brightness,
      frp: col('frp'),
      confidence: _normalizeConfidence(text('confidence')),
      acquiredAt: acquiredAt,
      satellite: text('satellite'),
      instrument: text('instrument'),
      dayNight: text('daynight'),
    );
  }

  factory Hotspot.fromJson(Map<String, dynamic> j) => Hotspot(
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        brightness: (j['brightness'] as num).toDouble(),
        frp: (j['frp'] as num).toDouble(),
        confidence: (j['confidence'] as num).toInt(),
        acquiredAt: DateTime.parse(j['acquired_at'] as String),
        satellite: j['satellite'] as String,
        instrument: j['instrument'] as String,
        dayNight: j['day_night'] as String,
      );

  /// VIIRS reporta confiança como l/n/h; MODIS como 0–100.
  static int _normalizeConfidence(String raw) {
    final v = raw.toLowerCase();
    if (v == 'l' || v == 'low') return 30;
    if (v == 'n' || v == 'nominal') return 65;
    if (v == 'h' || v == 'high') return 90;
    return int.tryParse(raw) ?? 50;
  }
}

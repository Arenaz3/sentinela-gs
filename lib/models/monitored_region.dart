/// Uma região de interesse cadastrada pelo usuário (fazenda, cidade,
/// unidade de conservação) para a qual ele deseja receber alertas.
class MonitoredRegion {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  /// Raio de monitoramento em quilômetros.
  final double radiusKm;

  const MonitoredRegion({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  MonitoredRegion copyWith({String? name, double? radiusKm}) => MonitoredRegion(
        id: id,
        name: name ?? this.name,
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm ?? this.radiusKm,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'radius_km': radiusKm,
      };

  factory MonitoredRegion.fromJson(Map<String, dynamic> j) => MonitoredRegion(
        id: j['id'] as String,
        name: j['name'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        radiusKm: (j['radius_km'] as num).toDouble(),
      );
}

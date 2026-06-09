part of 'settings_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.mapKey = '',
    this.dayRange = 1,
    this.loaded = false,
  });

  final String mapKey;
  final int dayRange;
  final bool loaded;

  /// Períodos suportados pela FIRMS e seus rótulos curtos.
  static const dayRangeLabels = {1: '24H', 2: '48H', 7: '7D'};

  bool get hasKey => mapKey.trim().isNotEmpty;

  /// Rótulo curto do período selecionado (ex.: "24H").
  String get dayRangeLabel => dayRangeLabels[dayRange] ?? '${dayRange}D';

  /// Período por extenso (ex.: "24 horas", "7 dias").
  String get dayRangePeriod => switch (dayRange) {
        1 => '24 horas',
        2 => '48 horas',
        _ => '$dayRange dias',
      };

  /// Frase "últimas Xh" / "últimos X dias" para sublegendas.
  String get dayRangePhrase => switch (dayRange) {
        1 => 'últimas 24h',
        2 => 'últimas 48h',
        _ => 'últimos $dayRange dias',
      };

  SettingsState copyWith({
    String? mapKey,
    int? dayRange,
    bool? loaded,
  }) {
    return SettingsState(
      mapKey: mapKey ?? this.mapKey,
      dayRange: dayRange ?? this.dayRange,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [mapKey, dayRange, loaded];
}

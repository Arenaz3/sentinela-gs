import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/regions/regions_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../models/region_alert.dart';
import '../models/risk_level.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';
import '../widgets/state_views.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  static const _meses = [
    'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
    'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HotspotsBloc, HotspotsState>(
      builder: (context, hotspotsState) {
        if (hotspotsState is HotspotsInitial || hotspotsState is HotspotsLoading) {
          return const LoadingStateView();
        }
        if (hotspotsState is HotspotsError) {
          return ErrorStateView(
            message: hotspotsState.message,
            onRetry: () {
              final settings = context.read<SettingsBloc>().state;
              context.read<HotspotsBloc>().add(HotspotsRefreshRequested(
                mapKey: settings.mapKey,
                dayRange: settings.dayRange,
              ));
            },
          );
        }
        if (hotspotsState is HotspotsMissingKey) {
          return const MissingKeyStateView();
        }
        if (hotspotsState is HotspotsEmpty) {
          return const EmptyStateView(message: 'NENHUM FOCO DETECTADO');
        }

        final state = hotspotsState as HotspotsLoaded;
        final settings = context.watch<SettingsBloc>().state;
        final regionsState = context.watch<RegionsBloc>().state;
        final alerts = regionsState.alerts(state.hotspots);
        final topAlert = alerts.where((a) => a.hasFire).isEmpty
            ? null
            : alerts.firstWhere((a) => a.hasFire);

        final now = state.lastUpdated.toUtc();
        final dateStr =
            '${now.day.toString().padLeft(2, '0')} ${_meses[now.month - 1]} ${now.year}';
        final timeStr = DateFormat('HH:mm').format(now);

        final alto = state.countByRisk(RiskLevel.alto);
        final medio = state.countByRisk(RiskLevel.medio);
        final baixo = state.countByRisk(RiskLevel.baixo);
        final pctAlto = state.total == 0 ? 0 : (alto / state.total * 100);

        // Latitude do foco mais intenso projetada na régua (5°S → 23°S).
        final strongest =
            state.hotspots.reduce((a, b) => a.frp >= b.frp ? a : b);
        final rulerFraction =
            ((-strongest.latitude - 5) / 18).clamp(0.0, 1.0);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('MONITORAMENTO ORBITAL · NASA FIRMS'),
                      const SizedBox(height: 8),
                      Text('Sentinela',
                          style: AppType.display(size: 34, weight: FontWeight.w800)),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Eyebrow(
                    'AO VIVO',
                    color: AppColors.blue,
                    dotColor: AppColors.blue,
                    size: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$dateStr  /  MODIS · VIIRS  /  órbita $timeStr UTC',
              style: AppType.mono(color: AppColors.muted, size: 10.5, spacing: 0.5),
            ),
            const SizedBox(height: 14),
            TickRuler(
              labels: const ['5°S', '11°S', '17°S', '23°S'],
              markerFraction: rulerFraction,
              markerLabel: 'FRP MAX',
            ),
            const SizedBox(height: 18),

            _AlertCard(alert: topAlert),
            const SizedBox(height: 26),

            SectionHeader('01', 'Balanço orbital',
                trailing: '${settings.dayRangeLabel} · BR'),
            LedgerRow(
              icon: Icons.local_fire_department_outlined,
              label: 'Focos detectados',
              sub: '${settings.dayRangePhrase} · território nacional',
              value: '${state.total}',
              unit: 'focos',
            ),
            const Hairline(color: AppColors.hairlineSoft),
            LedgerRow(
              icon: Icons.bolt_outlined,
              label: 'Energia radiativa',
              sub: 'FRP total acumulado',
              value: NumberFormat('#,###', 'en_US')
                  .format(state.totalFrp)
                  .replaceAll(',', '.'),
              unit: 'MW',
              valueColor: AppColors.ember,
            ),
            const Hairline(color: AppColors.hairlineSoft),
            LedgerRow(
              icon: Icons.priority_high,
              label: 'Classificados alto risco',
              sub: '${pctAlto.toStringAsFixed(1).replaceAll('.', ',')}% do total',
              value: '$alto',
              unit: 'de ${state.total}',
              valueColor: AppColors.high,
            ),
            const SizedBox(height: 16),
            _SeverityBar(alto: alto, medio: medio, baixo: baixo),
            const SizedBox(height: 28),

            SectionHeader('02', 'Atividade · ${settings.dayRangePeriod}',
                trailing: 'FRP AGREGADO'),
            const SizedBox(height: 14),
            Row(
              children: [
                Text('Detecções por hora',
                    style: AppType.display(size: 15, weight: FontWeight.w700)),
                const Spacer(),
                Text(
                  '▲ pico ${state.peakHour.toString().padLeft(2, '0')}h',
                  style: AppType.mono(
                      color: AppColors.ember, size: 10.5, weight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ActivitySparkline(values: state.hourlyFrp),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final t in ['00h', '06h', '12h', '18h', '24h'])
                  Text(t, style: AppType.mono(color: AppColors.faint, size: 9)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});
  final RegionAlert? alert;

  static String _coord(double lat, double lon) {
    final la = '${lat.abs().toStringAsFixed(1)}°${lat < 0 ? 'S' : 'N'}';
    final lo = '${lon.abs().toStringAsFixed(1)}°${lon < 0 ? 'W' : 'E'}';
    return '$la $lo';
  }

  @override
  Widget build(BuildContext context) {
    final a = alert;
    if (a == null) {
      return PrecisionCard(
        ticks: true,
        accent: AppColors.low,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('SEM REGIÃO EM ALERTA',
                color: AppColors.low, dotColor: AppColors.low),
            const SizedBox(height: 10),
            Text('Perímetro estável',
                style: AppType.display(size: 21, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'Nenhum foco dentro do raio das regiões monitoradas no período.',
              style: AppType.body(size: 12.5),
            ),
          ],
        ),
      );
    }

    final strongest = a.hotspots.reduce((x, y) => x.frp >= y.frp ? x : y);
    return PrecisionCard(
      ticks: true,
      accent: a.risk.color,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Eyebrow('ALERTA · RISCO ${a.risk.label.toUpperCase()}',
                        color: a.risk.color, dotColor: a.risk.color),
                    const Spacer(),
                    Text(
                      _coord(a.region.latitude, a.region.longitude),
                      style: AppType.mono(color: AppColors.muted, size: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(a.region.name,
                    style: AppType.display(size: 22, weight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Foco ativo a ${a.nearestKm.toStringAsFixed(0)} km da região monitorada. '
                  'Detecção ${strongest.satellite} / ${strongest.instrument} · ${a.hotspots.length} foco(s) no raio.',
                  style: AppType.body(size: 12.5),
                ),
              ],
            ),
          ),
          const Hairline(),
          IntrinsicHeight(
            child: Row(
              children: [
                _miniCell('DISTÂNCIA', a.nearestKm.toStringAsFixed(0), 'km'),
                const VerticalDivider(width: 1, color: AppColors.hairline),
                _miniCell(
                  'FRP PICO',
                  strongest.frp.toStringAsFixed(1).replaceAll('.', ','),
                  'MW',
                  color: AppColors.high,
                ),
                const VerticalDivider(width: 1, color: AppColors.hairline),
                _miniCell('SENSOR', strongest.satellite, null),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniCell(String label, String value, String? unit,
      {Color color = AppColors.text}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(label, size: 9),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.figureMono(color: color, size: 15)),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 3),
                  Text(unit, style: AppType.mono(color: AppColors.faint, size: 9)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeverityBar extends StatelessWidget {
  const _SeverityBar({required this.alto, required this.medio, required this.baixo});
  final int alto;
  final int medio;
  final int baixo;

  @override
  Widget build(BuildContext context) {
    final total = (alto + medio + baixo).clamp(1, 1 << 30);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Row(
            children: [
              Expanded(
                  flex: alto == 0 ? 0 : alto,
                  child: Container(height: 6, color: AppColors.high)),
              if (alto > 0 && (medio > 0 || baixo > 0)) const SizedBox(width: 2),
              Expanded(
                  flex: medio == 0 ? 0 : medio,
                  child: Container(height: 6, color: AppColors.medium)),
              if (medio > 0 && baixo > 0) const SizedBox(width: 2),
              Expanded(
                  flex: baixo == 0 ? 0 : baixo,
                  child: Container(height: 6, color: AppColors.low)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _legend('ALTO', alto, AppColors.high),
            const SizedBox(width: 18),
            _legend('MÉDIO', medio, AppColors.medium),
            const SizedBox(width: 18),
            _legend('BAIXO', baixo, AppColors.low),
            const Spacer(),
            Text('$total focos', style: AppType.mono(color: AppColors.faint, size: 10)),
          ],
        ),
      ],
    );
  }

  Widget _legend(String l, int v, Color c) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, color: c),
          const SizedBox(width: 6),
          Text('$l ', style: AppType.mono(color: AppColors.muted, size: 10)),
          Text('$v',
              style: AppType.mono(
                  color: AppColors.text, size: 10, weight: FontWeight.w700)),
        ],
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../models/hotspot.dart';
import '../models/risk_level.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';
import '../widgets/state_views.dart';
import 'hotspot_detail_sheet.dart';

class DefesaCivilScreen extends StatefulWidget {
  const DefesaCivilScreen({super.key});
  @override
  State<DefesaCivilScreen> createState() => _DefesaCivilScreenState();
}

class _DefesaCivilScreenState extends State<DefesaCivilScreen> {
  RiskLevel? _filter;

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
        final all = state.bySeverity;
        final list = _filter == null ? all : all.where((h) => h.risk == _filter).toList();
        final alto = state.countByRisk(RiskLevel.alto);
        final urgent = alto > 0;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PrecisionCard(
              ticks: true,
              accent: urgent ? AppColors.high : AppColors.low,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(
                          'PRIORIDADE DE RESPOSTA',
                          color: urgent ? AppColors.high : AppColors.low,
                          dotColor: urgent ? AppColors.high : AppColors.low,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('$alto',
                                style: AppType.figure(
                                    color: urgent ? AppColors.high : AppColors.low,
                                    size: 38)),
                            const SizedBox(width: 8),
                            Text(urgent ? 'focos de risco alto' : 'sem risco alto',
                                style: AppType.body(size: 13)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.totalFrp.toStringAsFixed(0)} MW acumulados · ${state.total} focos no total',
                          style: AppType.mono(color: AppColors.faint, size: 10),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    urgent ? Icons.local_fire_department : Icons.shield_outlined,
                    size: 30,
                    color: urgent ? AppColors.high : AppColors.low,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _chip('TODOS', null),
                const SizedBox(width: 8),
                _chip('ALTO', RiskLevel.alto),
                const SizedBox(width: 8),
                _chip('MÉDIO', RiskLevel.medio),
                const SizedBox(width: 8),
                _chip('BAIXO', RiskLevel.baixo),
              ],
            ),
            const SizedBox(height: 14),
            SectionHeader('01', 'Fila de resposta', trailing: '${list.length} FOCOS'),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 28),
                child: Center(
                  child: Text('NENHUM FOCO NESTE FILTRO',
                      style: AppType.eyebrow(color: AppColors.faint, size: 10)),
                ),
              )
            else
              for (var i = 0; i < list.length; i++) ...[
                _FocoRow(index: i + 1, hotspot: list[i]),
                const Hairline(color: AppColors.hairlineSoft),
              ],
          ],
        );
      },
    );
  }

  Widget _chip(String label, RiskLevel? level) {
    final selected = _filter == level;
    return GestureDetector(
      onTap: () => setState(() => _filter = level),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.ember.withValues(alpha: 0.14) : Colors.transparent,
          border: Border.all(color: selected ? AppColors.ember : AppColors.hairline),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label,
            style: AppType.eyebrow(
                color: selected ? AppColors.ember : AppColors.muted, size: 10)),
      ),
    );
  }
}

class _FocoRow extends StatelessWidget {
  const _FocoRow({required this.index, required this.hotspot});
  final int index;
  final Hotspot hotspot;

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('dd/MM HH:mm').format(hotspot.acquiredAt);
    return InkWell(
      onTap: () => HotspotDetailSheet.show(context, hotspot),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Text(index.toString().padLeft(2, '0'),
                style: AppType.mono(color: AppColors.faint, size: 11)),
            const SizedBox(width: 12),
            Container(width: 3, height: 34, color: hotspot.risk.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${hotspot.latitude.toStringAsFixed(3)}, ${hotspot.longitude.toStringAsFixed(3)}',
                    style: AppType.mono(
                        color: AppColors.text, size: 12.5, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${hotspot.satellite} · ${hotspot.instrument} · $dt UTC',
                    style: AppType.mono(color: AppColors.faint, size: 9.5),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      hotspot.frp.toStringAsFixed(1).replaceAll('.', ','),
                      style: AppType.figureMono(color: hotspot.risk.color, size: 16),
                    ),
                    const SizedBox(width: 3),
                    Text('MW', style: AppType.mono(color: AppColors.faint, size: 9)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(hotspot.risk.label.toUpperCase(),
                    style: AppType.eyebrow(color: hotspot.risk.color, size: 8.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

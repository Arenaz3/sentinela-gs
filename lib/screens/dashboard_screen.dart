import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/hotspot_repository.dart';
import '../models/risk_level.dart';
import '../state/hotspots_provider.dart';
import '../state/regions_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';

/// Painel com indicadores agregados dos focos de calor.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HotspotsProvider>();
    final regions = context.watch<RegionsProvider>();
    final activeAlerts = regions.activeAlertCount(hp.hotspots);

    final alto = hp.countByRisk(RiskLevel.alto);
    final medio = hp.countByRisk(RiskLevel.medio);
    final baixo = hp.countByRisk(RiskLevel.baixo);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SourceChip(source: hp.source, updatedAt: hp.lastUpdated),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
          children: [
            StatCard(
              label: 'Focos detectados',
              value: '${hp.total}',
              icon: Icons.local_fire_department,
              color: AppColors.orange,
            ),
            StatCard(
              label: 'Risco alto',
              value: '$alto',
              icon: Icons.priority_high,
              color: AppColors.red,
            ),
            StatCard(
              label: 'Energia radiativa',
              value: hp.totalFrp.toStringAsFixed(0),
              sublabel: 'MW (FRP total)',
              icon: Icons.bolt,
              color: AppColors.blue,
            ),
            StatCard(
              label: 'Regiões em alerta',
              value: '$activeAlerts',
              sublabel: 'de ${regions.regions.length} monitoradas',
              icon: Icons.notifications_active,
              color: activeAlerts > 0 ? AppColors.red : AppColors.green,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _RiskDistributionCard(alto: alto, medio: medio, baixo: baixo),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.source, required this.updatedAt});
  final DataSource source;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final live = source == DataSource.live;
    final color = live ? AppColors.green : AppColors.orange;
    final label = live ? 'NASA FIRMS · ao vivo' : 'Dados de amostra';
    final time = updatedAt == null
        ? ''
        : ' · ${updatedAt!.hour.toString().padLeft(2, '0')}:${updatedAt!.minute.toString().padLeft(2, '0')}';
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('$label$time',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
      ],
    );
  }
}

class _RiskDistributionCard extends StatelessWidget {
  const _RiskDistributionCard({
    required this.alto,
    required this.medio,
    required this.baixo,
  });

  final int alto;
  final int medio;
  final int baixo;

  @override
  Widget build(BuildContext context) {
    final total = alto + medio + baixo;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribuição por risco',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 170,
            child: total == 0
                ? const Center(
                    child: Text('Sem dados',
                        style: TextStyle(color: AppColors.textMuted)))
                : Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 42,
                            sections: [
                              if (alto > 0)
                                _section(RiskLevel.alto, alto, total),
                              if (medio > 0)
                                _section(RiskLevel.medio, medio, total),
                              if (baixo > 0)
                                _section(RiskLevel.baixo, baixo, total),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _legend(RiskLevel.alto, alto),
                            _legend(RiskLevel.medio, medio),
                            _legend(RiskLevel.baixo, baixo),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  PieChartSectionData _section(RiskLevel r, int value, int total) {
    final pct = (value / total * 100).round();
    return PieChartSectionData(
      value: value.toDouble(),
      color: r.color,
      title: '$pct%',
      radius: 50,
      titleStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    );
  }

  Widget _legend(RiskLevel r, int value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(color: r.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text('${r.label}: $value',
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 13.5)),
          ],
        ),
      );
}

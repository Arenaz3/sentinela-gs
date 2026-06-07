import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/hotspot.dart';
import '../models/risk_level.dart';
import '../state/hotspots_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/risk_badge.dart';
import 'hotspot_detail_sheet.dart';

/// Painel de apoio à Defesa Civil: focos priorizados por severidade,
/// com filtro por nível de risco.
class DefesaCivilScreen extends StatefulWidget {
  const DefesaCivilScreen({super.key});

  @override
  State<DefesaCivilScreen> createState() => _DefesaCivilScreenState();
}

class _DefesaCivilScreenState extends State<DefesaCivilScreen> {
  RiskLevel? _filter; // null = todos

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HotspotsProvider>();
    final all = hp.bySeverity;
    final list =
        _filter == null ? all : all.where((h) => h.risk == _filter).toList();
    final alto = hp.countByRisk(RiskLevel.alto);

    return Column(
      children: [
        _PriorityBanner(altoCount: alto, totalFrp: hp.totalFrp),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _chip('Todos', null),
              const SizedBox(width: 8),
              _chip('Alto', RiskLevel.alto),
              const SizedBox(width: 8),
              _chip('Médio', RiskLevel.medio),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: Text('Nenhum foco neste filtro',
                      style: TextStyle(color: AppColors.textMuted)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _FocoTile(list[i]),
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, RiskLevel? level) {
    final selected = _filter == level;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = level),
      backgroundColor: AppColors.surfaceAlt,
      selectedColor: AppColors.orange.withValues(alpha: 0.22),
      side: BorderSide(
        color: selected ? AppColors.orange : AppColors.border,
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.orange : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      showCheckmark: false,
    );
  }
}

class _PriorityBanner extends StatelessWidget {
  const _PriorityBanner({required this.altoCount, required this.totalFrp});
  final int altoCount;
  final double totalFrp;

  @override
  Widget build(BuildContext context) {
    final urgent = altoCount > 0;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: urgent
              ? [AppColors.red.withValues(alpha: 0.22), AppColors.surface]
              : [AppColors.green.withValues(alpha: 0.18), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: urgent ? AppColors.red.withValues(alpha: 0.5) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(urgent ? Icons.local_fire_department : Icons.shield_outlined,
              color: urgent ? AppColors.red : AppColors.green, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  urgent
                      ? '$altoCount foco(s) de risco alto'
                      : 'Sem focos de risco alto',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Prioridade de resposta · ${totalFrp.toStringAsFixed(0)} MW acumulados',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FocoTile extends StatelessWidget {
  const _FocoTile(this.hotspot);
  final Hotspot hotspot;

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('dd/MM HH:mm').format(hotspot.acquiredAt);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      onTap: () => HotspotDetailSheet.show(context, hotspot),
      leading: Icon(hotspot.risk.icon, color: hotspot.risk.color),
      title: Text(
        '${hotspot.latitude.toStringAsFixed(3)}, ${hotspot.longitude.toStringAsFixed(3)}',
        style: const TextStyle(
            color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14.5),
      ),
      subtitle: Text(
        '${hotspot.frp.toStringAsFixed(1)} MW · ${hotspot.satellite} · $dt UTC',
        style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
      ),
      trailing: RiskBadge(hotspot.risk, compact: true),
    );
  }
}

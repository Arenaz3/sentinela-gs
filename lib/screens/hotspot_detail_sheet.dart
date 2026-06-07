import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hotspot.dart';
import '../theme/app_theme.dart';
import '../widgets/risk_badge.dart';

/// Bottom sheet com os detalhes técnicos de um foco de calor.
class HotspotDetailSheet extends StatelessWidget {
  const HotspotDetailSheet(this.hotspot, {super.key});

  final Hotspot hotspot;

  static void show(BuildContext context, Hotspot hotspot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => HotspotDetailSheet(hotspot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('dd/MM/yyyy • HH:mm').format(hotspot.acquiredAt);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(hotspot.risk.icon, color: hotspot.risk.color, size: 26),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Foco de calor',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              RiskBadge(hotspot.risk),
            ],
          ),
          const SizedBox(height: 16),
          _row('Coordenadas',
              '${hotspot.latitude.toStringAsFixed(4)}, ${hotspot.longitude.toStringAsFixed(4)}'),
          _row('Detecção', '$dt UTC'),
          _row('Satélite', '${hotspot.satellite} (${hotspot.instrument})'),
          _row('Período', hotspot.isNight ? 'Noite' : 'Dia'),
          _row('Confiança', '${hotspot.confidence}%'),
          _row('FRP (potência radiativa)',
              '${hotspot.frp.toStringAsFixed(1)} MW'),
          _row('Brilho', '${hotspot.brightness.toStringAsFixed(1)} K'),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13.5,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

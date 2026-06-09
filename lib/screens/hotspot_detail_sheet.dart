import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hotspot.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';

/// Detalhe técnico de um foco — bottom sheet em precisão.
class HotspotDetailSheet extends StatelessWidget {
  const HotspotDetailSheet(this.hotspot, {super.key});
  final Hotspot hotspot;

  static void show(BuildContext context, Hotspot hotspot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        side: BorderSide(color: AppColors.hairline),
      ),
      builder: (_) => HotspotDetailSheet(hotspot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('dd/MM/yyyy · HH:mm').format(hotspot.acquiredAt);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Eyebrow('FOCO DE CALOR', color: AppColors.muted),
              const Spacer(),
              Eyebrow(hotspot.risk.label.toUpperCase(),
                  color: hotspot.risk.color, dotColor: hotspot.risk.color),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(hotspot.frp.toStringAsFixed(1).replaceAll('.', ','),
                  style: AppType.figure(color: hotspot.risk.color, size: 40)),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('MW · FRP', style: AppType.mono(color: AppColors.faint, size: 11)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Hairline(),
          _row('Coordenadas',
              '${hotspot.latitude.toStringAsFixed(4)}, ${hotspot.longitude.toStringAsFixed(4)}'),
          const Hairline(color: AppColors.hairlineSoft),
          _row('Detecção', '$dt UTC'),
          const Hairline(color: AppColors.hairlineSoft),
          _row('Satélite / sensor', '${hotspot.satellite} · ${hotspot.instrument}'),
          const Hairline(color: AppColors.hairlineSoft),
          _row('Período', hotspot.isNight ? 'Noite' : 'Dia'),
          const Hairline(color: AppColors.hairlineSoft),
          _row('Confiança', '${hotspot.confidence}%'),
          const Hairline(color: AppColors.hairlineSoft),
          _row('Brilho', '${hotspot.brightness.toStringAsFixed(1)} K'),
          const Hairline(),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Expanded(child: Eyebrow(label, size: 9.5)),
            Text(value, style: AppType.mono(color: AppColors.text, size: 12.5, weight: FontWeight.w500)),
          ],
        ),
      );
}

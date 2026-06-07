import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../models/monitored_region.dart';
import '../models/region_alert.dart';
import '../state/hotspots_provider.dart';
import '../state/regions_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/risk_badge.dart';

/// Lista e gerência das regiões monitoradas, com o status de alerta de cada.
class RegionsScreen extends StatelessWidget {
  const RegionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final regionsProvider = context.watch<RegionsProvider>();
    final hotspots = context.watch<HotspotsProvider>().hotspots;
    final alerts = regionsProvider.alerts(hotspots);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDialog(context),
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.bg,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Região'),
      ),
      body: alerts.isEmpty
          ? const Center(
              child: Text('Nenhuma região monitorada.\nToque em "Região".',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _RegionCard(
                alert: alerts[i],
                onDelete: () =>
                    context.read<RegionsProvider>().remove(alerts[i].region.id),
              ),
            ),
    );
  }

  void _openAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _AddRegionDialog(),
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({required this.alert, required this.onDelete});
  final RegionAlert alert;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final r = alert.region;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: alert.hasFire
              ? alert.risk.color.withValues(alpha: 0.6)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (alert.hasFire) RiskBadge(alert.risk, compact: true),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AppColors.textMuted),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${r.latitude.toStringAsFixed(3)}, ${r.longitude.toStringAsFixed(3)} · raio ${r.radiusKm.toStringAsFixed(0)} km',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                alert.hasFire ? Icons.warning_amber_rounded : Icons.check_circle,
                size: 16,
                color: alert.hasFire ? alert.risk.color : AppColors.green,
              ),
              const SizedBox(width: 6),
              Text(
                alert.hasFire
                    ? '${alert.hotspots.length} foco(s) · mais próximo a ${alert.nearestKm.toStringAsFixed(1)} km'
                    : 'Sem focos no raio',
                style: TextStyle(
                  color: alert.hasFire ? alert.risk.color : AppColors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddRegionDialog extends StatefulWidget {
  const _AddRegionDialog();

  @override
  State<_AddRegionDialog> createState() => _AddRegionDialogState();
}

class _AddRegionDialogState extends State<_AddRegionDialog> {
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  double _radius = 50;
  bool _locating = false;

  @override
  void dispose() {
    _name.dispose();
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw Exception('Permissão de localização negada');
      }
      final pos = await Geolocator.getCurrentPosition();
      _lat.text = pos.latitude.toStringAsFixed(4);
      _lon.text = pos.longitude.toStringAsFixed(4);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível obter a localização')),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _save() {
    final lat = double.tryParse(_lat.text.replaceAll(',', '.'));
    final lon = double.tryParse(_lon.text.replaceAll(',', '.'));
    if (_name.text.trim().isEmpty || lat == null || lon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha nome e coordenadas válidas')),
      );
      return;
    }
    final provider = context.read<RegionsProvider>();
    provider.add(MonitoredRegion(
      id: provider.newId(),
      name: _name.text.trim(),
      latitude: lat,
      longitude: lon,
      radiusKm: _radius,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Nova região monitorada'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nome (ex.: Fazenda, cidade)'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _lon,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _locating ? null : _useMyLocation,
                icon: _locating
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location, size: 18),
                label: const Text('Usar minha localização'),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('Raio', style: TextStyle(color: AppColors.textMuted)),
                Expanded(
                  child: Slider(
                    value: _radius,
                    min: 10,
                    max: 200,
                    divisions: 19,
                    label: '${_radius.toStringAsFixed(0)} km',
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                ),
                Text('${_radius.toStringAsFixed(0)} km',
                    style: const TextStyle(color: AppColors.textPrimary)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Salvar')),
      ],
    );
  }
}

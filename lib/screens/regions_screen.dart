import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/regions/regions_bloc.dart';
import '../models/hotspot.dart';
import '../models/monitored_region.dart';
import '../models/region_alert.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';

class RegionsScreen extends StatelessWidget {
  const RegionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final regionsState = context.watch<RegionsBloc>().state;
    final hotspotsState = context.watch<HotspotsBloc>().state;
    final hotspots = hotspotsState is HotspotsLoaded ? hotspotsState.hotspots : const <Hotspot>[];
    final alerts = regionsState.alerts(hotspots);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showDialog(context: context, builder: (_) => const _AddRegionDialog()),
        backgroundColor: AppColors.ember,
        foregroundColor: AppColors.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        icon: const Icon(Icons.add, size: 20),
        label: Text('REGIÃO', style: AppType.eyebrow(color: AppColors.bg, size: 11)),
      ),
      body: alerts.isEmpty
          ? Center(
              child: Text('NENHUMA REGIÃO MONITORADA',
                  style: AppType.eyebrow(color: AppColors.faint, size: 11)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                Row(
                  children: [
                    const Eyebrow('PERÍMETROS MONITORADOS', size: 10),
                    const Spacer(),
                    Text('${alerts.length}',
                        style: AppType.mono(color: AppColors.faint, size: 10)),
                  ],
                ),
                const SizedBox(height: 8),
                const Hairline(),
                const SizedBox(height: 16),
                for (final a in alerts) ...[
                  _RegionCard(
                    alert: a,
                    onDelete: () => context
                        .read<RegionsBloc>()
                        .add(RegionRemoved(a.region.id)),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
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
    final fire = alert.hasFire;
    final accent = fire ? alert.risk.color : AppColors.low;
    return PrecisionCard(
      accent: accent,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Eyebrow(
                fire ? 'EM ALERTA · ${alert.risk.label.toUpperCase()}' : 'ESTÁVEL',
                color: accent,
                dotColor: accent,
                size: 9.5,
              ),
              const Spacer(),
              InkWell(
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: AppColors.faint),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(r.name, style: AppType.display(size: 17, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            '${r.latitude.toStringAsFixed(3)}, ${r.longitude.toStringAsFixed(3)}  ·  raio ${r.radiusKm.toStringAsFixed(0)} km',
            style: AppType.mono(color: AppColors.muted, size: 10.5),
          ),
          const SizedBox(height: 12),
          const Hairline(color: AppColors.hairlineSoft),
          const SizedBox(height: 12),
          Text(
            fire
                ? '${alert.hotspots.length} FOCO(S) NO RAIO · MAIS PRÓXIMO A ${alert.nearestKm.toStringAsFixed(1)} KM'
                : 'SEM FOCOS NO RAIO',
            style: AppType.mono(
                color: accent, size: 10, weight: FontWeight.w600, spacing: 0.8),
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
        throw Exception('Permissão negada');
      }
      final pos = await Geolocator.getCurrentPosition();
      _lat.text = pos.latitude.toStringAsFixed(4);
      _lon.text = pos.longitude.toStringAsFixed(4);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Não foi possível obter a localização')),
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
        const SnackBar(
            content: Text('Preencha nome e coordenadas válidas')),
      );
      return;
    }
    context.read<RegionsBloc>().add(RegionAdded(MonitoredRegion(
      id: RegionsBloc.newId(),
      name: _name.text.trim(),
      latitude: lat,
      longitude: lon,
      radiusKm: _radius,
    )));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: AppColors.hairline),
      ),
      title: Text('NOVA REGIÃO',
          style: AppType.eyebrow(color: AppColors.text, size: 12)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              style: AppType.body(color: AppColors.text, size: 13),
              decoration:
                  const InputDecoration(labelText: 'Nome (fazenda, cidade…)'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    style: AppType.mono(color: AppColors.text, size: 12),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _lon,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    style: AppType.mono(color: AppColors.text, size: 12),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _locating ? null : _useMyLocation,
                icon: _locating
                    ? const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location,
                        size: 16, color: AppColors.blue),
                label: Text('USAR MINHA LOCALIZAÇÃO',
                    style: AppType.eyebrow(color: AppColors.blue, size: 9.5)),
              ),
            ),
            Row(
              children: [
                Text('RAIO', style: AppType.eyebrow(color: AppColors.muted, size: 9.5)),
                Expanded(
                  child: Slider(
                    value: _radius,
                    min: 10,
                    max: 200,
                    divisions: 19,
                    activeColor: AppColors.ember,
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                ),
                Text('${_radius.toStringAsFixed(0)} KM',
                    style: AppType.mono(color: AppColors.text, size: 11)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('CANCELAR',
              style: AppType.eyebrow(color: AppColors.muted, size: 11)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.bg,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: _save,
          child: Text('SALVAR',
              style: AppType.eyebrow(color: AppColors.bg, size: 11)),
        ),
      ],
    );
  }
}

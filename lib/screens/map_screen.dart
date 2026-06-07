import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/risk_level.dart';
import '../state/hotspots_provider.dart';
import '../state/regions_provider.dart';
import '../theme/app_theme.dart';
import 'hotspot_detail_sheet.dart';

/// Mapa interativo com os focos de calor (coloridos por risco) e os raios
/// das regiões monitoradas. Tiles do OpenStreetMap.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  static const _brazilCenter = LatLng(-14.5, -52.0);

  @override
  Widget build(BuildContext context) {
    final hotspots = context.watch<HotspotsProvider>().hotspots;
    final regions = context.watch<RegionsProvider>().regions;

    // Limita a quantidade de marcadores renderizados por desempenho.
    final shown = hotspots.length > 600 ? hotspots.sublist(0, 600) : hotspots;

    return Stack(
      children: [
        FlutterMap(
          options: const MapOptions(
            initialCenter: _brazilCenter,
            initialZoom: 4.2,
            minZoom: 3,
            maxZoom: 16,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.sync.sentinela',
              tileBuilder: _darkTileBuilder,
            ),
            CircleLayer(
              circles: [
                for (final r in regions)
                  CircleMarker(
                    point: LatLng(r.latitude, r.longitude),
                    radius: r.radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: AppColors.blue.withValues(alpha: 0.10),
                    borderColor: AppColors.blue.withValues(alpha: 0.7),
                    borderStrokeWidth: 1.5,
                  ),
              ],
            ),
            MarkerLayer(
              markers: [
                for (final h in shown)
                  Marker(
                    point: LatLng(h.latitude, h.longitude),
                    width: 18,
                    height: 18,
                    child: GestureDetector(
                      onTap: () => HotspotDetailSheet.show(context, h),
                      child: _Dot(color: h.risk.color),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const Positioned(
          left: 12,
          bottom: 10,
          child: _Attribution(),
        ),
        const Positioned(
          right: 12,
          top: 12,
          child: _Legend(),
        ),
      ],
    );
  }

  /// Escurece os tiles do OSM para combinar com o dark mode.
  static Widget _darkTileBuilder(
    BuildContext context,
    Widget tile,
    TileImage image,
  ) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.6, 0, 0, 0, 200, //
        0, -0.6, 0, 0, 200, //
        0, 0, -0.6, 0, 200, //
        0, 0, 0, 1, 0, //
      ]),
      child: tile,
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6, spreadRadius: 1),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Risco',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final r in RiskLevel.values) _legendRow(r),
        ],
      ),
    );
  }

  Widget _legendRow(RiskLevel r) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: r.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              r.label,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
            ),
          ],
        ),
      );
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '© OpenStreetMap · Focos: NASA FIRMS',
        style: TextStyle(color: AppColors.textMuted, fontSize: 10),
      ),
    );
  }
}

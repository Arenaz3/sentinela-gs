import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/regions/regions_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../models/hotspot.dart';
import '../models/risk_level.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';
import '../widgets/state_views.dart';
import 'hotspot_detail_sheet.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  static const _brazilCenter = LatLng(-14.5, -52.0);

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

        final hotspots = hotspotsState is HotspotsLoaded
            ? hotspotsState.hotspots
            : const <Hotspot>[];
        final shown = hotspots.length > 600 ? hotspots.sublist(0, 600) : hotspots;
        final regions = context.watch<RegionsBloc>().state.regions;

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
                        color: AppColors.blue.withValues(alpha: 0.07),
                        borderColor: AppColors.blue.withValues(alpha: 0.6),
                        borderStrokeWidth: 1,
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
            const Positioned(left: 16, top: 14, child: _HudChip()),
            const Positioned(right: 16, top: 14, child: _Legend()),
            const Positioned(left: 16, bottom: 12, child: _Attribution()),
          ],
        );
      },
    );
  }

  static Widget _darkTileBuilder(
      BuildContext context, Widget tile, TileImage image) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.62, 0, 0, 0, 190,
        0, -0.62, 0, 0, 190,
        0, 0, -0.62, 0, 190,
        0, 0, 0, 1, 0,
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
        border: Border.all(color: AppColors.bg, width: 1.4),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 7, spreadRadius: 1)
        ],
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow(
            'SCAN AO VIVO',
            color: AppColors.blue,
            dotColor: AppColors.blue,
            size: 9.5,
          ),
          const SizedBox(height: 4),
          Text('MODIS · VIIRS', style: AppType.mono(color: AppColors.muted, size: 9)),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Eyebrow('RISCO', size: 9),
          const SizedBox(height: 7),
          for (final r in RiskLevel.values) _row(r),
        ],
      ),
    );
  }

  Widget _row(RiskLevel r) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, color: r.color),
            const SizedBox(width: 8),
            Text(r.label.toUpperCase(),
                style: AppType.mono(color: AppColors.text, size: 10)),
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
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        '© OPENSTREETMAP · FOCOS: NASA FIRMS',
        style: AppType.mono(color: AppColors.faint, size: 8.5, spacing: 0.5),
      ),
    );
  }
}

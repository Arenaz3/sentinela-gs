import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/regions/regions_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';
import '../widgets/precision.dart';
import '../widgets/settings_dialog.dart';
import 'defesa_civil_screen.dart';
import 'map_screen.dart';
import 'overview_screen.dart';
import 'regions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _titles = ['VISÃO GERAL', 'MAPA', 'REGIÕES', 'DEFESA CIVIL'];

  void _refresh() {
    final settings = context.read<SettingsBloc>().state;
    context.read<HotspotsBloc>().add(HotspotsRefreshRequested(
      mapKey: settings.mapKey,
      dayRange: settings.dayRange,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hotspotsState = context.watch<HotspotsBloc>().state;
    final settings = context.watch<SettingsBloc>().state;
    final regionsState = context.watch<RegionsBloc>().state;

    final activeAlerts = regionsState.activeAlertCount(
      hotspotsState is HotspotsLoaded ? hotspotsState.hotspots : [],
    );

    const pages = [
      OverviewScreen(),
      MapScreen(),
      RegionsScreen(),
      DefesaCivilScreen(),
    ];

    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (prev, curr) => !prev.loaded && curr.loaded,
      listener: (context, state) => _refresh(),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 52,
          titleSpacing: 20,
          title: Row(
            children: [
              Container(width: 7, height: 7, color: AppColors.ember),
              const SizedBox(width: 10),
              Text(_titles[_index], style: AppType.eyebrow(color: AppColors.text, size: 11)),
            ],
          ),
          actions: [
            _DayRangeMenu(
              value: settings.dayRange,
              onChanged: (d) {
                context.read<SettingsBloc>().add(DayRangeChanged(d));
                final updated = context.read<SettingsBloc>().state;
                context.read<HotspotsBloc>().add(HotspotsRefreshRequested(
                  mapKey: updated.mapKey,
                  dayRange: d,
                ));
              },
            ),
            IconButton(
              tooltip: 'Atualizar',
              onPressed: hotspotsState is HotspotsLoading ? null : _refresh,
              icon: const Icon(Icons.refresh, size: 20, color: AppColors.muted),
            ),
            IconButton(
              tooltip: 'Configurações',
              onPressed: () => showSettingsDialog(context),
              icon: const Icon(Icons.tune, size: 19, color: AppColors.muted),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: hotspotsState is HotspotsLoading
                ? const LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.ember,
                    backgroundColor: AppColors.hairline,
                  )
                : const Hairline(),
          ),
        ),
        body: Stack(
          children: [
            const HorizonGlow(),
            IndexedStack(index: _index, children: pages),
          ],
        ),
        bottomNavigationBar: _NavBar(
          index: _index,
          alerts: activeAlerts,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }


}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.alerts, required this.onTap});
  final int index;
  final int alerts;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.grid_view_outlined, Icons.grid_view, 'VISÃO'),
    (Icons.public_outlined, Icons.public, 'MAPA'),
    (Icons.place_outlined, Icons.place, 'REGIÕES'),
    (Icons.shield_outlined, Icons.shield, 'DEFESA'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: _item(i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(int i) {
    final active = i == index;
    final color = active ? AppColors.ember : AppColors.muted;
    final showBadge = i == 2 && alerts > 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (active)
          Container(
            width: 18,
            height: 2,
            color: AppColors.ember,
            margin: const EdgeInsets.only(bottom: 8),
          )
        else
          const SizedBox(height: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(active ? _items[i].$2 : _items[i].$1, size: 20, color: color),
            if (showBadge)
              Positioned(
                right: -7,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.high,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  constraints: const BoxConstraints(minWidth: 14),
                  child: Text(
                    '$alerts',
                    textAlign: TextAlign.center,
                    style: AppType.mono(
                        color: AppColors.bg, size: 9, weight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(_items[i].$3, style: AppType.eyebrow(color: color, size: 8.5)),
      ],
    );
  }
}

class _DayRangeMenu extends StatelessWidget {
  const _DayRangeMenu({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Período',
      initialValue: value,
      color: AppColors.surface,
      onSelected: onChanged,
      itemBuilder: (_) => SettingsState.dayRangeLabels.entries
          .map((e) => PopupMenuItem(
                value: e.key,
                child: Text(e.value,
                    style: AppType.mono(color: AppColors.text, size: 12)),
              ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.hairline),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              SettingsState.dayRangeLabels[value] ?? '${value}D',
              style: AppType.mono(
                  color: AppColors.text, size: 11, weight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/hotspots_provider.dart';
import '../state/regions_provider.dart';
import '../state/settings_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'defesa_civil_screen.dart';
import 'map_screen.dart';
import 'regions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _titles = ['Mapa', 'Painel', 'Regiões', 'Defesa Civil'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final settings = context.read<SettingsProvider>();
    await context.read<HotspotsProvider>().refresh(
          mapKey: settings.mapKey,
          dayRange: settings.dayRange,
        );
  }

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HotspotsProvider>();
    final settings = context.watch<SettingsProvider>();
    final regions = context.watch<RegionsProvider>();
    final activeAlerts = regions.activeAlertCount(hp.hotspots);

    final pages = const [
      MapScreen(),
      DashboardScreen(),
      RegionsScreen(),
      DefesaCivilScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.satellite_alt, color: AppColors.orange, size: 22),
            const SizedBox(width: 8),
            Text('Sentinela',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Text('· ${_titles[_index]}',
                style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ],
        ),
        actions: [
          _DayRangeMenu(
            value: settings.dayRange,
            onChanged: (d) {
              settings.setDayRange(d);
              _refresh();
            },
          ),
          IconButton(
            tooltip: 'Atualizar',
            onPressed: hp.loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configurações',
            onPressed: () => _openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
        bottom: hp.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Mapa'),
          const NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Painel'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: activeAlerts > 0,
              label: Text('$activeAlerts'),
              child: const Icon(Icons.place_outlined),
            ),
            selectedIcon: const Icon(Icons.place),
            label: 'Regiões',
          ),
          const NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield),
              label: 'Defesa Civil'),
        ],
      ),
    );
  }

  void _openSettings(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    final controller = TextEditingController(text: settings.mapKey);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Configurações'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chave da API NASA FIRMS (gratuita). Sem chave, o app usa o dataset de amostra.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'MAP_KEY',
                hintText: 'cole sua MAP_KEY aqui',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'firms.modaps.eosdis.nasa.gov/api/map_key',
              style: TextStyle(color: AppColors.blue, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.dark_mode_outlined,
                    size: 18, color: AppColors.textMuted),
                const SizedBox(width: 8),
                const Expanded(child: Text('Tema escuro')),
                Switch(
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (_) => settings.toggleTheme(),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: () async {
              await settings.setMapKey(controller.text);
              if (context.mounted) Navigator.of(context).pop();
              _refresh();
            },
            child: const Text('Salvar e atualizar'),
          ),
        ],
      ),
    );
  }
}

class _DayRangeMenu extends StatelessWidget {
  const _DayRangeMenu({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  static const _labels = {1: '24h', 2: '48h', 7: '7 dias'};

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Período',
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => _labels.entries
          .map((e) => PopupMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            const Icon(Icons.schedule, size: 18),
            const SizedBox(width: 4),
            Text(_labels[value] ?? '24h',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

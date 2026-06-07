import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/hotspot_repository.dart';
import 'data/region_store.dart';
import 'state/hotspots_provider.dart';
import 'state/regions_provider.dart';
import 'state/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = RegionStore();
  final repository = HotspotRepository();

  final settings = SettingsProvider(store);
  final regions = RegionsProvider(store);

  // Carrega configurações e regiões persistidas antes de desenhar a UI.
  await Future.wait([settings.load(), regions.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: regions),
        ChangeNotifierProvider(create: (_) => HotspotsProvider(repository)),
      ],
      child: const SentinelaApp(),
    ),
  );
}

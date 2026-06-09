import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'di/injection.dart';
import 'state/hotspots_provider.dart';
import 'state/regions_provider.dart';
import 'state/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setupInjection();

  final settings = getIt<SettingsProvider>();
  final regions = getIt<RegionsProvider>();

  await Future.wait([settings.load(), regions.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: regions),
        ChangeNotifierProvider.value(value: getIt<HotspotsProvider>()),
      ],
      child: const SentinelaApp(),
    ),
  );
}

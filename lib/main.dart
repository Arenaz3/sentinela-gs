import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'blocs/hotspots/hotspots_bloc.dart';
import 'blocs/regions/regions_bloc.dart';
import 'blocs/settings/settings_bloc.dart';
import 'di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupInjection();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<SettingsBloc>()..add(SettingsLoadRequested()),
        ),
        BlocProvider(
          create: (_) => getIt<RegionsBloc>()..add(RegionsLoadRequested()),
        ),
        BlocProvider(
          create: (_) => getIt<HotspotsBloc>(),
        ),
      ],
      child: const SentinelaApp(),
    ),
  );
}

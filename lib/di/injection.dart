import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../data/firms_api.dart';
import '../data/hotspot_repository.dart';
import '../data/region_store.dart';
import '../state/hotspots_provider.dart';
import '../state/regions_provider.dart';
import '../state/settings_provider.dart';

final getIt = GetIt.instance;

void setupInjection() {
  getIt.registerSingleton<http.Client>(http.Client());

  getIt.registerSingleton<FirmsApi>(
    FirmsApi(client: getIt<http.Client>()),
  );

  getIt.registerSingleton<HotspotRepository>(
    HotspotRepository(api: getIt<FirmsApi>()),
  );

  getIt.registerSingleton<RegionStore>(RegionStore());

  getIt.registerSingleton<SettingsProvider>(
    SettingsProvider(getIt<RegionStore>()),
  );

  getIt.registerSingleton<RegionsProvider>(
    RegionsProvider(getIt<RegionStore>()),
  );

  getIt.registerSingleton<HotspotsProvider>(
    HotspotsProvider(getIt<HotspotRepository>()),
  );
}

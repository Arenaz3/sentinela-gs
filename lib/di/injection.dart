import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../blocs/hotspots/hotspots_bloc.dart';
import '../blocs/regions/regions_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../data/firms_api.dart';
import '../data/hotspot_repository.dart';
import '../data/region_store.dart';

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

  getIt.registerFactory<SettingsBloc>(
    () => SettingsBloc(getIt<RegionStore>()),
  );

  getIt.registerFactory<RegionsBloc>(
    () => RegionsBloc(getIt<RegionStore>()),
  );

  getIt.registerFactory<HotspotsBloc>(
    () => HotspotsBloc(getIt<HotspotRepository>()),
  );
}

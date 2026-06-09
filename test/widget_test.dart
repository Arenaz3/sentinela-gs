import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sentinela/app.dart';
import 'package:sentinela/blocs/hotspots/hotspots_bloc.dart';
import 'package:sentinela/blocs/regions/regions_bloc.dart';
import 'package:sentinela/blocs/settings/settings_bloc.dart';
import 'package:sentinela/data/hotspot_repository.dart';
import 'package:sentinela/data/region_store.dart';

void main() {
  testWidgets('SentinelaApp smoke test — renders without crashing',
      (WidgetTester tester) async {
    final regionStore = RegionStore();
    final repo = HotspotRepository();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsBloc(regionStore),
          ),
          BlocProvider(
            create: (_) => RegionsBloc(regionStore),
          ),
          BlocProvider(
            create: (_) => HotspotsBloc(repo),
          ),
        ],
        child: const SentinelaApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

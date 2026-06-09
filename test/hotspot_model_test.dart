import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/models/hotspot.dart';

void main() {
  test('Hotspot.fromJson parses sample_hotspots.json correctly', () {
    final file = File('test/fixtures/sample_hotspots.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final list = (json['hotspots'] as List<dynamic>)
        .map((e) => Hotspot.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(list.length, greaterThan(0));

    for (final h in list) {
      expect(h.latitude, inInclusiveRange(-35.0, 6.0));
      expect(h.longitude, inInclusiveRange(-74.0, -34.0));
      expect(h.frp, greaterThanOrEqualTo(0.0));
      expect(h.acquiredAt, isA<DateTime>());
    }
  });
}

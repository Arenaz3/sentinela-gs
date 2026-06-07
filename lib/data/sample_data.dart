import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/hotspot.dart';

/// Carrega o dataset de amostra embarcado (`assets/sample_hotspots.json`),
/// usado como fallback quando não há `MAP_KEY` configurada ou a chamada à
/// API NASA FIRMS falha (sem rede, quota, etc.). Garante que o app sempre
/// tenha dados para demonstrar a experiência.
class SampleData {
  SampleData._();

  static Future<List<Hotspot>> load() async {
    final raw = await rootBundle.loadString('assets/sample_hotspots.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final list = (json['hotspots'] as List<dynamic>);
    return list
        .map((e) => Hotspot.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

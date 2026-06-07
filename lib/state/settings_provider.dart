import 'package:flutter/material.dart';
import '../data/region_store.dart';

/// Configurações da aplicação: chave da API FIRMS, tema e janela de tempo
/// dos focos (1, 2 ou 7 dias).
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._store);

  final RegionStore _store;

  String _mapKey = '';
  ThemeMode _themeMode = ThemeMode.dark;
  int _dayRange = 1;

  String get mapKey => _mapKey;
  ThemeMode get themeMode => _themeMode;
  int get dayRange => _dayRange;
  bool get hasKey => _mapKey.trim().isNotEmpty;

  Future<void> load() async {
    _mapKey = await _store.loadMapKey();
    notifyListeners();
  }

  Future<void> setMapKey(String key) async {
    _mapKey = key.trim();
    await _store.saveMapKey(_mapKey);
    notifyListeners();
  }

  void setDayRange(int days) {
    if (days == _dayRange) return;
    _dayRange = days;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

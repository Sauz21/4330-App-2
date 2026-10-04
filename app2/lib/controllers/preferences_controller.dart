import 'package:flutter/foundation.dart';

import '../models/clothing_preferences.dart';
import '../services/clothing_preferences_service.dart';

/// Holds the user's clothing temperature preferences and persists edits.
class PreferencesController extends ChangeNotifier {
  PreferencesController(this._service)
      : _preferences = _service.load();

  final ClothingPreferencesService _service;
  ClothingPreferences _preferences;

  ClothingPreferences get preferences => _preferences;

  Future<void> setRange(String itemName, TemperatureRange range) async {
    _preferences = _preferences.withRange(itemName, range);
    notifyListeners();
    await _service.save(_preferences);
  }

  Future<void> resetItem(String itemName) async {
    if (!_preferences.hasOverrideFor(itemName)) return;
    _preferences = _preferences.withoutRange(itemName);
    notifyListeners();
    await _service.save(_preferences);
  }

  Future<void> resetAll() async {
    if (_preferences.isEmpty) return;
    _preferences = const ClothingPreferences();
    notifyListeners();
    await _service.save(_preferences);
  }
}

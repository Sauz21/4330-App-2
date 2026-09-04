import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing_preferences.dart';

/// Stores the user's clothing temperature preferences on the device.
class ClothingPreferencesService {
  ClothingPreferencesService(this._preferences);

  static const _preferencesKey = 'clothing_temperature_preferences';
  final SharedPreferences _preferences;

  ClothingPreferences load() =>
      ClothingPreferences.decode(_preferences.getString(_preferencesKey));

  Future<void> save(ClothingPreferences preferences) async {
    if (preferences.isEmpty) {
      await _preferences.remove(_preferencesKey);
      return;
    }
    await _preferences.setString(_preferencesKey, preferences.encode());
  }
}

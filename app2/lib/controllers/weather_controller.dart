import 'package:flutter/foundation.dart';

import '../models/weather_model.dart';
import '../services/weather_data_source.dart';

enum WeatherStatus { idle, loading, loaded, error }

class WeatherController extends ChangeNotifier {
  WeatherController(this._weatherService);

  final WeatherDataSource _weatherService;
  WeatherStatus status = WeatherStatus.idle;
  Weather? weather;
  String? errorMessage;

  bool get isLoading => status == WeatherStatus.loading;

  Future<void> loadWeather({
    required double latitude,
    required double longitude,
  }) async {
    status = WeatherStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      weather = await _weatherService.fetchWeather(
        latitude: latitude,
        longitude: longitude,
      );
      status = WeatherStatus.loaded;
    } on Object catch (error) {
      status = WeatherStatus.error;
      errorMessage = error.toString();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _weatherService.dispose();
    super.dispose();
  }
}
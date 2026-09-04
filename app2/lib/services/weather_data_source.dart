import '../models/weather_model.dart';

/// A source of weather readings.
///
/// WeatherService talks to Apple WeatherKit, which needs a signed JWT.
/// OpenMeteoWeatherService talks to Open-Meteo, which needs no credentials
/// and is what the app uses for local development.
abstract class WeatherDataSource {
  Future<Weather> fetchWeather({
    required double latitude,
    required double longitude,
  });

  void dispose();
}

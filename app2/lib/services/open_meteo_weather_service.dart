import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';
import 'weather_data_source.dart';
import 'weather_service.dart' show WeatherServiceException;

/// Reads current conditions and a daily forecast from Open-Meteo.
///
/// Open-Meteo is free and needs no API key, which makes it the practical
/// source for running the app locally. Apple WeatherKit (see WeatherService)
/// needs a signed JWT from a paid developer account.
class OpenMeteoWeatherService implements WeatherDataSource {
  OpenMeteoWeatherService({http.Client? client})
      : _client = client ?? http.Client();

  static const baseUrl = 'https://api.open-meteo.com/v1/forecast';

  static const _currentFields = <String>[
    'temperature_2m',
    'apparent_temperature',
    'relative_humidity_2m',
    'precipitation',
    'weather_code',
    'surface_pressure',
    'wind_speed_10m',
    'wind_direction_10m',
  ];

  static const _dailyFields = <String>[
    'weather_code',
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_probability_max',
    'uv_index_max',
    'sunrise',
    'sunset',
  ];

  final http.Client _client;

  @override
  Future<Weather> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(baseUrl).replace(queryParameters: {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': _currentFields.join(','),
      'daily': _dailyFields.join(','),
      'timezone': 'auto',
    });

    final http.Response response;
    try {
      response = await _client.get(uri);
    } on Object catch (error) {
      throw WeatherServiceException('Could not reach Open-Meteo: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WeatherServiceException(
        'Open-Meteo request failed (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      return parseResponse(decoded);
    } on FormatException catch (error) {
      throw WeatherServiceException('Invalid Open-Meteo JSON: $error');
    }
  }

  /// Maps an Open-Meteo payload onto the app's [Weather] model.
  static Weather parseResponse(Map<String, dynamic> json) {
    final current = _map(json['current']);
    final daily = _map(json['daily']);

    final forecast = _buildForecast(daily);
    final todaysPrecipitationChance =
        forecast.isEmpty ? 0.0 : forecast.first.precipitationChance;
    final todaysUvIndex =
        _doubleAt(daily['uv_index_max'], 0)?.round() ?? 0;

    return Weather(
      temperatureCelsius: _double(current['temperature_2m']),
      apparentTemperatureCelsius: _double(current['apparent_temperature']),
      conditionCode: current['weather_code'] == null
          ? 'Unknown'
          : describeWeatherCode(_int(current['weather_code'])),
      humidity: _double(current['relative_humidity_2m']) / 100,
      precipitationChance: todaysPrecipitationChance,
      precipitationIntensity: _double(current['precipitation']),
      pressure: _double(current['surface_pressure']),
      // Open-Meteo reports visibility hourly rather than for the current
      // reading, so it is left unset.
      visibility: 0,
      uvIndex: todaysUvIndex,
      windSpeed: _double(current['wind_speed_10m']),
      windDirection: _double(current['wind_direction_10m']),
      forecast: forecast,
      alerts: const [],
      updatedAt: DateTime.tryParse(current['time'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static List<DailyForecast> _buildForecast(Map<String, dynamic> daily) {
    final times = daily['time'];
    if (times is! List) return const [];

    final days = <DailyForecast>[];
    for (var index = 0; index < times.length; index++) {
      final code = _intAt(daily['weather_code'], index) ?? 0;
      final start = DateTime.tryParse('${times[index]}');
      if (start == null) continue;

      days.add(DailyForecast(
        forecastStart: start,
        conditionCode: describeWeatherCode(code),
        temperatureMinCelsius:
            _doubleAt(daily['temperature_2m_min'], index) ?? 0,
        temperatureMaxCelsius:
            _doubleAt(daily['temperature_2m_max'], index) ?? 0,
        precipitationChance:
            (_doubleAt(daily['precipitation_probability_max'], index) ?? 0) /
                100,
        precipitationType: precipitationTypeFor(code),
        sunrise: DateTime.tryParse('${_at(daily['sunrise'], index)}'),
        sunset: DateTime.tryParse('${_at(daily['sunset'], index)}'),
      ));
    }
    return days;
  }

  /// Turns a WMO weather code into a label.
  ///
  /// The words matter: RecommendationController looks for "rain", "drizzle",
  /// "snow", and "sleet" in this string to decide on wet-weather gear.
  static String describeWeatherCode(int code) {
    switch (code) {
      case 0:
        return 'Clear';
      case 1:
        return 'Mostly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Cloudy';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 77:
        return 'Snow grains';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Unknown';
    }
  }

  static String precipitationTypeFor(int code) {
    final description = describeWeatherCode(code).toLowerCase();
    if (description.contains('snow')) return 'snow';
    if (description.contains('drizzle')) return 'drizzle';
    if (description.contains('rain') || description.contains('thunderstorm')) {
      return 'rain';
    }
    return 'none';
  }

  @override
  void dispose() => _client.close();

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static double _double(Object? value) => (value as num?)?.toDouble() ?? 0;

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;

  static Object? _at(Object? list, int index) =>
      list is List && index < list.length ? list[index] : null;

  static double? _doubleAt(Object? list, int index) =>
      (_at(list, index) as num?)?.toDouble();

  static int? _intAt(Object? list, int index) =>
      (_at(list, index) as num?)?.toInt();
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app2/services/open_meteo_weather_service.dart';
import 'package:app2/services/weather_service.dart' show WeatherServiceException;

const _payload = {
  'current': {
    'time': '2026-09-04T11:45',
    'temperature_2m': 31.3,
    'apparent_temperature': 36.1,
    'relative_humidity_2m': 57,
    'precipitation': 0.0,
    'weather_code': 61,
    'surface_pressure': 975.2,
    'wind_speed_10m': 8.3,
    'wind_direction_10m': 176,
  },
  'daily': {
    'time': ['2026-09-04', '2026-09-05'],
    'weather_code': [3, 71],
    'temperature_2m_max': [36.0, 2.0],
    'temperature_2m_min': [23.9, -4.0],
    'precipitation_probability_max': [10, 90],
    'uv_index_max': [8.15, 3.0],
    'sunrise': ['2026-09-04T07:13', '2026-09-05T07:14'],
    'sunset': ['2026-09-04T20:03', '2026-09-05T20:01'],
  },
};

void main() {
  group('parseResponse', () {
    final weather = OpenMeteoWeatherService.parseResponse(
      Map<String, dynamic>.from(_payload),
    );

    test('reads the current conditions', () {
      expect(weather.temperatureCelsius, 31.3);
      expect(weather.apparentTemperatureCelsius, 36.1);
      expect(weather.pressure, 975.2);
      expect(weather.windSpeed, 8.3);
      expect(weather.windDirection, 176);
      expect(weather.updatedAt, DateTime(2026, 9, 4, 11, 45));
    });

    test('converts humidity from a percentage to a fraction', () {
      expect(weather.humidity, closeTo(0.57, 0.0001));
    });

    test("takes today's precipitation chance from the daily forecast", () {
      expect(weather.precipitationChance, closeTo(0.1, 0.0001));
    });

    test("takes today's uv index and rounds it", () {
      expect(weather.uvIndex, 8);
    });

    test('maps the weather code to a condition the app understands', () {
      expect(weather.conditionCode, 'Rain');
    });

    test('builds one forecast entry per day', () {
      expect(weather.forecast, hasLength(2));

      final today = weather.forecast.first;
      expect(today.conditionCode, 'Cloudy');
      expect(today.temperatureMaxCelsius, 36.0);
      expect(today.temperatureMinCelsius, 23.9);
      expect(today.precipitationType, 'none');
      expect(today.sunrise, DateTime(2026, 9, 4, 7, 13));
      expect(today.sunset, DateTime(2026, 9, 4, 20, 3));

      final tomorrow = weather.forecast.last;
      expect(tomorrow.conditionCode, 'Snow');
      expect(tomorrow.precipitationType, 'snow');
      expect(tomorrow.precipitationChance, closeTo(0.9, 0.0001));
    });

    test('reports no alerts, since Open-Meteo does not provide them', () {
      expect(weather.alerts, isEmpty);
    });

    test('survives an empty payload', () {
      final empty = OpenMeteoWeatherService.parseResponse(const {});

      expect(empty.temperatureCelsius, 0);
      expect(empty.conditionCode, 'Unknown');
      expect(empty.forecast, isEmpty);
      expect(empty.uvIndex, 0);
    });

    test('skips forecast days with an unparseable date', () {
      final parsed = OpenMeteoWeatherService.parseResponse({
        'daily': {
          'time': ['not a date', '2026-09-05'],
          'weather_code': [0, 0],
        },
      });

      expect(parsed.forecast, hasLength(1));
    });
  });

  group('describeWeatherCode', () {
    test('uses words the recommendation logic looks for', () {
      expect(OpenMeteoWeatherService.describeWeatherCode(0), 'Clear');
      expect(OpenMeteoWeatherService.describeWeatherCode(3), 'Cloudy');
      expect(
        OpenMeteoWeatherService.describeWeatherCode(65).toLowerCase(),
        contains('rain'),
      );
      expect(
        OpenMeteoWeatherService.describeWeatherCode(75).toLowerCase(),
        contains('snow'),
      );
      expect(
        OpenMeteoWeatherService.describeWeatherCode(53).toLowerCase(),
        contains('drizzle'),
      );
      expect(
        OpenMeteoWeatherService.describeWeatherCode(85).toLowerCase(),
        contains('snow'),
      );
    });

    test('falls back to Unknown for an unrecognised code', () {
      expect(OpenMeteoWeatherService.describeWeatherCode(1234), 'Unknown');
    });
  });

  group('precipitationTypeFor', () {
    test('classifies the common codes', () {
      expect(OpenMeteoWeatherService.precipitationTypeFor(0), 'none');
      expect(OpenMeteoWeatherService.precipitationTypeFor(65), 'rain');
      expect(OpenMeteoWeatherService.precipitationTypeFor(75), 'snow');
      expect(OpenMeteoWeatherService.precipitationTypeFor(53), 'drizzle');
      expect(OpenMeteoWeatherService.precipitationTypeFor(95), 'rain');
    });
  });

  group('fetchWeather', () {
    test('requests the fields the app needs', () async {
      late Uri requested;
      final service = OpenMeteoWeatherService(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(jsonEncode(_payload), 200);
        }),
      );

      await service.fetchWeather(latitude: 33.749, longitude: -84.388);

      expect(requested.queryParameters['latitude'], '33.749');
      expect(requested.queryParameters['longitude'], '-84.388');
      expect(requested.queryParameters['current'], contains('temperature_2m'));
      expect(requested.queryParameters['daily'], contains('sunrise'));
      expect(requested.queryParameters['timezone'], 'auto');
    });

    test('returns a parsed reading on success', () async {
      final service = OpenMeteoWeatherService(
        client: MockClient(
          (_) async => http.Response(jsonEncode(_payload), 200),
        ),
      );

      final weather =
          await service.fetchWeather(latitude: 33.749, longitude: -84.388);

      expect(weather.temperatureCelsius, 31.3);
    });

    test('throws with the status code on an error response', () async {
      final service = OpenMeteoWeatherService(
        client: MockClient((_) async => http.Response('nope', 503)),
      );

      expect(
        () => service.fetchWeather(latitude: 0, longitude: 0),
        throwsA(isA<WeatherServiceException>()
            .having((e) => e.statusCode, 'statusCode', 503)),
      );
    });

    test('throws a readable error on malformed json', () async {
      final service = OpenMeteoWeatherService(
        client: MockClient((_) async => http.Response('not json', 200)),
      );

      expect(
        () => service.fetchWeather(latitude: 0, longitude: 0),
        throwsA(isA<WeatherServiceException>()),
      );
    });

    test('throws a readable error when the network fails', () async {
      final service = OpenMeteoWeatherService(
        client: MockClient((_) async => throw const SocketExceptionStub()),
      );

      expect(
        () => service.fetchWeather(latitude: 0, longitude: 0),
        throwsA(isA<WeatherServiceException>().having(
          (e) => e.message,
          'message',
          contains('Could not reach Open-Meteo'),
        )),
      );
    });
  });
}

class SocketExceptionStub implements Exception {
  const SocketExceptionStub();

  @override
  String toString() => 'connection refused';
}

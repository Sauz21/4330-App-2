import 'package:flutter_test/flutter_test.dart';

import 'package:app2/models/weather_model.dart';

void main() {
  group('Weather.fromJson', () {
    test('reads the current conditions', () {
      final weather = Weather.fromJson({
        'currentWeather': {
          'temperature': 12.5,
          'temperatureApparent': 10.0,
          'conditionCode': 'Rain',
          'humidity': 0.82,
          'precipitationChance': 0.7,
          'uvIndex': 3,
          'windSpeed': 14.2,
          'asOf': '2026-01-15T12:00:00Z',
        },
      });

      expect(weather.temperatureCelsius, 12.5);
      expect(weather.apparentTemperatureCelsius, 10.0);
      expect(weather.conditionCode, 'Rain');
      expect(weather.humidity, 0.82);
      expect(weather.precipitationChance, 0.7);
      expect(weather.uvIndex, 3);
      expect(weather.windSpeed, 14.2);
      expect(weather.updatedAt, DateTime.utc(2026, 1, 15, 12));
    });

    test('falls back to safe defaults when fields are missing', () {
      final weather = Weather.fromJson(const {});

      expect(weather.temperatureCelsius, 0);
      expect(weather.conditionCode, 'Unknown');
      expect(weather.precipitationChance, 0);
      expect(weather.uvIndex, 0);
      expect(weather.forecast, isEmpty);
      expect(weather.alerts, isEmpty);
    });

    test('accepts integer values where doubles are expected', () {
      final weather = Weather.fromJson({
        'currentWeather': {'temperature': 20, 'humidity': 1},
      });

      expect(weather.temperatureCelsius, 20.0);
      expect(weather.humidity, 1.0);
    });

    test('parses the daily forecast', () {
      final weather = Weather.fromJson({
        'currentWeather': const {'temperature': 5},
        'forecastDaily': {
          'days': [
            {
              'forecastStart': '2026-01-15T00:00:00Z',
              'conditionCode': 'Snow',
              'temperatureMin': -3.0,
              'temperatureMax': 2.0,
              'precipitationChance': 0.9,
              'precipitationType': 'snow',
              'sunrise': '2026-01-15T07:30:00Z',
            },
          ],
        },
      });

      expect(weather.forecast, hasLength(1));
      final day = weather.forecast.single;
      expect(day.conditionCode, 'Snow');
      expect(day.temperatureMinCelsius, -3.0);
      expect(day.temperatureMaxCelsius, 2.0);
      expect(day.precipitationType, 'snow');
      expect(day.sunrise, DateTime.utc(2026, 1, 15, 7, 30));
      expect(day.sunset, isNull);
    });

    test('parses weather alerts', () {
      final weather = Weather.fromJson({
        'currentWeather': const {'temperature': 5},
        'weatherAlerts': {
          'alerts': [
            {
              'summary': 'Winter storm warning',
              'severity': 'severe',
              'expireTime': '2026-01-16T00:00:00Z',
            },
          ],
        },
      });

      expect(weather.alerts, hasLength(1));
      expect(weather.alerts.single.summary, 'Winter storm warning');
      expect(weather.alerts.single.severity, 'severe');
      expect(weather.alerts.single.details, isEmpty);
      expect(weather.alerts.single.expires, DateTime.utc(2026, 1, 16));
    });

    test('ignores malformed entries instead of throwing', () {
      final weather = Weather.fromJson({
        'currentWeather': const {'temperature': 5},
        'forecastDaily': const {'days': ['not a day', 42]},
      });

      expect(weather.forecast, isEmpty);
    });
  });
}

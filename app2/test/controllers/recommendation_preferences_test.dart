import 'package:flutter_test/flutter_test.dart';

import 'package:app2/controllers/recommendation_controller.dart';
import 'package:app2/models/clothing_preferences.dart';
import 'package:app2/models/weather_model.dart';

Weather weatherAt(double temperatureCelsius) => Weather(
      temperatureCelsius: temperatureCelsius,
      apparentTemperatureCelsius: temperatureCelsius,
      conditionCode: 'Clear',
      humidity: 0.5,
      precipitationChance: 0,
      precipitationIntensity: 0,
      pressure: 1013,
      visibility: 10000,
      uvIndex: 0,
      windSpeed: 5,
      windDirection: 180,
      forecast: const [],
      alerts: const [],
      updatedAt: DateTime.utc(2026, 1, 15),
    );

void main() {
  late RecommendationController controller;

  setUp(() => controller = RecommendationController());
  tearDown(() => controller.dispose());

  List<String> names() =>
      controller.recommendations.map((item) => item.name).toList();

  // The catalog suggests shorts from 20 C up. A user who runs warm can lower
  // that threshold so shorts show up sooner.
  const shortsFrom15 = TemperatureRange(minCelsius: 15, maxCelsius: 40);

  test('defaults to the catalog threshold for shorts', () {
    controller.updateWeather(weatherAt(17));

    expect(names(), contains('Pants'));
    expect(names(), isNot(contains('Shorts')));
  });

  test('a lowered shorts threshold changes the recommendation', () {
    controller.updateWeather(weatherAt(17));
    controller.updatePreferences(
      const ClothingPreferences().withRange('Shorts', shortsFrom15),
    );

    expect(names(), contains('Shorts'));
  });

  test('preferences set before weather arrives still apply', () {
    controller.updatePreferences(
      const ClothingPreferences().withRange('Shorts', shortsFrom15),
    );
    controller.updateWeather(weatherAt(17));

    expect(names(), contains('Shorts'));
  });

  test('updatePreferences notifies listeners', () {
    controller.updateWeather(weatherAt(17));
    var notifications = 0;
    controller.addListener(() => notifications++);

    controller.updatePreferences(
      const ClothingPreferences().withRange('Shorts', shortsFrom15),
    );

    expect(notifications, 1);
  });

  test('clearing preferences restores the catalog behaviour', () {
    controller.updateWeather(weatherAt(17));
    controller.updatePreferences(
      const ClothingPreferences().withRange('Shorts', shortsFrom15),
    );
    expect(names(), contains('Shorts'));

    controller.updatePreferences(const ClothingPreferences());

    expect(names(), isNot(contains('Shorts')));
  });

  test('preferences do not override the precipitation rules', () {
    // Sandals stay out of a rainy forecast even if the user widens their range.
    final rainy = Weather(
      temperatureCelsius: 25,
      apparentTemperatureCelsius: 25,
      conditionCode: 'Rain',
      humidity: 0.9,
      precipitationChance: 0.8,
      precipitationIntensity: 2,
      pressure: 1005,
      visibility: 5000,
      uvIndex: 1,
      windSpeed: 10,
      windDirection: 200,
      forecast: const [],
      alerts: const [],
      updatedAt: DateTime.utc(2026, 1, 15),
    );

    controller.updatePreferences(
      const ClothingPreferences().withRange(
        'Sandals',
        const TemperatureRange(minCelsius: 5, maxCelsius: 45),
      ),
    );
    controller.updateWeather(rainy);

    expect(names(), isNot(contains('Sandals')));
    expect(names(), contains('Rain boots'));
  });

  test('updatePreferences with no weather loaded does not crash', () {
    controller.updatePreferences(
      const ClothingPreferences().withRange('Shorts', shortsFrom15),
    );

    expect(controller.recommendations, isEmpty);
    expect(controller.weather, isNull);
  });
}

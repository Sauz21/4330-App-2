import 'package:flutter_test/flutter_test.dart';

import 'package:app2/controllers/recommendation_controller.dart';
import 'package:app2/models/clothing_model.dart';
import 'package:app2/models/weather_model.dart';

Weather weatherAt({
  required double temperatureCelsius,
  String conditionCode = 'Clear',
  double precipitationChance = 0,
}) {
  return Weather(
    temperatureCelsius: temperatureCelsius,
    apparentTemperatureCelsius: temperatureCelsius,
    conditionCode: conditionCode,
    humidity: 0.5,
    precipitationChance: precipitationChance,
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
}

void main() {
  late RecommendationController controller;

  setUp(() => controller = RecommendationController());
  tearDown(() => controller.dispose());

  test('starts with no weather and no recommendations', () {
    expect(controller.weather, isNull);
    expect(controller.recommendations, isEmpty);
  });

  test('updateWeather stores the weather and fills recommendations', () {
    controller.updateWeather(weatherAt(temperatureCelsius: 20));

    expect(controller.weather, isNotNull);
    expect(controller.weather!.temperatureCelsius, 20);
    expect(controller.recommendations, isNotEmpty);
  });

  test('updateWeather notifies listeners', () {
    var notifications = 0;
    controller.addListener(() => notifications++);

    controller.updateWeather(weatherAt(temperatureCelsius: 20));

    expect(notifications, 1);
  });

  test('warm and cold weather give different recommendations', () {
    controller.updateWeather(weatherAt(temperatureCelsius: 30));
    final warm = controller.recommendations.map((i) => i.name).toSet();

    controller.updateWeather(weatherAt(temperatureCelsius: -5));
    final cold = controller.recommendations.map((i) => i.name).toSet();

    expect(warm, contains('Shorts'));
    expect(warm, isNot(contains('Gloves')));
    expect(cold, contains('Gloves'));
    expect(cold, isNot(contains('Shorts')));
  });

  test('clear resets the controller and notifies', () {
    controller.updateWeather(weatherAt(temperatureCelsius: 20));

    var notifications = 0;
    controller.addListener(() => notifications++);
    controller.clear();

    expect(controller.weather, isNull);
    expect(controller.recommendations, isEmpty);
    expect(notifications, 1);
  });

  group('recommendationsByCategory', () {
    test('groups every recommendation under its own category', () {
      controller.updateWeather(weatherAt(temperatureCelsius: 20));
      final grouped = controller.recommendationsByCategory;

      final groupedCount =
          grouped.values.fold<int>(0, (sum, items) => sum + items.length);
      expect(groupedCount, controller.recommendations.length);

      grouped.forEach((category, items) {
        for (final item in items) {
          expect(item.category, category);
        }
      });
    });

    test('omits categories with nothing to suggest', () {
      controller.updateWeather(weatherAt(temperatureCelsius: 30));

      expect(
        controller.recommendationsByCategory.containsKey(
          ClothingCategory.outerwear,
        ),
        isFalse,
      );
    });

    test('is empty before any weather arrives', () {
      expect(controller.recommendationsByCategory, isEmpty);
    });
  });
}

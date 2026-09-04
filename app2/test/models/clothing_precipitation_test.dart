import 'package:flutter_test/flutter_test.dart';

import 'package:app2/models/clothing_model.dart';

void main() {
  List<String> suggestionsFor({
    required double temperatureCelsius,
    double precipitationChance = 0,
    bool snowing = false,
  }) {
    return ClothingCatalog.items
        .where((item) => item.isSuitableFor(
              temperatureCelsius: temperatureCelsius,
              precipitationChance: precipitationChance,
              snowing: snowing,
            ))
        .map((item) => item.name)
        .toList();
  }

  bool hasCategory(List<String> names, ClothingCategory category) {
    return ClothingCatalog.items
        .where((item) => names.contains(item.name))
        .any((item) => item.category == category);
  }

  group('rain', () {
    test('still suggests a top and a bottom', () {
      final wet = suggestionsFor(
        temperatureCelsius: 15,
        precipitationChance: 0.8,
      );

      expect(hasCategory(wet, ClothingCategory.top), isTrue);
      expect(hasCategory(wet, ClothingCategory.bottom), isTrue);
    });

    test('suggests waterproof outerwear and footwear only', () {
      final wet = suggestionsFor(
        temperatureCelsius: 15,
        precipitationChance: 0.8,
      );

      expect(wet, contains('Rain jacket'));
      expect(wet, contains('Rain boots'));
      expect(wet, isNot(contains('Tennis shoes')));
    });

    test('a dry forecast still allows non-waterproof footwear', () {
      final dry = suggestionsFor(temperatureCelsius: 15);

      expect(dry, contains('Tennis shoes'));
    });
  });

  group('snow', () {
    test('suggests something to wear rather than nothing', () {
      final snowy = suggestionsFor(
        temperatureCelsius: 2,
        precipitationChance: 0.6,
        snowing: true,
      );

      expect(snowy, isNotEmpty);
      expect(hasCategory(snowy, ClothingCategory.bottom), isTrue);
      expect(hasCategory(snowy, ClothingCategory.outerwear), isTrue);
      expect(hasCategory(snowy, ClothingCategory.footwear), isTrue);
    });

    test('keeps snow gear that is not flagged for rain', () {
      final snowy = suggestionsFor(
        temperatureCelsius: 2,
        precipitationChance: 0.6,
        snowing: true,
      );

      expect(snowy, contains('Big jacket'));
      expect(snowy, contains('Gloves'));
    });

    test('drops footwear that is not snow rated', () {
      final snowy = suggestionsFor(
        temperatureCelsius: 2,
        precipitationChance: 0.6,
        snowing: true,
      );

      expect(snowy, isNot(contains('Tennis shoes')));
    });

    test('snow is treated as wet even when no chance is reported', () {
      final snowy = suggestionsFor(temperatureCelsius: 2, snowing: true);

      expect(snowy, isNot(contains('Tennis shoes')));
    });
  });

  test('temperature still rules out items regardless of precipitation', () {
    final wet = suggestionsFor(
      temperatureCelsius: 30,
      precipitationChance: 0.9,
    );

    expect(wet, isNot(contains('Gloves')));
    expect(wet, isNot(contains('Big jacket')));
  });
}

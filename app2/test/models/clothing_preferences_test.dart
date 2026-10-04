import 'package:flutter_test/flutter_test.dart';

import 'package:app2/models/clothing_model.dart';
import 'package:app2/models/clothing_preferences.dart';

void main() {
  ClothingItem itemNamed(String name) =>
      ClothingCatalog.items.firstWhere((item) => item.name == name);

  group('rangeFor', () {
    test('falls back to the catalog range when there is no override', () {
      const preferences = ClothingPreferences();
      final shorts = itemNamed('Shorts');

      final range = preferences.rangeFor(shorts);

      expect(range.minCelsius, shorts.minTemperatureCelsius);
      expect(range.maxCelsius, shorts.maxTemperatureCelsius);
    });

    test('uses the override when one is set', () {
      final preferences = const ClothingPreferences().withRange(
        'Shorts',
        const TemperatureRange(minCelsius: 15, maxCelsius: 40),
      );

      expect(preferences.rangeFor(itemNamed('Shorts')).minCelsius, 15);
      expect(preferences.hasOverrideFor('Shorts'), isTrue);
      expect(preferences.hasOverrideFor('Pants'), isFalse);
    });
  });

  group('applyTo', () {
    test('changes when an item is suggested', () {
      final shorts = itemNamed('Shorts');
      expect(shorts.isSuitableFor(temperatureCelsius: 17), isFalse);

      final preferences = const ClothingPreferences().withRange(
        'Shorts',
        const TemperatureRange(minCelsius: 15, maxCelsius: 40),
      );
      final adjusted = preferences
          .applyTo(ClothingCatalog.items)
          .firstWhere((item) => item.name == 'Shorts');

      expect(adjusted.isSuitableFor(temperatureCelsius: 17), isTrue);
    });

    test('leaves items without an override untouched', () {
      final preferences = const ClothingPreferences().withRange(
        'Shorts',
        const TemperatureRange(minCelsius: 15, maxCelsius: 40),
      );
      final adjusted = preferences
          .applyTo(ClothingCatalog.items)
          .firstWhere((item) => item.name == 'Pants');

      expect(adjusted.minTemperatureCelsius, itemNamed('Pants').minTemperatureCelsius);
    });

    test('preserves the rain and snow flags', () {
      final preferences = const ClothingPreferences().withRange(
        'Rain boots',
        const TemperatureRange(minCelsius: -5, maxCelsius: 30),
      );
      final adjusted = preferences
          .applyTo(ClothingCatalog.items)
          .firstWhere((item) => item.name == 'Rain boots');

      expect(adjusted.rainSuitable, isTrue);
      expect(adjusted.snowSuitable, isTrue);
      expect(adjusted.category, ClothingCategory.footwear);
      expect(adjusted.assetPath, itemNamed('Rain boots').assetPath);
    });

    test('returns the original list when there are no overrides', () {
      const preferences = ClothingPreferences();
      expect(preferences.applyTo(ClothingCatalog.items), ClothingCatalog.items);
    });
  });

  group('withoutRange', () {
    test('removes a single override and leaves the rest', () {
      final preferences = const ClothingPreferences()
          .withRange('Shorts', const TemperatureRange(minCelsius: 15, maxCelsius: 40))
          .withRange('Pants', const TemperatureRange(minCelsius: -5, maxCelsius: 20))
          .withoutRange('Shorts');

      expect(preferences.hasOverrideFor('Shorts'), isFalse);
      expect(preferences.hasOverrideFor('Pants'), isTrue);
    });
  });

  group('encode and decode', () {
    test('round trips overrides', () {
      final preferences = const ClothingPreferences()
          .withRange('Shorts', const TemperatureRange(minCelsius: 15, maxCelsius: 40))
          .withRange('Hoodie', const TemperatureRange(minCelsius: -2, maxCelsius: 16));

      final restored = ClothingPreferences.decode(preferences.encode());

      expect(restored.overrides.length, 2);
      expect(
        restored.rangeFor(itemNamed('Shorts')),
        const TemperatureRange(minCelsius: 15, maxCelsius: 40),
      );
      expect(
        restored.rangeFor(itemNamed('Hoodie')),
        const TemperatureRange(minCelsius: -2, maxCelsius: 16),
      );
    });

    test('decodes missing or empty storage as no overrides', () {
      expect(ClothingPreferences.decode(null).isEmpty, isTrue);
      expect(ClothingPreferences.decode('').isEmpty, isTrue);
    });

    test('ignores malformed json instead of throwing', () {
      expect(ClothingPreferences.decode('not json').isEmpty, isTrue);
      expect(ClothingPreferences.decode('[1,2,3]').isEmpty, isTrue);
    });

    test('drops entries for items that are no longer in the catalog', () {
      const raw = '{"Jetpack":{"min":0.0,"max":10.0}}';
      expect(ClothingPreferences.decode(raw).isEmpty, isTrue);
    });

    test('drops ranges that are inverted or incomplete', () {
      expect(
        ClothingPreferences.decode('{"Shorts":{"min":30.0,"max":10.0}}').isEmpty,
        isTrue,
      );
      expect(
        ClothingPreferences.decode('{"Shorts":{"min":10.0}}').isEmpty,
        isTrue,
      );
    });
  });
}

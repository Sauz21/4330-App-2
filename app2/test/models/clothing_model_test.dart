import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:app2/models/clothing_model.dart';

void main() {
  ClothingItem itemNamed(String name) =>
      ClothingCatalog.items.firstWhere((item) => item.name == name);

  group('temperature ranges', () {
    test('an item is suitable inside its range', () {
      final hoodie = itemNamed('Hoodie');
      expect(hoodie.isSuitableFor(temperatureCelsius: 10), isTrue);
    });

    test('an item is not suitable above or below its range', () {
      final hoodie = itemNamed('Hoodie');
      expect(hoodie.isSuitableFor(temperatureCelsius: 25), isFalse);
      expect(hoodie.isSuitableFor(temperatureCelsius: -5), isFalse);
    });

    test('range boundaries are inclusive', () {
      final hoodie = itemNamed('Hoodie');
      expect(hoodie.isSuitableFor(temperatureCelsius: 4), isTrue);
      expect(hoodie.isSuitableFor(temperatureCelsius: 18), isTrue);
    });

    test('shorts show up in the heat but not the cold', () {
      final shorts = itemNamed('Shorts');
      expect(shorts.isSuitableFor(temperatureCelsius: 30), isTrue);
      expect(shorts.isSuitableFor(temperatureCelsius: 5), isFalse);
    });

    test('gloves show up in the cold but not the heat', () {
      final gloves = itemNamed('Gloves');
      expect(gloves.isSuitableFor(temperatureCelsius: -5), isTrue);
      expect(gloves.isSuitableFor(temperatureCelsius: 20), isFalse);
    });
  });

  group('catalog integrity', () {
    test('every item has a usable temperature range', () {
      for (final item in ClothingCatalog.items) {
        expect(
          item.minTemperatureCelsius < item.maxTemperatureCelsius,
          isTrue,
          reason: '${item.name} has an inverted temperature range',
        );
      }
    });

    test('item names are unique', () {
      final names = ClothingCatalog.items.map((item) => item.name).toList();
      expect(names.toSet().length, names.length);
    });

    test('every declared asset file actually exists', () {
      for (final item in ClothingCatalog.items) {
        expect(
          File(item.assetPath).existsSync(),
          isTrue,
          reason: 'missing asset ${item.assetPath} for ${item.name}',
        );
      }
    });

    test('every category has at least one item', () {
      for (final category in ClothingCategory.values) {
        expect(
          ClothingCatalog.items.any((item) => item.category == category),
          isTrue,
          reason: 'no items in $category',
        );
      }
    });

    // The catalog has no top below 4 C, so this only covers mild and up.
    // Sub-zero top coverage is a known gap in the catalog.
    test('common temperatures always suggest a top and a bottom', () {
      for (final temperature in [10.0, 20.0, 30.0]) {
        final suitable = ClothingCatalog.items
            .where((item) => item.isSuitableFor(temperatureCelsius: temperature))
            .toList();
        expect(
          suitable.any((item) => item.category == ClothingCategory.top),
          isTrue,
          reason: 'no top suggested at $temperature C',
        );
        expect(
          suitable.any((item) => item.category == ClothingCategory.bottom),
          isTrue,
          reason: 'no bottom suggested at $temperature C',
        );
      }
    });
  });
}

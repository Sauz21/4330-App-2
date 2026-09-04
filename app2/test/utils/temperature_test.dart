import 'package:flutter_test/flutter_test.dart';

import 'package:app2/utils/temperature.dart';

void main() {
  group('celsiusToFahrenheit', () {
    test('converts the freezing point', () {
      expect(celsiusToFahrenheit(0), 32);
    });

    test('converts the boiling point', () {
      expect(celsiusToFahrenheit(100), 212);
    });

    test('converts negative temperatures', () {
      expect(celsiusToFahrenheit(-40), -40);
    });

    test('converts room temperature', () {
      expect(celsiusToFahrenheit(20), 68);
    });

    test('keeps fractional precision', () {
      expect(celsiusToFahrenheit(12.5), closeTo(54.5, 0.001));
    });
  });

  group('formatFahrenheit', () {
    test('renders one decimal place with a unit', () {
      expect(formatFahrenheit(0), '32.0 F');
      expect(formatFahrenheit(12.5), '54.5 F');
    });

    test('renders negative temperatures', () {
      expect(formatFahrenheit(-20), '-4.0 F');
    });
  });
}

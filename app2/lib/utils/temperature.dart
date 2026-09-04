// Temperature helpers.
//
// The weather API reports Celsius, and the clothing catalog matches on
// Celsius, so readings are stored that way throughout the app. These helpers
// convert to Fahrenheit at the point of display.

/// Converts a Celsius reading to Fahrenheit.
double celsiusToFahrenheit(double celsius) => celsius * 9 / 5 + 32;

/// Formats a Celsius reading for display in Fahrenheit, e.g. `59.0 F`.
String formatFahrenheit(double celsius) =>
    '${celsiusToFahrenheit(celsius).toStringAsFixed(1)} F';

/// Converts a Fahrenheit reading to Celsius.
double fahrenheitToCelsius(double fahrenheit) => (fahrenheit - 32) * 5 / 9;

/// Formats a Celsius reading in Fahrenheit with no decimals, e.g. `59 F`.
String formatFahrenheitWhole(double celsius) =>
    '${celsiusToFahrenheit(celsius).round()} F';

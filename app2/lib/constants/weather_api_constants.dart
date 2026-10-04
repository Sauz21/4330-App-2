class WeatherApiConstants {
  const WeatherApiConstants._();

  static const baseUrl = 'https://weatherkit.apple.com/api/v1/weather';
  static const defaultLanguage = 'en';
  static const defaultDataSets = <String>[
    'currentWeather',
    'forecastDaily',
    'weatherAlerts',
  ];

  /// Where the app looks up weather until it asks the device for a location.
  /// Change these two values to your own coordinates.
  static const defaultLatitude = 33.749;
  static const defaultLongitude = -84.388;
}
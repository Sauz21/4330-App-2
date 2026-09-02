class WeatherApiConstants {
  const WeatherApiConstants._();

  static const baseUrl = 'https://weatherkit.apple.com/api/v1/weather';
  static const defaultLanguage = 'en';
  static const defaultDataSets = <String>[
    'currentWeather',
    'forecastDaily',
    'weatherAlerts',
  ];
}
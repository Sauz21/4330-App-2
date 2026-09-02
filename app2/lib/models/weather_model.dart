class Weather {
  const Weather({
    required this.temperatureCelsius,
    required this.apparentTemperatureCelsius,
    required this.conditionCode,
    required this.humidity,
    required this.precipitationChance,
    required this.precipitationIntensity,
    required this.pressure,
    required this.visibility,
    required this.uvIndex,
    required this.windSpeed,
    required this.windDirection,
    required this.forecast,
    required this.alerts,
    required this.updatedAt,
  });

  final double temperatureCelsius;
  final double apparentTemperatureCelsius;
  final String conditionCode;
  final double humidity;
  final double precipitationChance;
  final double precipitationIntensity;
  final double pressure;
  final double visibility;
  final int uvIndex;
  final double windSpeed;
  final double windDirection;
  final List<DailyForecast> forecast;
  final List<WeatherAlert> alerts;
  final DateTime updatedAt;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = _map(json['currentWeather']);
    final daily = _map(json['forecastDaily']);
    final days = (daily['days'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DailyForecast.fromJson)
        .toList(growable: false);
    final alertsContainer = _map(json['weatherAlerts']);
    final alertsJson = alertsContainer['alerts'] ?? json['weatherAlerts'];
    final alerts = (alertsJson as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WeatherAlert.fromJson)
        .toList(growable: false);

    return Weather(
      temperatureCelsius: _double(current['temperature']),
      apparentTemperatureCelsius: _double(current['temperatureApparent']),
      conditionCode: current['conditionCode'] as String? ?? 'Unknown',
      humidity: _double(current['humidity']),
      precipitationChance: _double(current['precipitationChance']),
      precipitationIntensity: _double(current['precipitationIntensity']),
      pressure: _double(current['pressure']),
      visibility: _double(current['visibility']),
      uvIndex: _int(current['uvIndex']),
      windSpeed: _double(current['windSpeed']),
      windDirection: _double(current['windDirection']),
      forecast: days,
      alerts: alerts,
      updatedAt: DateTime.tryParse(current['asOf'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static double _double(Object? value) => (value as num?)?.toDouble() ?? 0;

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;
}

class DailyForecast {
  const DailyForecast({
    required this.forecastStart,
    required this.conditionCode,
    required this.temperatureMinCelsius,
    required this.temperatureMaxCelsius,
    required this.precipitationChance,
    required this.precipitationType,
    required this.sunrise,
    required this.sunset,
  });

  final DateTime forecastStart;
  final String conditionCode;
  final double temperatureMinCelsius;
  final double temperatureMaxCelsius;
  final double precipitationChance;
  final String precipitationType;
  final DateTime? sunrise;
  final DateTime? sunset;

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) =>
        DateTime.tryParse(value as String? ?? '');

    return DailyForecast(
      forecastStart: parseDate(json['forecastStart']) ?? DateTime.now().toUtc(),
      conditionCode: json['conditionCode'] as String? ?? 'Unknown',
      temperatureMinCelsius: Weather._double(json['temperatureMin']),
      temperatureMaxCelsius: Weather._double(json['temperatureMax']),
      precipitationChance: Weather._double(json['precipitationChance']),
      precipitationType: json['precipitationType'] as String? ?? 'none',
      sunrise: parseDate(json['sunrise']),
      sunset: parseDate(json['sunset']),
    );
  }
}

class WeatherAlert {
  const WeatherAlert({
    required this.summary,
    required this.details,
    required this.severity,
    required this.source,
    required this.expires,
  });

  final String summary;
  final String details;
  final String severity;
  final String source;
  final DateTime? expires;

  factory WeatherAlert.fromJson(Map<String, dynamic> json) => WeatherAlert(
        summary: json['summary'] as String? ?? 'Weather alert',
        details: json['details'] as String? ?? '',
        severity: json['severity'] as String? ?? 'unknown',
        source: json['source'] as String? ?? 'Apple Weather',
        expires: DateTime.tryParse(json['expireTime'] as String? ?? ''),
      );
}
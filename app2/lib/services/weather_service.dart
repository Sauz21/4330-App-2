import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/weather_api_constants.dart';
import '../models/weather_model.dart';
import 'weather_data_source.dart';

class WeatherService implements WeatherDataSource {
  WeatherService({
    http.Client? client,
    required this.jwtToken,
    this.language = WeatherApiConstants.defaultLanguage,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String jwtToken;
  final String language;

  @override
  Future<Weather> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    if (jwtToken.trim().isEmpty) {
      throw const WeatherServiceException('WeatherKit JWT token is missing.');
    }

    final uri = Uri.parse(
      '${WeatherApiConstants.baseUrl}/$language/$latitude/$longitude',
    ).replace(
      queryParameters: {
        'dataSets': WeatherApiConstants.defaultDataSets.join(','),
      },
    );
    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $jwtToken',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WeatherServiceException(
        'WeatherKit request failed (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      return Weather.fromJson(decoded);
    } on FormatException catch (error) {
      throw WeatherServiceException('Invalid WeatherKit JSON: $error');
    }
  }

  @override
  void dispose() => _client.close();
}

class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
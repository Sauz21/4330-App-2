import 'package:flutter/material.dart';

import '../controllers/weather_controller.dart';
import '../models/weather_model.dart';
import '../utils/temperature.dart';

class WeatherWidget extends StatelessWidget {
  const WeatherWidget({
    required this.controller,
    super.key,
  });

  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.status == WeatherStatus.error) {
          return Center(child: Text(controller.errorMessage ?? 'Unable to load weather.'));
        }
        final weather = controller.weather;
        if (weather == null) {
          return const Center(child: Text('Weather data is not available.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CurrentWeatherSection(weather: weather),
              const SizedBox(height: 24),
              _ForecastSection(forecast: weather.forecast),
              if (weather.alerts.isNotEmpty) ...[
                const SizedBox(height: 24),
                _AlertsSection(alerts: weather.alerts),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CurrentWeatherSection extends StatelessWidget {
  const _CurrentWeatherSection({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Current weather', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(
          formatFahrenheit(weather.temperatureCelsius),
          style: Theme.of(context).textTheme.displaySmall,
        ),
        Text(weather.conditionCode),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Detail(label: 'Feels like', value: formatFahrenheit(weather.apparentTemperatureCelsius)),
            _Detail(label: 'Humidity', value: '${(weather.humidity * 100).toStringAsFixed(0)}%'),
            _Detail(label: 'Precipitation chance', value: '${(weather.precipitationChance * 100).toStringAsFixed(0)}%'),
            _Detail(label: 'Precipitation intensity', value: '${weather.precipitationIntensity.toStringAsFixed(2)} mm/h'),
            _Detail(label: 'Pressure', value: '${weather.pressure.toStringAsFixed(1)} hPa'),
            _Detail(label: 'Visibility', value: '${weather.visibility.toStringAsFixed(1)} km'),
            _Detail(label: 'UV index', value: '${weather.uvIndex}'),
            _Detail(label: 'Wind speed', value: '${weather.windSpeed.toStringAsFixed(1)} km/h'),
            _Detail(label: 'Wind direction', value: '${weather.windDirection.toStringAsFixed(0)} degrees'),
            _Detail(label: 'Updated', value: _formatDate(weather.updatedAt)),
          ],
        ),
      ],
    );
  }
}

class _ForecastSection extends StatelessWidget {
  const _ForecastSection({required this.forecast});

  final List<DailyForecast> forecast;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Daily forecast', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (forecast.isEmpty)
          const Text('No daily forecast available.')
        else
          ...forecast.map((day) {
            return Card(
              child: ListTile(
                title: Text(_formatDate(day.forecastStart)),
                subtitle: Text(
                  '${day.conditionCode} | ${formatFahrenheit(day.temperatureMinCelsius)}-${formatFahrenheit(day.temperatureMaxCelsius)}\n'
                  'Precipitation: ${(day.precipitationChance * 100).toStringAsFixed(0)}% ${day.precipitationType}\n'
                  'Sunrise: ${_formatDate(day.sunrise)} | Sunset: ${_formatDate(day.sunset)}',
                ),
                isThreeLine: true,
              ),
            );
          }),
      ],
    );
  }
}

class _AlertsSection extends StatelessWidget {
  const _AlertsSection({required this.alerts});

  final List<WeatherAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Weather alerts', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...alerts.map((alert) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber_outlined),
              title: Text(alert.summary),
              subtitle: Text(
                '${alert.details}\nSeverity: ${alert.severity}\nSource: ${alert.source}\nExpires: ${_formatDate(alert.expires)}',
              ),
              isThreeLine: true,
            ),
          );
        }),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return 'Not available';
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.year}-$month-$day $hour:$minute';
}

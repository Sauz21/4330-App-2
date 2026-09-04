import 'package:flutter/material.dart';

import '../controllers/preferences_controller.dart';
import '../models/clothing_model.dart';
import '../models/clothing_preferences.dart';
import '../utils/temperature.dart';

/// Lets the user set the temperature window each clothing item is suggested
/// in, e.g. how warm it has to be before shorts are suggested over pants.
///
/// Sliders work in whole Fahrenheit degrees to match the rest of the app;
/// values are converted back to Celsius for storage.
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({required this.controller, super.key});

  static const minFahrenheit = -20.0;
  static const maxFahrenheit = 115.0;

  final PreferencesController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clothing preferences'),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              return TextButton(
                onPressed: controller.preferences.isEmpty
                    ? null
                    : () => controller.resetAll(),
                child: const Text('Reset all'),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Set the temperature range each item is suggested in.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              for (final category in ClothingCategory.values) ...[
                Text(
                  _categoryLabel(category),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final item in ClothingCatalog.items
                    .where((item) => item.category == category))
                  _ItemRangeSlider(
                    item: item,
                    preferences: controller.preferences,
                    onChanged: (range) =>
                        controller.setRange(item.name, range),
                    onReset: () => controller.resetItem(item.name),
                  ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(ClothingCategory category) {
    switch (category) {
      case ClothingCategory.top:
        return 'Tops';
      case ClothingCategory.bottom:
        return 'Bottoms';
      case ClothingCategory.outerwear:
        return 'Outerwear';
      case ClothingCategory.footwear:
        return 'Footwear';
      case ClothingCategory.accessory:
        return 'Accessories';
    }
  }
}

class _ItemRangeSlider extends StatelessWidget {
  const _ItemRangeSlider({
    required this.item,
    required this.preferences,
    required this.onChanged,
    required this.onReset,
  });

  final ClothingItem item;
  final ClothingPreferences preferences;
  final ValueChanged<TemperatureRange> onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final range = preferences.rangeFor(item);
    final isCustom = preferences.hasOverrideFor(item.name);
    final values = RangeValues(
      celsiusToFahrenheit(range.minCelsius)
          .clamp(PreferencesScreen.minFahrenheit, PreferencesScreen.maxFahrenheit),
      celsiusToFahrenheit(range.maxCelsius)
          .clamp(PreferencesScreen.minFahrenheit, PreferencesScreen.maxFahrenheit),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.name)),
              Text(
                '${formatFahrenheitWhole(range.minCelsius)}'
                ' to ${formatFahrenheitWhole(range.maxCelsius)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (isCustom)
                IconButton(
                  icon: const Icon(Icons.restore),
                  tooltip: 'Reset ${item.name}',
                  onPressed: onReset,
                ),
            ],
          ),
          RangeSlider(
            values: values,
            min: PreferencesScreen.minFahrenheit,
            max: PreferencesScreen.maxFahrenheit,
            divisions:
                (PreferencesScreen.maxFahrenheit - PreferencesScreen.minFahrenheit)
                    .round(),
            labels: RangeLabels(
              '${values.start.round()} F',
              '${values.end.round()} F',
            ),
            onChanged: (next) {
              // Keep the handles at least one degree apart so the range stays
              // valid; TemperatureRange rejects min >= max.
              if (next.end - next.start < 1) return;
              onChanged(
                TemperatureRange(
                  minCelsius: fahrenheitToCelsius(next.start.roundToDouble()),
                  maxCelsius: fahrenheitToCelsius(next.end.roundToDouble()),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

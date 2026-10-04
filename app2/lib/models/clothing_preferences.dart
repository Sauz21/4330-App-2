import 'dart:convert';

import 'clothing_model.dart';

/// The temperature window a user wants a clothing item suggested in.
class TemperatureRange {
  const TemperatureRange({
    required this.minCelsius,
    required this.maxCelsius,
  });

  final double minCelsius;
  final double maxCelsius;

  Map<String, dynamic> toJson() => {'min': minCelsius, 'max': maxCelsius};

  static TemperatureRange? fromJson(Object? value) {
    if (value is! Map) return null;
    final min = (value['min'] as num?)?.toDouble();
    final max = (value['max'] as num?)?.toDouble();
    if (min == null || max == null || min >= max) return null;
    return TemperatureRange(minCelsius: min, maxCelsius: max);
  }

  @override
  bool operator ==(Object other) =>
      other is TemperatureRange &&
      other.minCelsius == minCelsius &&
      other.maxCelsius == maxCelsius;

  @override
  int get hashCode => Object.hash(minCelsius, maxCelsius);
}

/// Per-item temperature overrides, keyed by clothing item name.
///
/// An item with no override keeps the range built into [ClothingCatalog].
class ClothingPreferences {
  const ClothingPreferences([this.overrides = const {}]);

  final Map<String, TemperatureRange> overrides;

  bool get isEmpty => overrides.isEmpty;

  bool hasOverrideFor(String itemName) => overrides.containsKey(itemName);

  /// The range to use for [item], preferring the user's override.
  TemperatureRange rangeFor(ClothingItem item) {
    return overrides[item.name] ??
        TemperatureRange(
          minCelsius: item.minTemperatureCelsius,
          maxCelsius: item.maxTemperatureCelsius,
        );
  }

  ClothingPreferences withRange(String itemName, TemperatureRange range) {
    return ClothingPreferences({...overrides, itemName: range});
  }

  ClothingPreferences withoutRange(String itemName) {
    final next = {...overrides}..remove(itemName);
    return ClothingPreferences(next);
  }

  /// The catalog with the user's ranges applied.
  List<ClothingItem> applyTo(List<ClothingItem> items) {
    if (overrides.isEmpty) return items;
    return items.map((item) {
      final range = overrides[item.name];
      if (range == null) return item;
      return item.withTemperatureRange(
        minCelsius: range.minCelsius,
        maxCelsius: range.maxCelsius,
      );
    }).toList(growable: false);
  }

  String encode() => jsonEncode(
        overrides.map((name, range) => MapEntry(name, range.toJson())),
      );

  /// Rebuilds preferences from [encode]. Unknown item names and malformed
  /// entries are dropped so a bad value cannot break the catalog.
  static ClothingPreferences decode(String? raw) {
    if (raw == null || raw.isEmpty) return const ClothingPreferences();

    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const ClothingPreferences();
    }
    if (decoded is! Map) return const ClothingPreferences();

    final knownNames =
        ClothingCatalog.items.map((item) => item.name).toSet();
    final overrides = <String, TemperatureRange>{};
    decoded.forEach((key, value) {
      final name = '$key';
      if (!knownNames.contains(name)) return;
      final range = TemperatureRange.fromJson(value);
      if (range != null) overrides[name] = range;
    });
    return ClothingPreferences(overrides);
  }
}

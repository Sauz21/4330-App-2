import 'package:flutter/foundation.dart';

import '../models/clothing_model.dart';
import '../models/weather_model.dart';

class RecommendationController extends ChangeNotifier {
	Weather? _weather;
	List<ClothingItem> _recommendations = const [];

	Weather? get weather => _weather;
	List<ClothingItem> get recommendations => _recommendations;

	Map<ClothingCategory, List<ClothingItem>> get recommendationsByCategory {
		final grouped = <ClothingCategory, List<ClothingItem>>{};
		for (final item in _recommendations) {
			grouped.putIfAbsent(item.category, () => <ClothingItem>[]).add(item);
		}
		return grouped.map(
			(category, items) => MapEntry(category, List.unmodifiable(items)),
		);
	}

	void updateWeather(Weather weather) {
		_weather = weather;
		_recommendations = _buildRecommendations(weather);
		notifyListeners();
	}

	void clear() {
		_weather = null;
		_recommendations = const [];
		notifyListeners();
	}

	List<ClothingItem> _buildRecommendations(Weather weather) {
		final condition = weather.conditionCode.toLowerCase();
		final isSnowing = condition.contains('snow') || condition.contains('sleet');
		final isRaining = weather.precipitationChance >= 0.4 ||
				condition.contains('rain') ||
				condition.contains('drizzle');

		return ClothingCatalog.items.where((item) {
			return item.isSuitableFor(
				temperatureCelsius: weather.temperatureCelsius,
				precipitationChance: isRaining ? weather.precipitationChance : 0,
				snowing: isSnowing,
			);
		}).toList(growable: false);
	}
}

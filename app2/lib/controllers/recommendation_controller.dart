import 'package:flutter/foundation.dart';

import '../models/clothing_model.dart';
import '../models/clothing_preferences.dart';
import '../models/weather_model.dart';

class RecommendationController extends ChangeNotifier {
	Weather? _weather;
	ClothingPreferences _preferences = const ClothingPreferences();
	List<ClothingItem> _recommendations = const [];

	Weather? get weather => _weather;
	List<ClothingItem> get recommendations => _recommendations;
	ClothingPreferences get preferences => _preferences;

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

	/// Applies the user's temperature preferences and recomputes against the
	/// weather already loaded, if any.
	void updatePreferences(ClothingPreferences preferences) {
		_preferences = preferences;
		final weather = _weather;
		if (weather != null) {
			_recommendations = _buildRecommendations(weather);
		}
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

		return _preferences.applyTo(ClothingCatalog.items).where((item) {
			return item.isSuitableFor(
				temperatureCelsius: weather.temperatureCelsius,
				precipitationChance: isRaining ? weather.precipitationChance : 0,
				snowing: isSnowing,
			);
		}).toList(growable: false);
	}
}

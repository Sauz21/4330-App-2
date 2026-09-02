enum ClothingCategory {
  top,
  bottom,
  outerwear,
  footwear,
  accessory,
}

class ClothingItem {
  const ClothingItem({
    required this.name,
    required this.assetPath,
    required this.category,
    required this.minTemperatureCelsius,
    required this.maxTemperatureCelsius,
    this.rainSuitable = false,
    this.snowSuitable = false,
    this.sunProtection = false,
  });

  final String name;
  final String assetPath;
  final ClothingCategory category;
  final double minTemperatureCelsius;
  final double maxTemperatureCelsius;
  final bool rainSuitable;
  final bool snowSuitable;
  final bool sunProtection;

  bool isSuitableFor({
    required double temperatureCelsius,
    double precipitationChance = 0,
    bool snowing = false,
  }) {
    final temperatureMatches = temperatureCelsius >= minTemperatureCelsius &&
        temperatureCelsius <= maxTemperatureCelsius;
    final precipitationMatches = precipitationChance <= 0 || rainSuitable;
    final snowMatches = !snowing || snowSuitable;
    return temperatureMatches && precipitationMatches && snowMatches;
  }
}

class ClothingCatalog {
  const ClothingCatalog._();

  static const items = <ClothingItem>[
    ClothingItem(
      name: 'Short sleeve shirt',
      assetPath: 'assets/shortsleeve.png',
      category: ClothingCategory.top,
      minTemperatureCelsius: 18,
      maxTemperatureCelsius: 40,
    ),
    ClothingItem(
      name: 'Long sleeve shirt',
      assetPath: 'assets/longsleeve.png',
      category: ClothingCategory.top,
      minTemperatureCelsius: 8,
      maxTemperatureCelsius: 24,
    ),
    ClothingItem(
      name: 'Hoodie',
      assetPath: 'assets/hoodie.png',
      category: ClothingCategory.top,
      minTemperatureCelsius: 4,
      maxTemperatureCelsius: 18,
    ),
    ClothingItem(
      name: 'Pants',
      assetPath: 'assets/pants.png',
      category: ClothingCategory.bottom,
      minTemperatureCelsius: -10,
      maxTemperatureCelsius: 24,
    ),
    ClothingItem(
      name: 'Shorts',
      assetPath: 'assets/shorts.png',
      category: ClothingCategory.bottom,
      minTemperatureCelsius: 20,
      maxTemperatureCelsius: 40,
    ),
    ClothingItem(
      name: 'Big jacket',
      assetPath: 'assets/bigjacket.png',
      category: ClothingCategory.outerwear,
      minTemperatureCelsius: -30,
      maxTemperatureCelsius: 10,
      snowSuitable: true,
    ),
    ClothingItem(
      name: 'Rain jacket',
      assetPath: 'assets/rainjacket.png',
      category: ClothingCategory.outerwear,
      minTemperatureCelsius: 5,
      maxTemperatureCelsius: 22,
      rainSuitable: true,
    ),
    ClothingItem(
      name: 'Tennis shoes',
      assetPath: 'assets/tennisshoes.png',
      category: ClothingCategory.footwear,
      minTemperatureCelsius: 0,
      maxTemperatureCelsius: 35,
    ),
    ClothingItem(
      name: 'Rain boots',
      assetPath: 'assets/rainboots.png',
      category: ClothingCategory.footwear,
      minTemperatureCelsius: 0,
      maxTemperatureCelsius: 25,
      rainSuitable: true,
    ),
    ClothingItem(
      name: 'Sandals',
      assetPath: 'assets/sandals.png',
      category: ClothingCategory.footwear,
      minTemperatureCelsius: 22,
      maxTemperatureCelsius: 40,
    ),
    ClothingItem(
      name: 'Gloves',
      assetPath: 'assets/gloves.png',
      category: ClothingCategory.accessory,
      minTemperatureCelsius: -30,
      maxTemperatureCelsius: 8,
      snowSuitable: true,
    ),
    ClothingItem(
      name: 'Sun hat',
      assetPath: 'assets/sunhat.png',
      category: ClothingCategory.accessory,
      minTemperatureCelsius: 18,
      maxTemperatureCelsius: 40,
      sunProtection: true,
    ),
    ClothingItem(
      name: 'Sunglasses',
      assetPath: 'assets/sunglasses.png',
      category: ClothingCategory.accessory,
      minTemperatureCelsius: 18,
      maxTemperatureCelsius: 40,
      sunProtection: true,
    ),
  ];
}
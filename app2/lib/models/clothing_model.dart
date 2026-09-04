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

  /// A copy of this item with a different temperature window, used to apply
  /// the user's own preferences on top of the catalog defaults.
  ClothingItem withTemperatureRange({
    required double minCelsius,
    required double maxCelsius,
  }) {
    return ClothingItem(
      name: name,
      assetPath: assetPath,
      category: category,
      minTemperatureCelsius: minCelsius,
      maxTemperatureCelsius: maxCelsius,
      rainSuitable: rainSuitable,
      snowSuitable: snowSuitable,
      sunProtection: sunProtection,
    );
  }

  /// Categories that shield the wearer from precipitation, and so have to be
  /// weatherproof when it is wet. Tops, bottoms, and accessories are worn
  /// underneath, so rain and snow do not rule them out.
  static const _shieldingCategories = <ClothingCategory>{
    ClothingCategory.outerwear,
    ClothingCategory.footwear,
  };

  bool isSuitableFor({
    required double temperatureCelsius,
    double precipitationChance = 0,
    bool snowing = false,
  }) {
    final temperatureMatches = temperatureCelsius >= minTemperatureCelsius &&
        temperatureCelsius <= maxTemperatureCelsius;
    if (!temperatureMatches) return false;

    final isWet = snowing || precipitationChance > 0;
    if (!isWet || !_shieldingCategories.contains(category)) return true;

    return snowing ? snowSuitable : rainSuitable;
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
      snowSuitable: true,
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
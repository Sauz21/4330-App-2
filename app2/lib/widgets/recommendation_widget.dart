import 'package:flutter/material.dart';

import '../controllers/recommendation_controller.dart';
import '../models/clothing_model.dart';

class RecommendationWidget extends StatelessWidget {
  const RecommendationWidget({
    required this.controller,
    super.key,
  });

  final RecommendationController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        if (controller.weather == null) {
          return const Center(child: Text('Weather data is not available.'));
        }

        final outfit = _createOutfit(controller.recommendationsByCategory);
        if (outfit.length < 3) {
          return const Center(
            child: Text('A complete outfit is not available for this weather.'),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recommended outfit',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: outfit
                  .map((item) => _ClothingItemCard(item: item))
                  .toList(growable: false),
            ),
          ],
        );
      },
    );
  }

  List<ClothingItem> _createOutfit(
    Map<ClothingCategory, List<ClothingItem>> groupedRecommendations,
  ) {
    final outfit = <ClothingItem>[];
    for (final category in [
      ClothingCategory.top,
      ClothingCategory.bottom,
      ClothingCategory.footwear,
    ]) {
      final items = groupedRecommendations[category];
      if (items != null && items.isNotEmpty) {
        outfit.add(items.first);
      }
    }

    final accessories = groupedRecommendations[ClothingCategory.accessory];
    if (accessories != null) {
      outfit.addAll(accessories.take(2));
    }
    return outfit;
  }
}

class _ClothingItemCard extends StatelessWidget {
  const _ClothingItemCard({required this.item});

  final ClothingItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Image.asset(item.assetPath, fit: BoxFit.contain),
              ),
              const SizedBox(height: 8),
              Text(item.name, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

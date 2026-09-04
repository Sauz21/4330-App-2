import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/preferences_controller.dart';
import '../controllers/recommendation_controller.dart';
import '../controllers/weather_controller.dart';
import '../services/clothing_preferences_service.dart';
import '../services/weather_service.dart';
import '../widgets/recommendation_widget.dart';
import '../widgets/weather_widget.dart';
import 'preferences_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _recommendationController = RecommendationController();
  final _weatherController = WeatherController(
    WeatherService(jwtToken: ''),
  );
  PreferencesController? _preferencesController;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final storage = await SharedPreferences.getInstance();
    if (!mounted) return;

    final controller = PreferencesController(
      ClothingPreferencesService(storage),
    );
    controller.addListener(_applyPreferences);
    setState(() => _preferencesController = controller);
    _applyPreferences();
  }

  void _applyPreferences() {
    final controller = _preferencesController;
    if (controller == null) return;
    _recommendationController.updatePreferences(controller.preferences);
  }

  Future<void> _openPreferences() async {
    final controller = _preferencesController;
    if (controller == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PreferencesScreen(controller: controller),
      ),
    );
  }

  @override
  void dispose() {
    _preferencesController?.removeListener(_applyPreferences);
    _preferencesController?.dispose();
    _recommendationController.dispose();
    _weatherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Clothing preferences',
            onPressed: _preferencesController == null ? null : _openPreferences,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: WeatherWidget(controller: _weatherController),
          ),
          Expanded(
            child: RecommendationWidget(
              controller: _recommendationController,
            ),
          ),
        ],
      ),
    );
  }
}

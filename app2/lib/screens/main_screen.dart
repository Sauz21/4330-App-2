import 'package:flutter/material.dart';

import '../controllers/recommendation_controller.dart';
import '../controllers/weather_controller.dart';
import '../services/weather_service.dart';
import '../widgets/recommendation_widget.dart';
import '../widgets/weather_widget.dart';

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

  @override
  void dispose() {
    _recommendationController.dispose();
    _weatherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
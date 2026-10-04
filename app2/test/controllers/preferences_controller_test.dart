import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app2/controllers/preferences_controller.dart';
import 'package:app2/models/clothing_preferences.dart';
import 'package:app2/services/clothing_preferences_service.dart';

void main() {
  const shortsRange = TemperatureRange(minCelsius: 15, maxCelsius: 40);

  Future<PreferencesController> buildController() async {
    final storage = await SharedPreferences.getInstance();
    return PreferencesController(ClothingPreferencesService(storage));
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts with no overrides when nothing is stored', () async {
    final controller = await buildController();
    expect(controller.preferences.isEmpty, isTrue);
    controller.dispose();
  });

  test('setRange stores the override and notifies', () async {
    final controller = await buildController();
    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.setRange('Shorts', shortsRange);

    expect(controller.preferences.hasOverrideFor('Shorts'), isTrue);
    expect(notifications, 1);
    controller.dispose();
  });

  test('overrides survive a reload from storage', () async {
    final controller = await buildController();
    await controller.setRange('Shorts', shortsRange);
    controller.dispose();

    final reloaded = await buildController();

    expect(reloaded.preferences.hasOverrideFor('Shorts'), isTrue);
    expect(reloaded.preferences.overrides['Shorts'], shortsRange);
    reloaded.dispose();
  });

  test('resetItem removes one override', () async {
    final controller = await buildController();
    await controller.setRange('Shorts', shortsRange);

    await controller.resetItem('Shorts');

    expect(controller.preferences.hasOverrideFor('Shorts'), isFalse);
    controller.dispose();
  });

  test('resetItem does nothing when there is no override', () async {
    final controller = await buildController();
    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.resetItem('Shorts');

    expect(notifications, 0);
    controller.dispose();
  });

  test('resetAll clears everything and clears storage', () async {
    final controller = await buildController();
    await controller.setRange('Shorts', shortsRange);
    await controller.resetAll();
    controller.dispose();

    final reloaded = await buildController();

    expect(reloaded.preferences.isEmpty, isTrue);
    reloaded.dispose();
  });

  test('corrupt stored preferences load as empty', () async {
    SharedPreferences.setMockInitialValues({
      'clothing_temperature_preferences': 'garbage',
    });

    final controller = await buildController();

    expect(controller.preferences.isEmpty, isTrue);
    controller.dispose();
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app2/controllers/preferences_controller.dart';
import 'package:app2/models/clothing_preferences.dart';
import 'package:app2/screens/preferences_screen.dart';
import 'package:app2/services/clothing_preferences_service.dart';

void main() {
  late PreferencesController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    controller = PreferencesController(ClothingPreferencesService(storage));
  });

  tearDown(() => controller.dispose());

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PreferencesScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists a slider for every catalog item', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpScreen(tester);

    expect(find.byType(RangeSlider), findsNWidgets(13));
    expect(find.text('Shorts'), findsOneWidget);
    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Accessories'), findsOneWidget);
  });

  testWidgets('shows the catalog range in Fahrenheit', (tester) async {
    await pumpScreen(tester);

    // Shorts default to 20-40 C, which is 68-104 F.
    expect(find.text('68 F to 104 F'), findsOneWidget);
  });

  testWidgets('reflects a stored override', (tester) async {
    await controller.setRange(
      'Shorts',
      const TemperatureRange(minCelsius: 15, maxCelsius: 40),
    );

    await pumpScreen(tester);

    // 15 C is 59 F.
    expect(find.text('59 F to 104 F'), findsOneWidget);
  });

  testWidgets('a reset button appears only for customised items',
      (tester) async {
    await pumpScreen(tester);
    expect(find.byIcon(Icons.restore), findsNothing);

    await controller.setRange(
      'Shorts',
      const TemperatureRange(minCelsius: 15, maxCelsius: 40),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.restore), findsOneWidget);
  });

  testWidgets('the reset button clears that override', (tester) async {
    await controller.setRange(
      'Shorts',
      const TemperatureRange(minCelsius: 15, maxCelsius: 40),
    );
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.restore));
    await tester.pumpAndSettle();

    expect(controller.preferences.hasOverrideFor('Shorts'), isFalse);
    expect(find.text('68 F to 104 F'), findsOneWidget);
  });

  testWidgets('reset all is disabled until something is customised',
      (tester) async {
    await pumpScreen(tester);

    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Reset all'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('reset all clears every override', (tester) async {
    await controller.setRange(
      'Shorts',
      const TemperatureRange(minCelsius: 15, maxCelsius: 40),
    );
    await controller.setRange(
      'Hoodie',
      const TemperatureRange(minCelsius: -2, maxCelsius: 16),
    );
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Reset all'));
    await tester.pumpAndSettle();

    expect(controller.preferences.isEmpty, isTrue);
  });

  testWidgets('dragging a slider saves a new range', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpScreen(tester);

    final shortsSlider = find.byType(RangeSlider).at(4);
    await tester.drag(shortsSlider, const Offset(-80, 0));
    await tester.pumpAndSettle();

    expect(controller.preferences.hasOverrideFor('Shorts'), isTrue);
  });
}

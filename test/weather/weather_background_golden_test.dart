import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:skyly/ui/weather_background.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: Scaffold(body: child),
    );
  }

  testGoldens('Clear day scene', (tester) async {
    final widget = WeatherBackground(
      code: 0,
      isNight: false,
      nightProgress: 0.0,
      enabled: false,
      motionEnabled: false, // 🧊 GOLDEN: motion kapalı
      windSpeed: 2,
      sunrise: DateTime(2024, 1, 1, 7),
      sunset: DateTime(2024, 1, 1, 18),
    );

    await tester.pumpWidgetBuilder(
      wrap(widget),
      surfaceSize: const Size(390, 844),
    );

    await tester.pump(); // ⛔ tek frame

    await screenMatchesGolden(tester, 'clear_day_scene');
  });

  testGoldens('Storm night scene', (tester) async {
    final widget = WeatherBackground(
      code: 95,
      isNight: true,
      nightProgress: 1.0,
      enabled: false,
      motionEnabled: false, // 🧊 GOLDEN: motion kapalı
      windSpeed: 15,
      sunrise: DateTime(2024, 1, 1, 7),
      sunset: DateTime(2024, 1, 1, 18),
    );

    await tester.pumpWidgetBuilder(
      wrap(widget),
      surfaceSize: const Size(390, 844),
    );

    await tester.pump(); // ⛔ tek frame

    await screenMatchesGolden(tester, 'storm_night_scene');
  });
}

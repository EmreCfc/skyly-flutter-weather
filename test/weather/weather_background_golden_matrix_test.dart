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
      home: Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.expand(
          child: ColoredBox(
            color: Colors.black,
            child: child,
          ),
        ),
      ),
    );
  }
  Future<void> pumpGolden(
      WidgetTester tester, {
        required String goldenName,
        required Size size,
        required WeatherBackground background,
      }) async {
    await tester.pumpWidgetBuilder(
      wrap(background),
      surfaceSize: size,
    );

    await tester.pump(); // ⛔ tek frame

    await screenMatchesGolden(tester, goldenName);
  }

  group('WeatherBackground – Golden Matrix', () {
    testGoldens('Clear day matrix', (tester) async {
      // PHONE
      await pumpGolden(
        tester,
        goldenName: 'clear_day_phone',
        size: const Size(390, 844),
        background: WeatherBackground(
          code: 0,
          isNight: false,
          nightProgress: 0.0,
          enabled: false,
          motionEnabled: false,
        ),
      );

      // TABLET PORTRAIT
      await pumpGolden(
        tester,
        goldenName: 'clear_day_tablet_portrait',
        size: const Size(834, 1194),
        background: WeatherBackground(
          code: 0,
          isNight: false,
          nightProgress: 0.0,
          enabled: false,
          motionEnabled: false,
        ),
      );

      // TABLET LANDSCAPE
      await pumpGolden(
        tester,
        goldenName: 'clear_day_tablet_landscape',
        size: const Size(1194, 834),
        background: WeatherBackground(
          code: 0,
          isNight: false,
          nightProgress: 0.0,
          enabled: false,
          motionEnabled: false,
        ),
      );
    });

    testGoldens('Storm night matrix', (tester) async {
      // PHONE
      await pumpGolden(
        tester,
        goldenName: 'storm_night_phone',
        size: const Size(390, 844),
        background: WeatherBackground(
          code: 95,
          isNight: true,
          nightProgress: 1.0,
          enabled: false,
          motionEnabled: false,
        ),
      );

      // TABLET PORTRAIT
      await pumpGolden(
        tester,
        goldenName: 'storm_night_tablet_portrait',
        size: const Size(834, 1194),
        background: WeatherBackground(
          code: 95,
          isNight: true,
          nightProgress: 1.0,
          enabled: false,
          motionEnabled: false,
        ),
      );

      // TABLET LANDSCAPE
      await pumpGolden(
        tester,
        goldenName: 'storm_night_tablet_landscape',
        size: const Size(1194, 834),
        background: WeatherBackground(
          code: 95,
          isNight: true,
          nightProgress: 1.0,
          enabled: false,
          motionEnabled: false,
        ),
      );
    });
  });
}

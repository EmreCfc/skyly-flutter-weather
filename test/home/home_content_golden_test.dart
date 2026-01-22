import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

import 'package:skyly/features/weather/widgets/home_content.dart';
import 'package:skyly/features/weather/models/weather_ui_model.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
  });

  group('HomeContent – Full App Golden Matrix', () {
    Future<void> _runScenario(
        WidgetTester tester, {
          required String goldenName,
          required WeatherUiModel ui,
          required bool isNight,
        }) async {
      await tester.pumpWidgetBuilder(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ───────── PHONE ─────────
              SizedBox(
                width: 390,
                child: Container(
                  color: isNight ? const Color(0xFF0E1325) : const Color(0xFFEAF1FF),
                  child: HomeContent(
                    ui: ui,
                    place: 'Istanbul, TR',
                    nowText: 'Mon, 1 Jan • 12:00',
                    isNight: isNight,
                    isUpdating: false,
                    canFavorite: true,
                    isFavorite: false,
                    pageCount: 1,
                    pageIndex: 0,
                    onSearch: () {},
                    onRefresh: () {},
                    onToggleFavorite: () {},
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // ───────── TABLET ─────────
              SizedBox(
                width: 1024,
                child: Container(
                  color: isNight ? const Color(0xFF0E1325) : const Color(0xFFEAF1FF),
                  child: HomeContent(
                    ui: ui,
                    place: 'Istanbul, TR',
                    nowText: 'Mon, 1 Jan • 12:00',
                    isNight: isNight,
                    isUpdating: false,
                    canFavorite: true,
                    isFavorite: false,
                    pageCount: 1,
                    pageIndex: 0,
                    onSearch: () {},
                    onRefresh: () {},
                    onToggleFavorite: () {},
                  ),
                ),
              ),
            ],
          ),
        ),
        surfaceSize: const Size(1500, 1100),
      );

      await screenMatchesGolden(tester, goldenName);
    }

    testGoldens('Clear – Day', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'clear_day_phone_tablet',
        isNight: false,
        ui: _base(code: 0),
      );
    });

    testGoldens('Clear – Night', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'clear_night_phone_tablet',
        isNight: true,
        ui: _base(code: 0),
      );
    });

    testGoldens('Rain – Day', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'rain_day_phone_tablet',
        isNight: false,
        ui: _base(code: 61),
      );
    });

    testGoldens('Storm – Night', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'storm_night_phone_tablet',
        isNight: true,
        ui: _base(code: 95),
      );
    });
  });
}

/// ─────────────────────────────────────────────
/// FAKE UI MODEL
/// ─────────────────────────────────────────────

WeatherUiModel _base({required int code}) {
  return WeatherUiModel(
    temp: 22,
    feelsLike: 21,
    wind: 4.2,
    humidity: 62,
    uvIndex: 4.5,
    code: code,
    hourlyTime: List.generate(24, (i) => DateTime(2025, 1, 1, i)),
    hourlyTemp: List.generate(24, (i) => 20.0 + i * 0.2),
    hourlyCode: List.generate(24, (_) => code),
    dailyTime: List.generate(7, (i) => DateTime(2025, 1, 1 + i)),
    dailyMax: List.generate(7, (i) => 24.0 + i),
    dailyMin: List.generate(7, (i) => 14.0 + i),
    dailyCode: List.generate(7, (_) => code),
  );
}

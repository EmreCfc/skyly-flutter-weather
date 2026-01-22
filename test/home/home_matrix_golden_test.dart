import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

import 'package:skyly/features/weather/widgets/home_content.dart';
import 'package:skyly/features/weather/models/weather_ui_model.dart';
import 'package:skyly/ui/weather_background.dart';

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
          home: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── PHONE ─────────────────────────────
              _goldenHome(
                ui: ui,
                isNight: isNight,
                width: 390,
              ),

              const SizedBox(width: 24),

              // ── TABLET ────────────────────────────
              _goldenHome(
                ui: ui,
                isNight: isNight,
                width: 1024,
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
        ui: _clearDay(),
      );
    });

    testGoldens('Clear – Night', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'clear_night_phone_tablet',
        isNight: true,
        ui: _clearNight(),
      );
    });

    testGoldens('Rain – Day', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'rain_day_phone_tablet',
        isNight: false,
        ui: _rainDay(),
      );
    });

    testGoldens('Storm – Night', (tester) async {
      await _runScenario(
        tester,
        goldenName: 'storm_night_phone_tablet',
        isNight: true,
        ui: _stormNight(),
      );
    });
  });
}

/// ─────────────────────────────────────────────
/// GOLDEN HOME WRAPPER
/// WeatherBackground + HomeContent (REAL APP LOOK)
/// ─────────────────────────────────────────────

Widget _goldenHome({
  required WeatherUiModel ui,
  required bool isNight,
  required double width,
}) {
  return SizedBox(
    width: width,
    child: Stack(
      children: [
        // BACKGROUND (animasyon kapalı)
        Positioned.fill(
          child: WeatherBackground(
            enabled: false,
            code: ui.code,
            isNight: isNight,
            nightProgress: isNight ? 1.0 : 0.0,
            windSpeed: ui.wind,
          ),
        ),

        // FOREGROUND (asıl UI)
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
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
  );
}

/// ─────────────────────────────────────────────
/// FAKE WEATHER UI MODELS (SENARYOLAR)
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

WeatherUiModel _clearDay() => _base(code: 0);
WeatherUiModel _clearNight() => _base(code: 0);
WeatherUiModel _rainDay() => _base(code: 61);
WeatherUiModel _stormNight() => _base(code: 95);

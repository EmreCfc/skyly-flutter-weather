import 'dart:ui';
import 'package:flutter/material.dart';
import 'weather_logic.dart';
import 'package:skyly/ui/weather/effects/weather_overlays.dart';

class WeatherSceneState {
  final String group;
  final List<Color> backgroundColors;
  final bool needsClouds;
  final bool needsParticles;
  final bool needsLightning;
  final bool needsGlow;
  final int rainParticleCount;
  final double twilightStrength;

  const WeatherSceneState({
    required this.group,
    required this.backgroundColors,
    required this.needsClouds,
    required this.needsParticles,
    required this.needsLightning,
    required this.needsGlow,
    required this.rainParticleCount,
    required this.twilightStrength,
  });

  factory WeatherSceneState.compute({
    required int code,
    required bool isNight,
    required double nightProgress,
    required DateTime? sunrise,
    required DateTime? sunset,
    required Size screenSize,
    required DateTime now,
  }) {
    final group = weatherGroup(code);
    debugPrint('WEATHER DEBUG → code=$code, group=$group');

    final day = weatherBackgroundColors(
      group: group,
      night: false,
    );
    final night = weatherBackgroundColors(
      group: group,
      night: true,
    );

    final colors = [
      Color.lerp(day[0], night[0], nightProgress)!,
      Color.lerp(day[1], night[1], nightProgress)!,
    ];

    // ✅ SADECE OVERCAST BULUT ÇİZER
    final needsClouds = group == 'cloudy';

    final needsLightning = group == 'storm';

    final usesLottieRain =
        (code >= 51 && code <= 67) || (code >= 80 && code <= 82);
    final needsParticles = group == 'rain' && !usesLottieRain;

    final needsGlow = group == 'clear' && nightProgress < 0.15;

    final area = screenSize.width * screenSize.height;
    final rainCount =
    area < 350000 ? 70 : (area < 700000 ? 110 : 160);

    final twilight = computeTwilightStrength(
      now: now,
      sunrise: sunrise,
      sunset: sunset,
    );

    return WeatherSceneState(
      group: group,
      backgroundColors: colors,
      needsClouds: needsClouds,
      needsParticles: needsParticles,
      needsLightning: needsLightning,
      needsGlow: needsGlow,
      rainParticleCount: rainCount,
      twilightStrength: twilight,
    );
  }
}

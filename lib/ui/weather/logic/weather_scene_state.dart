import 'dart:ui';
import 'package:flutter/foundation.dart';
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

  // Set true if you explicitly want verbose logs in debug builds.
  static const bool _verboseWeatherLogs = false;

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

    if (kDebugMode && _verboseWeatherLogs) {
      debugPrint('WEATHER DEBUG → code=$code, group=$group');
    }

    final day = weatherBackgroundColors(
      group: group,
      night: false,
    );
    final night = weatherBackgroundColors(
      group: group,
      night: true,
    );

    final t = nightProgress.clamp(0.0, 1.0);
    final colors = <Color>[
      Color.lerp(day[0], night[0], t)!,
      Color.lerp(day[1], night[1], t)!,
    ];

    // Only draw clouds for overcast scene
    final needsClouds = group == 'cloudy';

    final needsLightning = group == 'storm';

    // If Lottie already provides rain, don't add particle rain on top.
    final usesLottieRain =
        (code >= 51 && code <= 67) || (code >= 80 && code <= 82);
    final needsParticles = group == 'rain' && !usesLottieRain;

    // Sun glow only on clear daytime (or near-day)
    final needsGlow = group == 'clear' && t < 0.15;

    // Particle count scaled by area
    final area = screenSize.width * screenSize.height;
    final rainCount = area < 350000 ? 70 : (area < 700000 ? 110 : 160);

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

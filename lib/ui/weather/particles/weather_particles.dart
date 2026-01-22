import 'package:flutter/material.dart';
import 'package:skyly/ui/weather/particles/particles_layer.dart';

class WeatherParticles extends StatelessWidget {
  final double progress;
  final bool isNight;
  final int count;

  const WeatherParticles({
    super.key,
    required this.progress,
    required this.isNight,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return ParticlesLayer(
      progress: progress,
      type: ParticleType.rain,
      night: isNight,
      count: count,
    );
  }
}

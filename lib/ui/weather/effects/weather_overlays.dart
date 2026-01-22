import 'dart:math';
import 'package:flutter/material.dart';

/// =======================
///  VIGNETTE
/// =======================
class SoftVignette extends StatelessWidget {
  final double nightProgress;
  const SoftVignette({super.key, required this.nightProgress});

  @override
  Widget build(BuildContext context) {
    final o = 0.05 + 0.08 * nightProgress;
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.15),
            radius: 1.15,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(o),
            ],
            stops: const [0.62, 1.0],
          ),
        ),
      ),
    );
  }
}

/// =======================
///  SUN GLOW (CLEAR DAY)
/// =======================
class SunGlow extends StatelessWidget {
  final double progress;
  const SunGlow({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final p = (sin(progress * 2 * pi) + 1) / 2;
    final o = 0.09 + 0.07 * p;
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.7, -0.9),
            radius: 0.9,
            colors: [
              Colors.white.withOpacity(o),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

/// =======================
///  LIGHTNING FLASH
/// =======================
class LightningFlash extends StatelessWidget {
  final double progress;
  const LightningFlash({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    double flash = 0.0;

    if (progress < 0.03) {
      flash = (0.03 - progress) / 0.03;
    } else if (progress > 0.50 && progress < 0.53) {
      flash = (0.53 - progress) / 0.03;
    }

    if (flash <= 0) return const SizedBox.shrink();

    return IgnorePointer(
      child: Container(
        color: Colors.white.withOpacity(0.18 * flash),
      ),
    );
  }
}

/// =======================
///  TWILIGHT OVERLAY
/// =======================
class TwilightOverlay extends StatelessWidget {
  const TwilightOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.2, -1.0),
          end: Alignment(0.2, 1.0),
          colors: [
            Color(0x00FFFFFF),
            Color(0x22FF8A5B),
            Color(0x33FF4D8D),
            Color(0x00FFFFFF),
          ],
          stops: [0.0, 0.45, 0.62, 1.0],
        ),
      ),
    );
  }
}

/// =======================
///  TWILIGHT STRENGTH LOGIC
/// =======================
double computeTwilightStrength({
  required DateTime now,
  required DateTime? sunrise,
  required DateTime? sunset,
}) {
  if (sunrise == null || sunset == null) return 0.0;

  const window = Duration(minutes: 45);

  double near(DateTime t) {
    final d = now.difference(t).abs();
    if (d > window) return 0.0;
    final x = 1.0 - (d.inSeconds / window.inSeconds);
    return x * x * (3 - 2 * x);
  }

  return max(near(sunrise), near(sunset));
}

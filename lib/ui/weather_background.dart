import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'package:skyly/ui/weather/effects/weather_overlays.dart';
import 'package:skyly/ui/weather/clouds/cloud_layer.dart';
import 'package:skyly/ui/weather/lottie/weather_lottie_layer.dart';
import 'package:skyly/ui/weather/clouds/cloud_texture_generator.dart';
import 'package:skyly/ui/weather/particles/weather_particles.dart';
import 'package:skyly/ui/weather/logic/weather_scene_state.dart';

class WeatherBackground extends StatefulWidget {
  final int code;
  final bool isNight;
  final double? nightProgress;
  final bool enabled;
  final bool motionEnabled;
  final double windSpeed;
  final DateTime? sunrise;
  final DateTime? sunset;

  const WeatherBackground({
    super.key,
    required this.code,
    required this.isNight,
    this.nightProgress,
    this.enabled = true,
    this.motionEnabled = true,
    this.windSpeed = 0,
    this.sunrise,
    this.sunset,
  });

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  ui.Image? _texA;
  ui.Image? _texB;

  bool _texLoading = false;

  WeatherSceneState? _scene;
  Size? _lastSize;

  static const double _staticProgress = 0.35; // golden / motion off

  // =======================
  // LIFECYCLE
  // =======================
  @override
  void initState() {
    super.initState();

    if (widget.motionEnabled) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 90),
      )..repeat();

      if (!widget.enabled) {
        _controller!.stop();
      }
    }
    // IMPORTANT:
    // Do NOT generate cloud textures here. It can block the first frame on low-end devices.
  }

  @override
  void didUpdateWidget(covariant WeatherBackground oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_controller != null && oldWidget.enabled != widget.enabled) {
      widget.enabled ? _controller!.repeat() : _controller!.stop();
    }

    if (oldWidget.code != widget.code ||
        oldWidget.isNight != widget.isNight ||
        oldWidget.nightProgress != widget.nightProgress ||
        oldWidget.sunrise != widget.sunrise ||
        oldWidget.sunset != widget.sunset) {
      _scene = null; // force recompute
      // We will re-check cloud needs in build() and load textures lazily if required.
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _texA?.dispose();
    _texB?.dispose();
    super.dispose();
  }

  // =======================
  // TEXTURES (LAZY)
  // =======================
  void _ensureCloudTexturesIfNeeded(bool needsClouds) {
    if (!needsClouds) return;

    // Already loaded
    if (_texA != null && _texB != null) return;

    // In-flight
    if (_texLoading) return;

    _texLoading = true;

    // Start AFTER first frame to avoid blocking startup rendering.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // Lower resolution for much faster generation on low-end devices.
        // If you want a bit more detail: try 384x192.
        final a = await makeCloudTexture(seed: 12, width: 256, height: 128);
        final b = await makeCloudTexture(seed: 34, width: 256, height: 128);

        if (!mounted) return;
        setState(() {
          _texA = a;
          _texB = b;
        });
      } catch (_) {
        // silent fail is acceptable; clouds will simply not render
      } finally {
        _texLoading = false;
      }
    });
  }

  // =======================
  // BUILD
  // =======================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final now = widget.motionEnabled
        ? DateTime.now()
        : DateTime(2024, 6, 21, 12); // deterministic frame

    if (_scene == null || _lastSize != size) {
      _lastSize = size;
      _scene = WeatherSceneState.compute(
        code: widget.code,
        isNight: widget.isNight,
        nightProgress:
        (widget.nightProgress ?? (widget.isNight ? 1.0 : 0.0))
            .clamp(0.0, 1.0),
        sunrise: widget.sunrise,
        sunset: widget.sunset,
        screenSize: size,
        now: now,
      );
    }

    final scene = _scene!;
    _ensureCloudTexturesIfNeeded(scene.needsClouds);

    final progress = widget.motionEnabled
        ? (_controller?.value ?? 0.0)
        : _staticProgress;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: scene.backgroundColors,
          ),
        ),
        child: Stack(
          children: [
            // ☁️ CLOUDS
            if (scene.needsClouds && _texA != null && _texB != null)
              Positioned.fill(
                child: RepaintBoundary(
                  child: CloudLayer(
                    progress: progress,
                    nightProgress:
                    widget.nightProgress ?? (widget.isNight ? 1 : 0),
                    texA: _texA!,
                    texB: _texB!,
                  ),
                ),
              ),

            // ☀️ SUN GLOW
            if (scene.needsGlow)
              Positioned.fill(
                child: SunGlow(progress: progress),
              ),

            // 🌧️ PARTICLES
            if (scene.needsParticles)
              Positioned.fill(
                child: RepaintBoundary(
                  child: WeatherParticles(
                    progress: progress,
                    isNight: widget.isNight,
                    count: scene.rainParticleCount,
                  ),
                ),
              ),

            // ⚡ LIGHTNING
            if (scene.needsLightning && widget.motionEnabled)
              Positioned.fill(
                child: LightningFlash(progress: progress),
              ),

            // 🎞️ LOTTIE
            Positioned.fill(
              child: WeatherLottieLayer(
                code: widget.code,
                isNight: widget.isNight,
                enabled: widget.enabled,
              ),
            ),

            // 🌅 TWILIGHT
            if (scene.twilightStrength > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: scene.twilightStrength,
                    child: const TwilightOverlay(),
                  ),
                ),
              ),

            // 🌑 VIGNETTE (always on top)
            Positioned.fill(
              child: SoftVignette(
                nightProgress:
                widget.nightProgress ?? (widget.isNight ? 1 : 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

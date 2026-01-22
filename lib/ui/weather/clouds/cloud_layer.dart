import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class CloudLayer extends StatelessWidget {
  final double progress;
  final double nightProgress;
  final ui.Image texA;
  final ui.Image texB;

  const CloudLayer({
    super.key,
    required this.progress,
    required this.nightProgress,
    required this.texA,
    required this.texB,
  });

  @override
  Widget build(BuildContext context) {
    final baseOpacity = _lerp(0.22, 0.16, nightProgress);
    final wobbleY = sin(progress * 2 * pi) * 6.0;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          _CloudStripe(
            image: texA,
            progress: progress,
            speed: 0.07,
            dxAmp: 220,
            y: 0.10,
            yOffset: wobbleY * 0.35,
            opacity: baseOpacity * 0.55,
            blur: 6,
            scale: 1.30,
          ),
          _CloudStripe(
            image: texB,
            progress: progress,
            speed: 0.11,
            dxAmp: 320,
            y: 0.22,
            yOffset: wobbleY * 0.55,
            opacity: baseOpacity * 0.75,
            blur: 5,
            scale: 1.55,
          ),
          _CloudStripe(
            image: texA,
            progress: progress,
            speed: 0.15,
            dxAmp: 420,
            y: 0.36,
            yOffset: wobbleY * 0.75,
            opacity: baseOpacity,
            blur: 4,
            scale: 1.85,
          ),
        ],
      ),
    );
  }
}

class _CloudStripe extends StatelessWidget {
  final ui.Image image;
  final double progress;
  final double speed;
  final double dxAmp;
  final double y;
  final double yOffset;
  final double opacity;
  final double blur;
  final double scale;

  const _CloudStripe({
    required this.image,
    required this.progress,
    required this.speed,
    required this.dxAmp,
    required this.y,
    required this.yOffset,
    required this.opacity,
    required this.blur,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final h = c.maxHeight;
        final dx = (progress * 2 - 1) * dxAmp * speed;

        return Opacity(
          opacity: opacity,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: CustomPaint(
              size: Size.infinite,
              painter: _TiledImagePainter(
                image: image,
                dx: dx,
                y: h * y + yOffset,
                scale: scale,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TiledImagePainter extends CustomPainter {
  final ui.Image image;
  final double dx;
  final double y;
  final double scale;

  const _TiledImagePainter({
    required this.image,
    required this.dx,
    required this.y,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.high;

    final targetH = size.height * 0.55 * scale;
    final aspect = image.width / image.height;
    final targetW = targetH * aspect;

    double startX = -targetW + dx;
    while (startX < size.width + targetW) {
      final dst = Rect.fromLTWH(startX, y, targetW, targetH);
      final src = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      canvas.drawImageRect(image, src, dst, paint);
      startX += targetW * 0.85;
    }
  }

  @override
  bool shouldRepaint(covariant _TiledImagePainter old) {
    return old.dx != dx ||
        old.y != y ||
        old.scale != scale ||
        old.image != image;
  }
}

double _lerp(num a, num b, double t) => a + (b - a) * t;

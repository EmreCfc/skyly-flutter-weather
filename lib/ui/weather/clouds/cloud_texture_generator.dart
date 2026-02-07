import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

Future<ui.Image> makeCloudTexture({
  required int seed,
  required int width,
  required int height,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rnd = Random(seed);

  // Clear / base
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = Colors.transparent,
  );

  // -----------------------
  // 1) Soft cloud blobs
  // -----------------------
  // 42 -> 24 : big win on low-end devices, still looks cloudy
  const blobCount = 24;

  for (int i = 0; i < blobCount; i++) {
    final x = rnd.nextDouble() * width;
    final y = (rnd.nextDouble() * 0.65 + 0.15) * height;

    // Keep radii but slightly narrower spread
    final r = (rnd.nextDouble() * 0.16 + 0.08) * width;

    // Slightly higher alpha so fewer blobs still look good
    final alpha = 0.06 + rnd.nextDouble() * 0.07;

    // Blur is expensive: reduce sigma multipliers a bit
    final p = Paint()
      ..color = Colors.white.withOpacity(alpha)
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, r * 0.14);

    canvas.drawCircle(Offset(x, y), r, p);

    // Small highlight pass (also cheaper blur)
    final hp = Paint()
      ..color = Colors.white.withOpacity(alpha * 0.60)
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, r * 0.08);

    canvas.drawCircle(
      Offset(x - r * 0.16, y - r * 0.13),
      r * 0.72,
      hp,
    );
  }

  // -----------------------
  // 2) Grain: drawPoints instead of thousands of drawRect calls
  // -----------------------
  // (width*height/80) was 1200..3000, which is heavy.
  // Use fewer points and draw them in a single call.
  final grainPaint = Paint()
    ..color = Colors.white.withOpacity(0.02)
    ..blendMode = BlendMode.softLight
    ..strokeWidth = 1.0
    ..strokeCap = StrokeCap.square;

  // Fewer dots for speed; still gives texture.
  final dots = (width * height / 160).clamp(600, 1600).toInt();

  // Pre-generate points
  final points = List<Offset>.generate(
    dots,
        (_) => Offset(rnd.nextDouble() * width, rnd.nextDouble() * height),
    growable: false,
  );

  canvas.drawPoints(ui.PointMode.points, points, grainPaint);

  // -----------------------
  // 3) Rasterize
  // -----------------------
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  return image;
}

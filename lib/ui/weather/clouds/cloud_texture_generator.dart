import 'dart:math';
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

  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = Colors.transparent,
  );

  for (int i = 0; i < 42; i++) {
    final x = rnd.nextDouble() * width;
    final y = (rnd.nextDouble() * 0.65 + 0.15) * height;
    final r = (rnd.nextDouble() * 0.18 + 0.08) * width;
    final alpha = 0.05 + rnd.nextDouble() * 0.08;

    final p = Paint()
      ..color = Colors.white.withOpacity(alpha)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18);

    canvas.drawCircle(Offset(x, y), r, p);

    final hp = Paint()
      ..color = Colors.white.withOpacity(alpha * 0.65)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.10);

    canvas.drawCircle(
      Offset(x - r * 0.18, y - r * 0.15),
      r * 0.75,
      hp,
    );
  }

  final grainPaint = Paint()
    ..color = Colors.white.withOpacity(0.02)
    ..blendMode = BlendMode.softLight;

  final dots = (width * height / 80).clamp(1200, 3000).toInt();
  for (int i = 0; i < dots; i++) {
    final x = rnd.nextDouble() * width;
    final y = rnd.nextDouble() * height;
    canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), grainPaint);
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  return image;
}

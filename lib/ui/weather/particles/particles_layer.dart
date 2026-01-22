import 'dart:math';
import 'package:flutter/material.dart';

enum ParticleType { rain, snow }

class ParticlesLayer extends StatefulWidget {
  final double progress;
  final ParticleType type;
  final bool night;
  final int? count;

  const ParticlesLayer({
    super.key,
    required this.progress,
    required this.type,
    required this.night,
    this.count,
  });

  @override
  State<ParticlesLayer> createState() => _ParticlesLayerState();
}

class _ParticlesLayerState extends State<ParticlesLayer> {
  late List<_Particle> _ps;

  void _rebuildParticles() {
    final rnd = Random(42);
    final defaultCount = widget.type == ParticleType.rain ? 120 : 80;
    final count = (widget.count ?? defaultCount).clamp(20, 400);

    _ps = List.generate(count, (_) {
      final x = rnd.nextDouble();
      final y = rnd.nextDouble();
      final v = widget.type == ParticleType.rain
          ? (0.8 + rnd.nextDouble() * 1.6)
          : (0.25 + rnd.nextDouble() * 0.6);
      final s = widget.type == ParticleType.rain
          ? (0.7 + rnd.nextDouble() * 1.6)
          : (1.5 + rnd.nextDouble() * 3.5);

      return _Particle(
        x: x,
        y: y,
        speed: v,
        size: s,
        seed: rnd.nextDouble(),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _rebuildParticles();
  }

  @override
  void didUpdateWidget(covariant ParticlesLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type || oldWidget.count != widget.count) {
      _rebuildParticles();
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ParticlesPainter(
          particles: _ps,
          progress: widget.progress,
          type: widget.type,
          night: widget.night,
        ),
      ),
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double speed;
  final double size;
  final double seed;

  const _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.seed,
  });
}

class _ParticlesPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final ParticleType type;
  final bool night;

  _ParticlesPainter({
    required this.particles,
    required this.progress,
    required this.type,
    required this.night,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rainPaint = Paint()
      ..color = Colors.white.withOpacity(night ? 0.14 : 0.18)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final snowPaint = Paint()
      ..color = Colors.white.withOpacity(night ? 0.30 : 0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0);

    for (final p in particles) {
      final dy = (progress * p.speed + p.seed) % 1.0;
      final yy = (p.y + dy) % 1.0;

      final xx = p.x +
          (type == ParticleType.snow
              ? sin((progress + p.seed) * 2 * pi) * 0.01
              : 0.0);

      final px = xx * size.width;
      final py = yy * size.height;

      if (type == ParticleType.rain) {
        final len = 10 + p.size * 6;
        canvas.drawLine(
          Offset(px, py),
          Offset(px - 4, py + len),
          rainPaint,
        );
      } else {
        canvas.drawCircle(
          Offset(px, py),
          1.8 + p.size * 0.8,
          snowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter old) {
    return old.progress != progress ||
        old.type != type ||
        old.night != night;
  }
}

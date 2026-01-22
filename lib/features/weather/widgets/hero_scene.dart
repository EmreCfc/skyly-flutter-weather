import 'package:flutter/material.dart';

class HeroScene extends StatelessWidget {
  final String place;
  final double temp;
  final String desc;
  final IconData icon;
  final bool isNight;

  const HeroScene({
    super.key,
    required this.place,
    required this.temp,
    required this.desc,
    required this.icon,
    required this.isNight,
  });

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.96) : Colors.black.withOpacity(0.92);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.78) : Colors.black.withOpacity(0.62);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 18, offset: Offset(0, 8), color: Colors.black26)
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${temp.toStringAsFixed(0)}°',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: _onText,
                shadows: _shadow,
                fontWeight: FontWeight.w700,
                height: 0.98,
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Icon(icon, size: 28, color: _onText),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          desc,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: _onSub,
            shadows: _shadow,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class NowcastLine extends StatelessWidget {
  final String text;
  final bool isNight;

  const NowcastLine({
    super.key,
    required this.text,
    required this.isNight,
  });

  @override
  Widget build(BuildContext context) {
    final c =
    isNight ? Colors.white.withOpacity(0.82) : Colors.black.withOpacity(0.70);

    return Row(
      children: [
        Icon(Icons.water_drop_rounded, size: 18, color: c),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: c,
              fontWeight: FontWeight.w600,
              shadows: const [
                Shadow(
                  blurRadius: 16,
                  offset: Offset(0, 6),
                  color: Colors.black26,
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}

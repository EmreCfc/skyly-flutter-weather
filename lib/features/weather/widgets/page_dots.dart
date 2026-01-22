import 'package:flutter/material.dart';

class PageDots extends StatelessWidget {
  final int count;
  final int index;
  final bool isNight;

  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.isNight,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();

    final on =
    isNight ? Colors.white.withOpacity(0.80) : Colors.black.withOpacity(0.60);
    final off =
    isNight ? Colors.white.withOpacity(0.30) : Colors.black.withOpacity(0.22);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? on : off,
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

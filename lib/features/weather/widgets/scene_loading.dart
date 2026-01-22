import 'package:flutter/material.dart';
import 'top_controls.dart';

class SceneLoading extends StatelessWidget {
  final String status;
  final VoidCallback onSearch;
  final VoidCallback onRefresh;
  final bool isNight;

  const SceneLoading({
    super.key,
    required this.status,
    required this.onSearch,
    required this.onRefresh,
    required this.isNight,
  });

  @override
  Widget build(BuildContext context) {
    final onText =
    isNight ? Colors.white.withOpacity(0.92) : Colors.black.withOpacity(0.86);
    final onSub =
    isNight ? Colors.white.withOpacity(0.72) : Colors.black.withOpacity(0.60);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TopControls(
          place: 'Skyly',
          timeText: '',
          isNight: isNight,
          onSearch: onSearch,
          onRefresh: onRefresh,
        ),
        const SizedBox(height: 22),
        Text(
          status,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: onText,
            shadows: const [
              Shadow(
                blurRadius: 16,
                offset: Offset(0, 6),
                color: Colors.black26,
              )
            ],
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(onSub),
          ),
        ),
      ],
    );
  }
}

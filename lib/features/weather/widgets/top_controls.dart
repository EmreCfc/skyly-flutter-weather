import 'package:flutter/material.dart';

class TopControls extends StatelessWidget {
  final String place;
  final String timeText;
  final bool isNight;
  final VoidCallback onSearch;
  final VoidCallback onRefresh;
  final bool showFavorite;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const TopControls({
    super.key,
    required this.place,
    required this.timeText,
    required this.isNight,
    required this.onSearch,
    required this.onRefresh,
    this.showFavorite = false,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.92) : Colors.black.withOpacity(0.88);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.70) : Colors.black.withOpacity(0.60);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26)
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onSearch,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _onText,
                      shadows: _shadow,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _onSub,
                      shadows: _shadow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        if (showFavorite && onToggleFavorite != null) ...[
          IconButtonScene(
            icon: isFavorite
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            isNight: isNight,
            onTap: onToggleFavorite!,
            tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
          ),
          const SizedBox(width: 8),
        ],
        IconButtonScene(
          icon: Icons.search_rounded,
          isNight: isNight,
          onTap: onSearch,
          tooltip: 'Search city',
        ),
        const SizedBox(width: 8),
        IconButtonScene(
          icon: Icons.refresh_rounded,
          isNight: isNight,
          onTap: onRefresh,
          tooltip: 'Refresh',
        ),
      ],
    );
  }
}

class IconButtonScene extends StatelessWidget {
  final IconData icon;
  final bool isNight;
  final VoidCallback onTap;
  final String tooltip;

  const IconButtonScene({
    super.key,
    required this.icon,
    required this.isNight,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final c = isNight
        ? Colors.white.withOpacity(0.92)
        : Colors.black.withOpacity(0.82);

    return Semantics(
      button: true,
      label: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: c, size: 22),
        ),
      ),
    );
  }
}

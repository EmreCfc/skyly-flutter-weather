import 'package:flutter/material.dart';

class MetricsRow extends StatelessWidget {
  final bool isNight;
  final String wind;
  final String feels;
  final String humidity;
  final String uv;

  const MetricsRow({
    super.key,
    required this.isNight,
    required this.wind,
    required this.feels,
    required this.humidity,
    required this.uv,
  });

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.92) : Colors.black.withOpacity(0.86);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.70) : Colors.black.withOpacity(0.60);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26)
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.transparent,
                (isNight ? Colors.white : Colors.black).withOpacity(0.10),
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MetricItem(
                title: 'Wind',
                value: wind,
                onText: _onText,
                onSub: _onSub,
                shadow: _shadow,
              ),
            ),
            Expanded(
              child: MetricItem(
                title: 'Feels',
                value: feels,
                onText: _onText,
                onSub: _onSub,
                shadow: _shadow,
              ),
            ),
            Expanded(
              child: MetricItem(
                title: 'Humidity',
                value: humidity,
                onText: _onText,
                onSub: _onSub,
                shadow: _shadow,
              ),
            ),
            Expanded(
              child: MetricItem(
                title: 'UV',
                value: uv,
                onText: _onText,
                onSub: _onSub,
                shadow: _shadow,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MetricItem extends StatelessWidget {
  final String title;
  final String value;
  final Color onText;
  final Color onSub;
  final List<Shadow> shadow;

  const MetricItem({
    super.key,
    required this.title,
    required this.value,
    required this.onText,
    required this.onSub,
    required this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: onSub,
              shadows: shadow,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: onText,
              shadows: shadow,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

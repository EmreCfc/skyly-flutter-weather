import 'package:flutter/material.dart';

class DailyForecastScene extends StatelessWidget {
  final List<DateTime> days;
  final List<double> max;
  final List<double> min;
  final List<int> codes;
  final IconData Function(int) iconFor;
  final bool isNight;

  const DailyForecastScene({
    super.key,
    required this.days,
    required this.max,
    required this.min,
    required this.codes,
    required this.iconFor,
    required this.isNight,
  });

  String _dayName(DateTime d) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[d.weekday - 1];
  }

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.92) : Colors.black.withOpacity(0.86);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.72) : Colors.black.withOpacity(0.60);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26)
  ];

  @override
  Widget build(BuildContext context) {
    final count = days.length.clamp(0, 7);

    return Column(
      children: List.generate(count, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  _dayName(days[i]),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: _onText,
                    shadows: _shadow,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(iconFor(codes[i]), color: _onText, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.transparent,
                        (isNight ? Colors.white : Colors.black)
                            .withOpacity(0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                '${min[i].toStringAsFixed(0)}°',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _onSub,
                  shadows: _shadow,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${max[i].toStringAsFixed(0)}°',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: _onText,
                  shadows: _shadow,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

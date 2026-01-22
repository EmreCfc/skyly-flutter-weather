import 'package:flutter/material.dart';

class HourlyStripScene extends StatelessWidget {
  final DateTime now;
  final List<DateTime> times;
  final List<double> temps;
  final List<int> codes;
  final IconData Function(int) iconFor;
  final bool isNight;

  const HourlyStripScene({
    super.key,
    required this.now,
    required this.times,
    required this.temps,
    required this.codes,
    required this.iconFor,
    required this.isNight,
  });

  String _hh(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:00';

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.92) : Colors.black.withOpacity(0.84);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.70) : Colors.black.withOpacity(0.58);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26)
  ];

  @override
  Widget build(BuildContext context) {
    final nowLocal = now.toLocal();

    int start = 0;
    while (start < times.length &&
        !times[start].toLocal().isAfter(nowLocal)) {
      start++;
    }

    final end = (start + 24).clamp(0, times.length);

    final viewTimes = times.sublist(start, end);
    final viewTemps = temps.sublist(start, end);
    final viewCodes = codes.sublist(start, end);

    return SizedBox(
      height: 112,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemCount: viewTimes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final t = viewTimes[i].toLocal();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _hh(t),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _onSub,
                    shadows: _shadow,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Icon(iconFor(viewCodes[i]), size: 22, color: _onText),
                const SizedBox(height: 10),
                Text(
                  '${viewTemps[i].toStringAsFixed(0)}°',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _onText,
                    shadows: _shadow,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

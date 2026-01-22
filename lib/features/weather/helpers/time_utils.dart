import 'package:skyly/data/weather_service.dart';



bool isNightNow(WeatherData w) {
  final now = w.nowLocal;

  final todayIdx = w.dailyTime.indexWhere(
        (d) => d.year == now.year && d.month == now.month && d.day == now.day,
  );
  final i = todayIdx >= 0 ? todayIdx : 0;

  final sunrise = w.dailySunrise[i];
  final sunset = w.dailySunset[i];

  return now.isAfter(sunset) || now.isBefore(sunrise);
}

double nightProgress(WeatherData w) {
  final now = w.nowLocal;

  final todayIdx = w.dailyTime.indexWhere(
        (d) => d.year == now.year && d.month == now.month && d.day == now.day,
  );
  final i = todayIdx >= 0 ? todayIdx : 0;

  final sunrise = w.dailySunrise[i];
  final sunset = w.dailySunset[i];

  const window = Duration(minutes: 30);

  double smoothstep(double x) => x * x * (3 - 2 * x);

  double tBetween(DateTime a, DateTime b) {
    final total = b.difference(a).inSeconds;
    if (total <= 0) return 1.0;
    final cur = now.difference(a).inSeconds;
    return (cur / total).clamp(0.0, 1.0);
  }

  final srStart = sunrise.subtract(window);
  final srEnd = sunrise.add(window);

  final ssStart = sunset.subtract(window);
  final ssEnd = sunset.add(window);

  final isNightCore = now.isAfter(sunset) || now.isBefore(sunrise);

  if (now.isAfter(srStart) && now.isBefore(srEnd)) {
    final t = smoothstep(tBetween(srStart, srEnd));
    return 1.0 - t;
  }

  if (now.isAfter(ssStart) && now.isBefore(ssEnd)) {
    final t = smoothstep(tBetween(ssStart, ssEnd));
    return t;
  }

  return isNightCore ? 1.0 : 0.0;
}

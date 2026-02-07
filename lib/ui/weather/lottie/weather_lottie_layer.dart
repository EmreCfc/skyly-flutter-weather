import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WeatherLottieLayer extends StatelessWidget {
  final int code;
  final bool isNight;
  final bool enabled;

  const WeatherLottieLayer({
    super.key,
    required this.code,
    required this.isNight,
    required this.enabled,
  });

  /// Ana hava durumunu belirler (TEK DURUM)
  _WeatherKind _resolveKind() {
    // 🌫️ Fog
    if (code == 45 || code == 48) {
      return _WeatherKind.fog;
    }

    // ☀️ Clear
    if (code == 0) {
      return _WeatherKind.clear;
    }

    // ⛅ Partly cloudy
    if (code == 1 || code == 2) {
      return _WeatherKind.partlyCloudy;
    }

    // ☁️ Overcast
    if (code == 3) {
      return _WeatherKind.cloudy;
    }

    // 🌧️ Rain
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return _WeatherKind.rain;
    }

    // ❄️ Snow
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return _WeatherKind.snow;
    }

    // ⚡ Thunder / hail
    if (code == 95 || code == 96 || code == 99) {
      return _WeatherKind.thunder;
    }

    return _WeatherKind.none;
  }

  String? _assetForKind(_WeatherKind kind) {
    switch (kind) {
      case _WeatherKind.clear:
        return isNight
            ? 'assets/lottie/clear_night.json'
            : 'assets/lottie/clear_day.json';

      case _WeatherKind.partlyCloudy:
        return isNight
            ? 'assets/lottie/partly_cloudy_night.json'
            : 'assets/lottie/partly_cloudy_day.json';

      case _WeatherKind.cloudy:
        return 'assets/lottie/clouds.json';

      case _WeatherKind.fog:
        return 'assets/lottie/fog.json';

      case _WeatherKind.rain:
        return 'assets/lottie/rain.json';

      case _WeatherKind.snow:
        return 'assets/lottie/snowfall.json';

      case _WeatherKind.thunder:
        return 'assets/lottie/thunder.json';

      case _WeatherKind.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();

    final kind = _resolveKind();
    final asset = _assetForKind(kind);
    if (asset == null) return const SizedBox.shrink();

    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    final celestialSize = media.size.shortestSide * 0.48;

    final isTopRightAnchored =
        kind == _WeatherKind.clear ||
            kind == _WeatherKind.partlyCloudy ||
            kind == _WeatherKind.fog;

    // 📍 Sağ üst: clear / partly / fog
    if (isTopRightAnchored) {
      return Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(top: topInset + 12, right: 12),
          child: SizedBox(
            width: celestialSize,
            height: celestialSize,
            child: IgnorePointer(
              child: Lottie.asset(
                asset,
                fit: BoxFit.contain,
                repeat: true,
                animate: TickerMode.of(context),
              ),
            ),
          ),
        ),
      );
    }

    // 🌧️❄️⚡☁️ Full background
    return SizedBox.expand(
      child: IgnorePointer(
        child: Lottie.asset(
          asset,
          fit: BoxFit.cover,
          repeat: true,
          animate: TickerMode.of(context),
        ),
      ),
    );
  }
}

enum _WeatherKind {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  rain,
  snow,
  thunder,
  none,
}

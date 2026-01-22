import 'package:flutter/material.dart';

String weatherGroup(int code) {
  // ☀️ Clear sky
  if (code == 0) return 'clear';

  // ⛅ Mainly clear / Partly cloudy
  if (code == 1 || code == 2) return 'partly_cloudy';

  // ☁️ Overcast
  if (code == 3) return 'cloudy';

  // 🌫️ Fog
  if (code == 45 || code == 48) return 'fog';

  // 🌧️ Rain / drizzle
  if (code >= 51 && code <= 67) return 'rain';

  // ❄️ Snow
  if (code >= 71 && code <= 77) return 'snow';

  // ⚡ Thunderstorm / hail
  if (code >= 95) return 'storm';

  // Fallback
  return 'cloudy';
}

List<Color> weatherBackgroundColors({
  required String group,
  required bool night,
}) {
  if (night) {
    return const [
      Color(0xFF070B1A),
      Color(0xFF1B2342),
    ];
  }

  return const [
    Color(0xFFEAF2FF),
    Color(0xFF7AA7FF),
  ];
}

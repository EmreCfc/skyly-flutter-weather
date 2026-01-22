import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/retry.dart';
import 'dart:math';

class WeatherData {
  final int utcOffsetSeconds;

  final int code;
  final double temp;
  final double feelsLike;
  final double humidity;
  final double uvIndex;
  final double wind;

  final List<DateTime> hourlyTime;
  final List<double> hourlyTemp;
  final List<int> hourlyCode;

  final List<DateTime> dailyTime;
  final List<double> dailyMax;
  final List<double> dailyMin;
  final List<int> dailyCode;
  final List<DateTime> dailySunrise;
  final List<DateTime> dailySunset;

  final List<double> hourlyPrecipMm;
  final List<double> hourlyPrecipProb;

  WeatherData({
    required this.utcOffsetSeconds,
    required this.code,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.uvIndex,
    required this.wind,
    required this.hourlyTime,
    required this.hourlyTemp,
    required this.hourlyCode,
    required this.dailyTime,
    required this.dailyMax,
    required this.dailyMin,
    required this.dailyCode,
    required this.dailySunrise,
    required this.dailySunset,
    required this.hourlyPrecipMm,
    required this.hourlyPrecipProb,

  });

  DateTime get nowLocal =>
      DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));

  PrecipNowcast? nextPrecipEvent({
    double probThreshold = 35,
    double mmThreshold = 0.1,
    int maxLookAheadHours = 24,
  }) {
    final n = min(
      hourlyTime.length,
      min(hourlyPrecipMm.length, hourlyPrecipProb.length),
    );
    if (n == 0) return null;

    final now = nowLocal;

    int startIdx = -1;
    for (int i = 0; i < n; i++) {
      if (hourlyTime[i].isAfter(now) || hourlyTime[i].isAtSameMomentAs(now)) {
        startIdx = i;
        break;
      }
    }
    if (startIdx == -1) return null;

    final endIdxLimit = min(n, startIdx + maxLookAheadHours);

    int first = -1;
    for (int i = startIdx; i < endIdxLimit; i++) {
      final p = hourlyPrecipProb[i];
      final mm = hourlyPrecipMm[i];
      if (p >= probThreshold && mm >= mmThreshold) {
        first = i;
        break;
      }
    }
    if (first == -1) return null;

    int last = first;
    double peakMm = hourlyPrecipMm[first];
    for (int i = first + 1; i < endIdxLimit; i++) {
      final p = hourlyPrecipProb[i];
      final mm = hourlyPrecipMm[i];
      if (p >= probThreshold && mm >= mmThreshold) {
        last = i;
        peakMm = max(peakMm, mm);
      } else {
        break;
      }
    }

    final start = hourlyTime[first];
    final minutes = start
        .difference(now)
        .inMinutes;
    final durationHours = (last - first + 1);

    final intensity = peakMm < 1.0
        ? 'Light'
        : (peakMm < 3.0 ? 'Moderate' : 'Heavy');

    return PrecipNowcast(
      startsInMinutes: max(0, minutes),
      durationHours: durationHours,
      intensity: intensity,
    );
  }


  static List<double> _doubles(List<dynamic> xs) =>
      xs.map((e) => (e as num).toDouble()).toList();

  static List<int> _ints(List<dynamic> xs) =>
      xs.map((e) => (e as num).toInt()).toList();

  static List<DateTime> _timesLocal(List<dynamic> xs, int offsetSeconds) {
    final off = Duration(seconds: offsetSeconds);
    return xs.map((e) {
      final sec = (e as num).toInt();
      return DateTime.fromMillisecondsSinceEpoch(sec * 1000, isUtc: true).add(off);
    }).toList();
  }

  factory WeatherData.fromJson(Map<String, dynamic> jsonMap) {
    final offset = (jsonMap['utc_offset_seconds'] as num?)?.toInt() ?? 0;

    final current = (jsonMap['current'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final hourly = (jsonMap['hourly'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final daily  = (jsonMap['daily']  as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};

    return WeatherData(
      utcOffsetSeconds: offset,

      code: (current['weather_code'] as num?)?.toInt() ?? 0,
      temp: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (current['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      humidity: (current['relative_humidity_2m'] as num?)?.toDouble() ?? 0.0,
      uvIndex: (current['uv_index'] as num?)?.toDouble() ?? 0.0,
      wind: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,

      hourlyTime: _timesLocal((hourly['time'] as List?) ?? const [], offset),
      hourlyTemp: _doubles((hourly['temperature_2m'] as List?) ?? const []),
      hourlyCode: _ints((hourly['weather_code'] as List?) ?? const []),

      dailyTime: _timesLocal((daily['time'] as List?) ?? const [], offset),
      dailyMax: _doubles((daily['temperature_2m_max'] as List?) ?? const []),
      dailyMin: _doubles((daily['temperature_2m_min'] as List?) ?? const []),
      dailyCode: _ints((daily['weather_code'] as List?) ?? const []),
      dailySunrise: _timesLocal((daily['sunrise'] as List?) ?? const [], offset),
      dailySunset: _timesLocal((daily['sunset'] as List?) ?? const [], offset),

      hourlyPrecipMm: _doubles((hourly['precipitation'] as List?) ?? const []),
      hourlyPrecipProb: _doubles((hourly['precipitation_probability'] as List?) ?? const []),
    );
  }
}

class PrecipNowcast {
  final int startsInMinutes;
  final int durationHours;
  final String intensity;

  PrecipNowcast({
    required this.startsInMinutes,
    required this.durationHours,
    required this.intensity,
  });

  String toText() {
    final m = startsInMinutes;
    final when = m <= 0 ? 'starting now' : 'starts in $m min';
    final dur = durationHours <= 1 ? 'for ~1h' : 'for ~$durationHours h';
    return '$intensity rain $when, $dur';
  }
}


class WeatherService {
  WeatherService({http.Client? client})
      : _client = RetryClient(client ?? http.Client(), retries: 3);

  final RetryClient _client;

  void dispose() => _client.close();

  Future<String> fetchRaw({required double lat, required double lon}) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': '$lat',
        'longitude': '$lon',
        'current':
        'temperature_2m,apparent_temperature,relative_humidity_2m,uv_index,weather_code,wind_speed_10m',
        'hourly': 'temperature_2m,weather_code,precipitation,precipitation_probability',
        'daily':
        'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset',
        'timezone': 'auto',
        'timeformat': 'unixtime',
      },
    );

    final res = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception('Weather request failed (${res.statusCode})');
    }

    return res.body;
  }

  Future<WeatherData> fetch({required double lat, required double lon}) async {
    final raw = await fetchRaw(lat: lat, lon: lon);
    final jsonMap = json.decode(raw) as Map<String, dynamic>;
    return WeatherData.fromJson(jsonMap);
  }
}


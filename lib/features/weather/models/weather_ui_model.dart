class WeatherUiModel {
  final double temp;
  final double feelsLike;
  final double wind;
  final int humidity;
  final double uvIndex;
  final int code;

  final List<DateTime> hourlyTime;
  final List<double> hourlyTemp;
  final List<int> hourlyCode;

  final List<DateTime> dailyTime;
  final List<double> dailyMax;
  final List<double> dailyMin;
  final List<int> dailyCode;

  WeatherUiModel({
    required this.temp,
    required this.feelsLike,
    required this.wind,
    required this.humidity,
    required this.uvIndex,
    required this.code,
    required this.hourlyTime,
    required this.hourlyTemp,
    required this.hourlyCode,
    required this.dailyTime,
    required this.dailyMax,
    required this.dailyMin,
    required this.dailyCode,
  });
}

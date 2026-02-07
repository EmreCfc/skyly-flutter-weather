import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skyly/ui/weather_background.dart';
import '../features/weather/helpers/weather_utils.dart';
import '../features/weather/helpers/time_utils.dart';
import '../data/geocoding_service.dart';
import '../data/weather_service.dart';
import '../main.dart';
import '../features/weather/widgets/top_controls.dart';
import '../features/weather/widgets/hero_scene.dart';
import '../features/weather/widgets/metrics_row.dart';
import '../features/weather/widgets/page_dots.dart';
import '../features/weather/widgets/nowcast_line.dart';
import '../features/weather/widgets/hourly_strip_scene.dart';
import '../features/weather/widgets/daily_forecast_scene.dart';
import '../features/weather/widgets/scene_loading.dart';
import '../features/search/premium_search_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  Timer? _clockTimer;
  DateTime _nowTick = DateTime.now();

  final _service = WeatherService();
  final _geo = GeocodingService();
  bool _tickersEnabled = true;

  // -------- Favorites + Swipe --------
  static const String _favsKey = 'skyly_favs_v1';
  final PageController _pageC = PageController();
  int _pageIndex = 0;
  List<CityResult> _favs = [];

  List<CityResult> _recents = [];
  static const String _recentsKey = 'skyly_recents_v1';

  static const String _cacheKeyWeatherJson = 'skyly_last_weather_json_v1';
  static const String _cacheKeyPlace = 'skyly_last_place_v1';
  static const String _cacheKeyLat = 'skyly_last_lat_v1';
  static const String _cacheKeyLon = 'skyly_last_lon_v1';
  static const String _cacheKeySavedAt = 'skyly_last_saved_at_v1';

  String _place = 'Your location';
  double? _manualLat;
  double? _manualLon;

  WeatherData? _data;
  WeatherData? _lastGoodData;
  String _status = 'Loading...';
  bool _isNight = false;

  bool _isFirstLoad = true;
  bool _isUpdating = false;
  bool _hasCacheAtBoot = false;

  late final Future<SharedPreferences> _prefsF = SharedPreferences.getInstance();
  bool _loadingInFlight = false;

  void _startMinuteAlignedClock() {
    _clockTimer?.cancel();

    void tick() {
      if (!mounted) return;
      setState(() => _nowTick = DateTime.now());

      final now = DateTime.now();
      final nextMinute =
      DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
      _clockTimer = Timer(nextMinute.difference(now), tick);
    }

    tick();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        _loadRecents(),
        _loadFavs(),
        _restoreWeatherCache(),
      ]);


      if (_hasCacheAtBoot) {
        await Future<void>.delayed(const Duration(seconds: 4));
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 450));
      }
      await _load();
    });

    _startMinuteAlignedClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final enabled = state == AppLifecycleState.resumed;
    if (_tickersEnabled == enabled) return;
    setState(() => _tickersEnabled = enabled);
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pageC.dispose();
    _service.dispose();
    _geo.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // -------- Weather helpers --------

  Color _onSceneText(bool isNight) =>
      isNight ? Colors.white.withOpacity(0.96) : Colors.black.withOpacity(0.92);

  Color _onSceneSubText(bool isNight) =>
      isNight ? Colors.white.withOpacity(0.78) : Colors.black.withOpacity(0.62);

  List<Shadow> get _softTextShadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26),
  ];

  // -------- Simple Weather Cache --------

  Future<void> _saveWeatherCache(
      String rawJson, {
        required double lat,
        required double lon,
      }) async {
    final prefs = await _prefsF;
    await prefs.setString(_cacheKeyWeatherJson, rawJson);
    await prefs.setString(_cacheKeyPlace, _place);
    await prefs.setDouble(_cacheKeyLat, lat);
    await prefs.setDouble(_cacheKeyLon, lon);
    await prefs.setInt(
      _cacheKeySavedAt,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> _restoreWeatherCache() async {
    final prefs = await _prefsF;
    final raw = prefs.getString(_cacheKeyWeatherJson);
    if (raw == null || raw.isEmpty) return;

    try {
      final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
      final w = WeatherData.fromJson(jsonMap);

      final night = isNightNow(w);
      themeModeNotifier.value = night ? ThemeMode.dark : ThemeMode.light;

      if (!mounted) return;
      _hasCacheAtBoot = true;

      setState(() {
        _data = w;
        _lastGoodData = w;
        _isNight = night;
        _status = 'OK (cached)';
        _isFirstLoad = false;
      });
    } catch (_) {
      await prefs.remove(_cacheKeyWeatherJson);
    }
  }

  // -------- Load & Location --------

  Future<void> _load() async {
    if (_loadingInFlight) return;
    _loadingInFlight = true;

    try {
      if (!mounted) return;
      setState(() {
        _isUpdating = true;
        _status = (_manualLat != null && _manualLon != null)
            ? 'Fetching weather...'
            : 'Getting location...';
      });

      double lat;
      double lon;

      if (_manualLat != null && _manualLon != null) {
        lat = _manualLat!;
        lon = _manualLon!;
      } else {
        final pos = await _getPosition();
        lat = pos.latitude;
        lon = pos.longitude;
      }

      final raw = await _service.fetchRaw(lat: lat, lon: lon);
      final w = WeatherData.fromJson(jsonDecode(raw) as Map<String, dynamic>);

      await _saveWeatherCache(raw, lat: lat, lon: lon);

      final night = isNightNow(w);
      themeModeNotifier.value = night ? ThemeMode.dark : ThemeMode.light;

      if (!mounted) return;
      setState(() {
        _isNight = night;
        _data = w;
        _lastGoodData = w;
        _status = 'OK';
        _isUpdating = false;
        _isFirstLoad = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Error: $e';
        _isUpdating = false;
      });
    } finally {
      _loadingInFlight = false;
    }
  }

  Future<Position> _getPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) throw Exception('Location services are disabled');

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }
    if (perm == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied');
    }

    final last = await Geolocator.getLastKnownPosition();
    if (last != null) return last;

    await Future<void>.delayed(const Duration(milliseconds: 600));

    return Geolocator.getCurrentPosition(
      locationSettings:  AndroidSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 12),
      ),
    );
  }

  // -------- City Search / Recents --------

  Future<void> _openCitySearch() async {
    final controller = TextEditingController();

    if (mounted) setState(() => _tickersEnabled = false);

    try {
      await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: PremiumSearchSheet(
              controller: controller,
              search: _geo.search,
              recents: _recents,
              onPick: (c) async {
                Navigator.pop(ctx);
                await _saveRecent(c);
                setState(() {
                  _pageIndex = 0;
                  _pageC.jumpToPage(0);
                  _place = '${c.name}, ${c.country}';
                  _manualLat = c.lat;
                  _manualLon = c.lon;
                  _isUpdating = true;
                  _status = 'Fetching weather...';
                });
                _load();
              },
              onGpsTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _pageIndex = 0;
                  _pageC.jumpToPage(0);
                  _place = 'Your location';
                  _manualLat = null;
                  _manualLon = null;
                  _isUpdating = true;
                  _status = 'Getting location...';
                });
                _load();
              },
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _tickersEnabled = true);
    }
  }

  Future<void> _loadRecents() async {
    final prefs = await _prefsF;
    final raw = prefs.getString(_recentsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map((m) => CityResult.fromJson(m))
          .toList();

      if (!mounted) return;
      setState(() => _recents = list);
    } catch (_) {
      await prefs.remove(_recentsKey);
    }
  }

  Future<void> _saveRecent(CityResult c) async {
    final updated = <CityResult>[
      c,
      ..._recents.where((x) => !(x.lat == c.lat && x.lon == c.lon)),
    ];

    final trimmed = updated.take(8).toList();
    setState(() => _recents = trimmed);

    final prefs = await _prefsF;
    final raw = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await prefs.setString(_recentsKey, raw);
  }

  // -------- Favorites (persistent) --------

  bool _isFavorite(CityResult c) {
    return _favs.any((x) => x.lat == c.lat && x.lon == c.lon);
  }

  Future<void> _loadFavs() async {
    final prefs = await _prefsF;
    final raw = prefs.getString(_favsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map((m) => CityResult.fromJson(m))
          .toList();
      if (!mounted) return;
      setState(() => _favs = list);
    } catch (_) {
      await prefs.remove(_favsKey);
    }
  }

  Future<void> _saveFavs() async {
    final prefs = await _prefsF;
    final raw = jsonEncode(_favs.map((e) => e.toJson()).toList());
    await prefs.setString(_favsKey, raw);
  }

  Future<void> _toggleFavoriteCurrent() async {
    if (_manualLat == null || _manualLon == null) return;

    final parts = _place.split(',').map((e) => e.trim()).toList();
    final name = parts.isNotEmpty ? parts.first : _place;
    final country = parts.length > 1 ? parts.last : '';

    final c = CityResult(
      name: name,
      country: country,
      lat: _manualLat!,
      lon: _manualLon!,
    );

    final exists = _isFavorite(c);
    setState(() {
      if (exists) {
        _favs.removeWhere((x) => x.lat == c.lat && x.lon == c.lon);

        final maxIndex = _favs.length;
        if (_pageIndex > maxIndex) {
          _pageIndex = maxIndex;
          _pageC.jumpToPage(_pageIndex);
        }
      } else {
        _favs.insert(0, c);
        if (_favs.length > 3) _favs = _favs.take(3).toList();
      }
    });

    await _saveFavs();
  }

  Future<void> _jumpToPage(int newIndex) async {
    if (newIndex == _pageIndex) return;

    setState(() => _pageIndex = newIndex);

    if (newIndex == 0) {
      setState(() {
        _place = 'Your location';
        _manualLat = null;
        _manualLon = null;
        _isUpdating = true;
        _status = 'Getting location...';
      });
      await _load();
      return;
    }

    final favIdx = newIndex - 1;
    if (favIdx < 0 || favIdx >= _favs.length) return;
    final c = _favs[favIdx];

    setState(() {
      _place = '${c.name}, ${c.country}';
      _manualLat = c.lat;
      _manualLon = c.lon;
      _isUpdating = true;
      _status = 'Fetching weather...';
    });

    await _load();
  }

  // -------- UI --------

  @override
  Widget build(BuildContext context) {
    final data = _data ?? _lastGoodData;

    final baseUtc = _nowTick.toUtc();
    final shownNow = (data == null)
        ? _nowTick
        : baseUtc.add(Duration(seconds: data.utcOffsetSeconds));

    final nowText = DateFormat('EEE, d MMM • HH:mm').format(shownNow);

    final isNight = data == null ? false : _isNight;
    final onText = _onSceneText(isNight);
    final onSub = _onSceneSubText(isNight);

    final canFavorite = (_manualLat != null && _manualLon != null);
    final parts = _place.split(',').map((e) => e.trim()).toList();
    final name = parts.isNotEmpty ? parts.first : _place;
    final country = parts.length > 1 ? parts.last : '';

    final isFav = canFavorite
        ? _isFavorite(CityResult(
      name: name,
      country: country,
      lat: _manualLat!,
      lon: _manualLon!,
    ))
        : false;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: TickerMode(
                enabled: _tickersEnabled,
                child: WeatherBackground(
                  enabled: _tickersEnabled,
                  code: data?.code ?? 0,
                  isNight: isNight,
                  nightProgress: data == null
                      ? (isNight ? 1.0 : 0.0)
                      : nightProgress(data),
                  sunrise: (data?.dailySunrise.isNotEmpty == true)
                      ? data!.dailySunrise.first
                      : null,
                  sunset: (data?.dailySunset.isNotEmpty == true)
                      ? data!.dailySunset.first
                      : null,
                  windSpeed: data?.wind ?? 0,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: PageView.builder(
                controller: _pageC,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => _jumpToPage(i),
                itemCount: 1 + _favs.length,
                itemBuilder: (ctx, page) {
                  final d = data;
                  if (d == null && _isFirstLoad) {
                    return SceneLoading(
                      status: _status,
                      onSearch: _openCitySearch,
                      onRefresh: _load,
                      isNight: isNight,
                    );
                  }

                  if (d == null) return const SizedBox.shrink();

                  final nowcastText = d.nextPrecipEvent()?.toText();

                  return CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      SliverToBoxAdapter(
                        child: TopControls(
                          place: _place,
                          timeText: nowText,
                          isNight: isNight,
                          onSearch: _openCitySearch,
                          onRefresh: _load,
                          showFavorite: canFavorite,
                          isFavorite: isFav,
                          onToggleFavorite: _toggleFavoriteCurrent,
                        ),
                      ),
                      if (_isUpdating) ...[
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                        SliverToBoxAdapter(
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child:
                                CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Updating…',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                  color: onSub,
                                  shadows: _softTextShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: PageDots(
                            count: 1 + _favs.length,
                            index: _pageIndex.clamp(0, _favs.length),
                            isNight: isNight,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 42)),
                      SliverToBoxAdapter(
                        child: HeroScene(
                          place: _place,
                          temp: d.temp,
                          desc: weatherDesc(d.code),
                          icon: weatherIcon(d.code),
                          isNight: isNight,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 18)),
                      SliverToBoxAdapter(
                        child: MetricsRow(
                          isNight: isNight,
                          wind: '${d.wind.toStringAsFixed(1)} m/s',
                          feels: '${d.feelsLike.toStringAsFixed(0)}°',
                          humidity: '${d.humidity.toStringAsFixed(0)}%',
                          uv:
                          '${d.uvIndex.toStringAsFixed(1)} (${uvLabel(d.uvIndex)})',
                        ),
                      ),
                      if (nowcastText != null) ...[
                        const SliverToBoxAdapter(child: SizedBox(height: 12)),
                        SliverToBoxAdapter(
                          child: NowcastLine(
                            text: nowcastText,
                            isNight: isNight,
                          ),
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 22)),
                      SliverToBoxAdapter(
                        child: Text(
                          'Next 24 hours',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            color: onText,
                            shadows: _softTextShadow,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 10)),
                      SliverToBoxAdapter(
                        child: HourlyStripScene(
                          now: shownNow,
                          times: d.hourlyTime,
                          temps: d.hourlyTemp,
                          codes: d.hourlyCode,
                          iconFor: weatherIcon,
                          isNight: isNight,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 22)),
                      SliverToBoxAdapter(
                        child: Text(
                          '7-day forecast',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            color: onText,
                            shadows: _softTextShadow,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 10)),
                      SliverToBoxAdapter(
                        child: DailyForecastScene(
                          days: d.dailyTime,
                          max: d.dailyMax,
                          min: d.dailyMin,
                          codes: d.dailyCode,
                          iconFor: weatherIcon,
                          isNight: isNight,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 18)),
                      SliverToBoxAdapter(
                        child: Center(
                          child: Text(
                            'Data by Open-Meteo',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                              color: onSub,
                              shadows: _softTextShadow,
                            ),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 18)),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

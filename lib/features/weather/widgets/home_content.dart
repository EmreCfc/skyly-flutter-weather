import 'package:flutter/material.dart';
import '../helpers/weather_utils.dart';
import '../models/weather_ui_model.dart';
import 'top_controls.dart';
import 'hero_scene.dart';
import 'metrics_row.dart';
import 'page_dots.dart';
import 'hourly_strip_scene.dart';
import 'daily_forecast_scene.dart';

class HomeContent extends StatelessWidget {
  final WeatherUiModel ui;

  final String place;
  final String nowText;

  final bool isNight;
  final bool isUpdating;

  final bool canFavorite;
  final bool isFavorite;

  final int pageCount;
  final int pageIndex;

  final VoidCallback onSearch;
  final VoidCallback onRefresh;
  final VoidCallback onToggleFavorite;

  const HomeContent({
    super.key,
    required this.ui,
    required this.place,
    required this.nowText,
    required this.isNight,
    required this.isUpdating,
    required this.canFavorite,
    required this.isFavorite,
    required this.pageCount,
    required this.pageIndex,
    required this.onSearch,
    required this.onRefresh,
    required this.onToggleFavorite,
  });

  Color get _onText =>
      isNight ? Colors.white.withOpacity(0.96) : Colors.black.withOpacity(0.92);

  Color get _onSub =>
      isNight ? Colors.white.withOpacity(0.70) : Colors.black.withOpacity(0.60);

  List<Shadow> get _shadow => const [
    Shadow(blurRadius: 16, offset: Offset(0, 6), color: Colors.black26),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // ── TOP CONTROLS ──────────────────────────────
        SliverToBoxAdapter(
          child: TopControls(
            place: place,
            timeText: nowText,
            isNight: isNight,
            onSearch: onSearch,
            onRefresh: onRefresh,
            showFavorite: canFavorite,
            isFavorite: isFavorite,
            onToggleFavorite: onToggleFavorite,
          ),
        ),

        // ── UPDATING INDICATOR ────────────────────────
        if (isUpdating) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverToBoxAdapter(
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  'Updating…',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: _onSub, shadows: _shadow),
                ),
              ],
            ),
          ),
        ],

        // ── PAGE DOTS ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: PageDots(
              count: pageCount,
              index: pageIndex.clamp(0, pageCount - 1),
              isNight: isNight,
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 42)),

        // ── HERO ──────────────────────────────────────
        SliverToBoxAdapter(
          child: HeroScene(
            place: place,
            temp: ui.temp,
            desc: weatherDesc(ui.code),
            icon: weatherIcon(ui.code),
            isNight: isNight,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 18)),

        // ── METRICS ───────────────────────────────────
        SliverToBoxAdapter(
          child: MetricsRow(
            isNight: isNight,
            wind: '${ui.wind.toStringAsFixed(1)} m/s',
            feels: '${ui.feelsLike.toStringAsFixed(0)}°',
            humidity: '${ui.humidity.toStringAsFixed(0)}%',
            uv:
            '${ui.uvIndex.toStringAsFixed(1)} (${uvLabel(ui.uvIndex)})',
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 22)),

        // ── NEXT 24 HOURS ─────────────────────────────
        SliverToBoxAdapter(
          child: Text(
            'Next 24 hours',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: _onText,
              shadows: _shadow,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverToBoxAdapter(
          child: HourlyStripScene(
            now: DateTime.now(),
            times: ui.hourlyTime,
            temps: ui.hourlyTemp,
            codes: ui.hourlyCode,
            iconFor: weatherIcon,
            isNight: isNight,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 22)),

        // ── 7 DAY FORECAST ────────────────────────────
        SliverToBoxAdapter(
          child: Text(
            '7-day forecast',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: _onText,
              shadows: _shadow,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverToBoxAdapter(
          child: DailyForecastScene(
            days: ui.dailyTime,
            max: ui.dailyMax,
            min: ui.dailyMin,
            codes: ui.dailyCode,
            iconFor: weatherIcon,
            isNight: isNight,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 18)),

        // ── FOOTER ────────────────────────────────────
        SliverToBoxAdapter(
          child: Center(
            child: Text(
              'Data by Open-Meteo',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: _onSub, shadows: _shadow),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
      ],
    );
  }
}

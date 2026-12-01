import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_colors.dart';
import '../widgets/app_widgets.dart';

class WeatherDetailsScreen extends StatefulWidget {
  const WeatherDetailsScreen({super.key});

  @override
  State<WeatherDetailsScreen> createState() => _WeatherDetailsScreenState();
}

class _WeatherDetailsScreenState extends State<WeatherDetailsScreen> {
  static const Color accentBlue = Color(0xFF68DDF5);
  static const Color sunnyYellow = Color(0xFFFFD05B);

  final WeatherService _weatherService = WeatherService();
  List<Map<String, dynamic>> _hourly = [];
  bool _loadingForecast = true;
  String? _forecastError;
  bool _loaded = false;
  String? _sunrise;
  String? _sunset;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final current = args?['weatherModel'] as WeatherModel?;
    final latitude = (args?['latitude'] as num?)?.toDouble() ?? 22.3039;
    final longitude = (args?['longitude'] as num?)?.toDouble() ?? 70.8022;
    final temperatureUnit =
        args?['temperatureUnit'] as String? ??
        current?.temperatureUnit ??
        'celsius';
    final windSpeedUnit =
        args?['windSpeedUnit'] as String? ?? current?.windSpeedUnit ?? 'km/h';
    try {
      final response = await _weatherService.getForecast(
        latitude: latitude,
        longitude: longitude,
        temperatureUnit: temperatureUnit,
        windSpeedUnit: windSpeedUnit,
      );
      final hourly = response['hourly'] as Map<String, dynamic>?;
      final daily = response['daily'] as Map<String, dynamic>?;
      final sunriseList = (daily?['sunrise'] as List?)?.cast<String>() ?? [];
      final sunsetList = (daily?['sunset'] as List?)?.cast<String>() ?? [];
      final times = (hourly?['time'] as List?)?.cast<String>() ?? [];
      final temps = (hourly?['temperature_2m'] as List?) ?? [];
      final codes = (hourly?['weather_code'] as List?) ?? [];
      final match = times.indexWhere(
        (time) => DateTime.tryParse(time)?.isAfter(DateTime.now()) ?? false,
      );
      final first = match < 0 ? 0 : match;
      final items = <Map<String, dynamic>>[];
      for (
        var i = first;
        i < times.length && i < first + 5 && i < temps.length;
        i++
      ) {
        final date = DateTime.tryParse(times[i]);
        items.add({
          'time': i == first
              ? 'Now'
              : date == null
              ? ''
              : _formatTime(date),
          'temperature':
              '${(temps[i] as num).round()}${temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
          'condition': WeatherService.conditionForCode(
            (i < codes.length ? codes[i] as num? : null)?.toInt() ?? -1,
          ),
        });
      }
      if (mounted) {
        setState(() {
          _hourly = items;
          _sunrise = sunriseList.isEmpty
              ? null
              : _formatClock(sunriseList.first);
          _sunset = sunsetList.isEmpty ? null : _formatClock(sunsetList.first);
          _loadingForecast = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingForecast = false;
          _forecastError = 'Hourly forecast unavailable.';
        });
      }
    }
  }

  String _formatClock(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? 'Unavailable' : _formatTime(date);
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    return '$hour:${date.minute.toString().padLeft(2, '0')} ${date.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final selectedCity =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final weather = selectedCity?['weatherModel'] as WeatherModel?;
    final cityName = selectedCity?['name'] as String? ?? 'Rajkot';
    final country = selectedCity?['country'] as String? ?? 'India';
    return Scaffold(
      backgroundColor: AppColors.deepBlue,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: cityName,
              onBack: () {
                Navigator.pop(context);
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date and location
                    Text(
                      '${cityName.toUpperCase()}, ${country.toUpperCase()}',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Today, ${MaterialLocalizations.of(context).formatMediumDate(DateTime.now())}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Main weather display
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF243E9A),
                            Color(0xFF17296F),
                            Color(0xFF111D59),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.cloud_queue_rounded,
                            size: 88,
                            color: sunnyYellow,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            weather == null
                                ? '—°'
                                : '${weather.temperature.round()}${weather.temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 70,
                              height: 1.1,
                              fontWeight: FontWeight.w300,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            weather?.condition ?? 'Weather data not selected',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            weather == null || !weather.feelsLike.isFinite
                                ? 'Feels like —'
                                : 'Feels like ${weather.feelsLike.round()}${weather.temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_upward_rounded,
                                color: sunnyYellow,
                                size: 18,
                              ),
                              Text(
                                ' ${weather?.high.isFinite == true ? weather!.high.round() : '—'}${weather?.temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(width: 18),
                              Icon(
                                Icons.arrow_downward_rounded,
                                color: accentBlue,
                                size: 18,
                              ),
                              Text(
                                ' ${weather?.low.isFinite == true ? weather!.low.round() : '—'}${weather?.temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Weather highlights
                    const Text(
                      'Weather Highlights',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 13),

                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _HighlightCard(
                          icon: Icons.water_drop_outlined,
                          title: 'Humidity',
                          value: weather == null ? '—' : '${weather.humidity}%',
                          subtitle: 'Moderate',
                        ),
                        _HighlightCard(
                          icon: Icons.air_rounded,
                          title: 'Wind Speed',
                          value: weather == null
                              ? '—'
                              : '${weather.windSpeed.round()} ${weather.windSpeedUnit}',
                          subtitle: 'Light breeze',
                        ),
                        _HighlightCard(
                          icon: Icons.speed_rounded,
                          title: 'Pressure',
                          value: weather?.pressure.isFinite == true
                              ? '${weather!.pressure.round()} hPa'
                              : '—',
                          subtitle: 'Current pressure',
                        ),
                        _HighlightCard(
                          icon: Icons.visibility_outlined,
                          title: 'Visibility',
                          value: weather == null || !weather.visibility.isFinite
                              ? '—'
                              : '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                          subtitle: 'Good',
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Hourly forecast heading
                    const Text(
                      '24-Hour Forecast',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 13),

                    if (_loadingForecast)
                      const SizedBox(
                        height: 80,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_hourly.isEmpty)
                      Text(
                        _forecastError ?? 'Hourly forecast not available.',
                        style: const TextStyle(color: Colors.white70),
                      )
                    else
                      SizedBox(
                        height: 132,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (var i = 0; i < _hourly.length; i++)
                              _HourlyCard(
                                time: _hourly[i]['time'] as String,
                                icon:
                                    (_hourly[i]['condition'] as String)
                                        .toLowerCase()
                                        .contains('clear')
                                    ? Icons.wb_sunny_rounded
                                    : Icons.cloud_queue_rounded,
                                temperature:
                                    _hourly[i]['temperature'] as String,
                                selected: i == 0,
                              ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 25),

                    // Sunrise and sunset
                    const Text(
                      'Sunrise & Sunset',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 13),

                    Row(
                      children: [
                        Expanded(
                          child: _SunCard(
                            icon: Icons.wb_twilight_rounded,
                            title: 'Sunrise',
                            time: _sunrise ?? 'Unavailable',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SunCard(
                            icon: Icons.wb_sunny_outlined,
                            title: 'Sunset',
                            time: _sunset ?? 'Unavailable',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            const BottomNav(selected: 'Home'),
          ],
        ),
      ),
    );
  }
}

// Weather highlight card
class _HighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  const _HighlightCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF68DDF5), size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// Hourly forecast card
class _HourlyCard extends StatelessWidget {
  final String time;
  final IconData icon;
  final String temperature;
  final bool selected;

  const _HourlyCard({
    required this.time,
    required this.icon,
    required this.temperature,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF3155B7) : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected
              ? const Color(0xFF68DDF5)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            time,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Icon(icon, color: const Color(0xFFFFD05B), size: 27),
          Text(
            temperature,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Sunrise and sunset cards
class _SunCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String time;

  const _SunCard({required this.icon, required this.title, required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD05B), size: 27),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

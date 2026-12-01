import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../models/user_preferences_model.dart';
import '../services/preferences_service.dart';
import '../services/supabase_service.dart';
import '../services/app_preferences.dart';
import 'package:geolocator/geolocator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedNav = 0;
  final _weatherService = WeatherService();
  WeatherModel? _currentWeather;
  String? _weatherError;
  String? _forecastError;
  String _locationLabel = 'Rajkot, India';
  String _countryLabel = 'India';
  double _latitude = 22.3039;
  double _longitude = 70.8022;
  UserPreferences _preferences = const UserPreferences();

  @override
  void initState() {
    super.initState();
    appUserPreferences.addListener(_onPreferencesChanged);
    _loadWeather();
  }

  void _onPreferencesChanged() {
    final updated = appUserPreferences.value;
    final shouldReload =
        updated.temperatureUnit != _preferences.temperatureUnit ||
        updated.windSpeedUnit != _preferences.windSpeedUnit ||
        updated.locationEnabled != _preferences.locationEnabled ||
        updated.preferredCity != _preferences.preferredCity;
    setState(() => _preferences = updated);
    if (shouldReload) _loadWeather();
  }

  @override
  void dispose() {
    appUserPreferences.removeListener(_onPreferencesChanged);
    super.dispose();
  }

  Future<void> _loadWeather() async {
    try {
      if (SupabaseService.client?.auth.currentUser != null) {
        try {
          _preferences = await PreferencesService().load();
        } catch (_) {
          // Keep defaults if the saved preference row cannot be loaded.
        }
      }
      var latitude = 22.3039;
      var longitude = 70.8022;
      var city = 'Rajkot';
      if (_preferences.locationEnabled &&
          await Geolocator.isLocationServiceEnabled()) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 10),
            ),
          );
          latitude = position.latitude;
          longitude = position.longitude;
          city = 'Current location';
          _countryLabel = '';
        }
      }
      if (!_preferences.locationEnabled &&
          (_preferences.preferredCity?.trim().isNotEmpty ?? false)) {
        try {
          final matches = await _weatherService.searchCities(
            _preferences.preferredCity!,
          );
          if (matches.isNotEmpty) {
            latitude = (matches.first['latitude'] as num).toDouble();
            longitude = (matches.first['longitude'] as num).toDouble();
            city = matches.first['name'] as String;
            _countryLabel = matches.first['country'] as String? ?? '';
          }
        } catch (_) {
          // Use the default fallback city when saved-place geocoding is offline.
        }
      }
      final value = await _weatherService.getCurrentWeather(
        latitude: latitude,
        longitude: longitude,
        city: city,
        temperatureUnit: _preferences.temperatureUnit,
        windSpeedUnit: _preferences.windSpeedUnit,
      );
      if (mounted) {
        setState(() {
          _currentWeather = value;
          _latitude = latitude;
          _longitude = longitude;
          _weatherError = null;
          _locationLabel = city == 'Rajkot' ? 'Rajkot, India' : city;
        });
      }
      try {
        final forecast = await _weatherService.getForecast(
          latitude: latitude,
          longitude: longitude,
          temperatureUnit: _preferences.temperatureUnit,
          windSpeedUnit: _preferences.windSpeedUnit,
        );
        if (mounted) {
          setState(() {
            _forecastError = null;
            final hourly = forecast['hourly'] as Map<String, dynamic>?;
            final times = (hourly?['time'] as List?)?.cast<String>() ?? [];
            final temps = (hourly?['temperature_2m'] as List?) ?? [];
            final codes = (hourly?['weather_code'] as List?) ?? [];
            if (times.isNotEmpty && temps.length == times.length) {
              final nowIndex = times.indexWhere(
                (time) =>
                    DateTime.tryParse(time)?.isAfter(DateTime.now()) ?? false,
              );
              final start = nowIndex < 0 ? 0 : nowIndex;
              hourlyForecast = List.generate(5, (offset) {
                final index = start + offset;
                if (index >= times.length) return null;
                final date = DateTime.tryParse(times[index]);
                final label = offset == 0
                    ? 'Now'
                    : date == null
                    ? ''
                    : TimeOfDay.fromDateTime(date).format(context);
                return {
                  'time': label,
                  'icon': _weatherIcon(
                    WeatherService.conditionForCode(
                      (codes[index] as num?)?.toInt() ?? -1,
                    ),
                  ),
                  'temp': '${(temps[index] as num).round()}$_temperatureSuffix',
                  'condition': WeatherService.conditionForCode(
                    (codes[index] as num?)?.toInt() ?? -1,
                  ),
                };
              }).whereType<Map<String, dynamic>>().toList();
            }
            final daily = forecast['daily'] as Map<String, dynamic>?;
            final dates = (daily?['time'] as List?)?.cast<String>() ?? [];
            final highs = (daily?['temperature_2m_max'] as List?) ?? [];
            final lows = (daily?['temperature_2m_min'] as List?) ?? [];
            final dailyCodes = (daily?['weather_code'] as List?) ?? [];
            if (dates.isNotEmpty &&
                highs.length == dates.length &&
                lows.length == dates.length) {
              dailyForecast = List.generate(dates.length.clamp(0, 3), (index) {
                final date = DateTime.tryParse(dates[index]);
                return {
                  'day': index == 0
                      ? 'Today'
                      : date == null
                      ? ''
                      : [
                          'Monday',
                          'Tuesday',
                          'Wednesday',
                          'Thursday',
                          'Friday',
                          'Saturday',
                          'Sunday',
                        ][date.weekday - 1],
                  'icon': _weatherIcon(
                    WeatherService.conditionForCode(
                      (dailyCodes[index] as num?)?.toInt() ?? -1,
                    ),
                  ),
                  'condition': WeatherService.conditionForCode(
                    (dailyCodes[index] as num?)?.toInt() ?? -1,
                  ),
                  'temp':
                      '${(highs[index] as num).round()}$_temperatureSuffix / ${(lows[index] as num).round()}$_temperatureSuffix',
                };
              });
            }
          });
        }
      } catch (_) {
        if (mounted) {
          setState(
            () => _forecastError =
                'Forecast is unavailable. Check your connection.',
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _weatherError =
              'Weather is unavailable. Check your connection and try again.',
        );
      }
    }
  }

  String get _temperatureSuffix =>
      _preferences.temperatureUnit == 'fahrenheit' ? '°F' : '°C';

  IconData _weatherIcon(String condition) {
    final value = condition.toLowerCase();
    if (value.contains('thunder')) return Icons.thunderstorm;
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.umbrella;
    }
    if (value.contains('snow')) return Icons.ac_unit;
    if (value.contains('clear')) return Icons.wb_sunny;
    return Icons.cloud_queue;
  }

  static const Color backgroundTop = Color(0xFF11106A);
  static const Color backgroundBottom = Color(0xFF32106B);
  static const Color cardColor = Color(0xFF292477);
  static const Color mutedText = Color(0xFFC6C7E9);
  static const Color accentPink = Color(0xFFEC43AE);

  List<Map<String, dynamic>> hourlyForecast = [];
  List<Map<String, dynamic>> dailyForecast = [];

  void _openRoute(String route, {Object? arguments}) {
    if ((route == '/forecast' ||
            route == '/air-quality' ||
            route == '/weather-map') &&
        arguments == null) {
      arguments = {
        'latitude': _latitude,
        'longitude': _longitude,
        'temperatureUnit': _preferences.temperatureUnit,
        'windSpeedUnit': _preferences.windSpeedUnit,
        'city': _currentWeather?.city ?? 'Rajkot',
        'country': _countryLabel,
      };
    }
    Navigator.pushNamed(context, route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundTop,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [backgroundTop, backgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 22),
                      _buildCurrentWeather(),
                      const SizedBox(height: 24),
                      _sectionTitle('Hourly Forecast', 'Next 24 Hours'),
                      const SizedBox(height: 12),
                      _buildHourlyForecast(),
                      const SizedBox(height: 24),
                      _sectionTitle('3-Day Forecast', 'See details'),
                      const SizedBox(height: 12),
                      _buildDailyForecast(),
                      const SizedBox(height: 24),
                      _buildWeatherServices(),
                    ],
                  ),
                ),
              ),
              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, color: Colors.white, size: 21),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CURRENT LOCATION',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 9,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 3),
              Text(
                _locationLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        _roundIconButton(Icons.search, () => _openRoute('/search')),
        const SizedBox(width: 9),
        _roundIconButton(
          Icons.notifications_none,
          () => _openRoute('/weather-alerts'),
        ),
      ],
    );
  }

  Widget _buildCurrentWeather() {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _openRoute(
        '/weather-details',
        arguments: {
          'name': _currentWeather?.city ?? 'Rajkot',
          'country': _countryLabel,
          'weatherModel': _currentWeather,
          'latitude': _latitude,
          'longitude': _longitude,
        },
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5143B6), Color(0xFF30206F)],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Text(
              _weatherError ??
                  (_currentWeather == null
                      ? 'Loading weather…'
                      : DateTime.now().toString().split(' ').first),
              style: TextStyle(color: mutedText, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              _currentWeather?.condition ?? '—',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Icon(
              _currentWeather?.condition == 'Clear sky'
                  ? Icons.wb_sunny_rounded
                  : Icons.cloud_queue_rounded,
              color: Color(0xFFFFD45C),
              size: 76,
            ),
            const SizedBox(height: 2),
            Text(
              _currentWeather == null
                  ? '—°'
                  : '${_currentWeather!.temperature.round()}$_temperatureSuffix',
              style: TextStyle(
                color: Colors.white,
                fontSize: 64,
                height: 1,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentWeather == null || !_currentWeather!.feelsLike.isFinite
                  ? 'Feels like —'
                  : 'Feels like ${_currentWeather!.feelsLike.round()}$_temperatureSuffix',
              style: TextStyle(color: mutedText, fontSize: 12),
            ),
            const SizedBox(height: 19),
            Container(height: 1, color: Colors.white.withValues(alpha: 0.14)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _WeatherMetric(
                  icon: Icons.water_drop_outlined,
                  label: 'Humidity',
                  value: _currentWeather == null
                      ? '—'
                      : '${_currentWeather!.humidity}%',
                ),
                _WeatherMetric(
                  icon: Icons.air,
                  label: 'Wind',
                  value: _currentWeather == null
                      ? '—'
                      : '${_currentWeather!.windSpeed.round()} ${_preferences.windSpeedUnit}',
                ),
                _WeatherMetric(
                  icon: Icons.visibility_outlined,
                  label: 'Visibility',
                  value:
                      _currentWeather == null ||
                          !_currentWeather!.visibility.isFinite
                      ? '—'
                      : '${(_currentWeather!.visibility / 1000).toStringAsFixed(1)} km',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        InkWell(
          onTap: () => _openRoute('/forecast'),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Text(
              action,
              style: const TextStyle(color: Color(0xFFFF8EC7), fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyForecast() {
    if (hourlyForecast.isEmpty) {
      return SizedBox(
        height: 70,
        child: Center(
          child: Text(
            _forecastError ?? 'Loading hourly forecast…',
            style: const TextStyle(color: mutedText, fontSize: 11),
          ),
        ),
      );
    }
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hourlyForecast.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = hourlyForecast[index];
          final isNow = index == 0;

          return InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => _openRoute('/forecast'),
            child: Container(
              width: 66,
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: isNow ? const Color(0xFF5A3E9C) : cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isNow
                      ? accentPink.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.07),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item['time'] as String,
                    style: const TextStyle(color: mutedText, fontSize: 10),
                  ),
                  Icon(
                    item['icon'] as IconData,
                    color: const Color(0xFFFFD45C),
                    size: 25,
                  ),
                  Text(
                    item['temp'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyForecast() {
    if (dailyForecast.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          _forecastError ?? 'Loading daily forecast…',
          style: const TextStyle(color: mutedText, fontSize: 11),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: List.generate(dailyForecast.length, (index) {
          final item = dailyForecast[index];

          return Column(
            children: [
              InkWell(
                onTap: () => _openRoute('/forecast'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          item['day'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        item['icon'] as IconData,
                        color: const Color(0xFFFFD45C),
                        size: 23,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        flex: 3,
                        child: Text(
                          item['condition'] as String,
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Text(
                        item['temp'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (index != dailyForecast.length - 1)
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.10)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildWeatherServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weather Services',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _serviceCard(
          icon: Icons.air,
          title: 'Air Quality Index',
          subtitle: 'Check air pollution levels',
          route: '/air-quality',
        ),
        _serviceCard(
          icon: Icons.map_outlined,
          title: 'Weather Map',
          subtitle: 'Explore weather conditions',
          route: '/weather-map',
        ),
        _serviceCard(
          icon: Icons.notifications_active_outlined,
          title: 'Weather Alerts',
          subtitle: 'View weather warnings',
          route: '/weather-alerts',
        ),
        _serviceCard(
          icon: Icons.favorite_border,
          title: 'Saved Cities',
          subtitle: 'View your favourite cities',
          route: '/favorites',
        ),
        _serviceCard(
          icon: Icons.person_outline,
          title: 'User Profile',
          subtitle: 'View your profile',
          route: '/profile',
        ),
        _serviceCard(
          icon: Icons.settings_outlined,
          title: 'Settings',
          subtitle: 'Manage app preferences',
          route: '/settings',
        ),
        _serviceCard(
          icon: Icons.info_outline,
          title: 'About App',
          subtitle: 'Information about Sky Weather',
          route: '/about-app',
        ),
      ],
    );
  }

  Widget _serviceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String route,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _openRoute(route),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFFFF8EC7), size: 29),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: mutedText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: mutedText, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundIconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 39,
          height: 39,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final icons = [
      Icons.home_rounded,
      Icons.location_on_outlined,
      Icons.map_outlined,
      Icons.favorite_border,
      Icons.settings_outlined,
    ];

    final labels = ['Home', 'Search', 'Map', 'Saved', 'Settings'];

    final routes = [
      '/home',
      '/search',
      '/weather-map',
      '/favorites',
      '/settings',
    ];

    return Container(
      padding: const EdgeInsets.only(top: 9, bottom: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF17104A),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final selected = selectedNav == index;

          return InkWell(
            onTap: () {
              if (index == 0) {
                setState(() => selectedNav = 0);
                return;
              }

              _openRoute(routes[index]);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icons[index],
                    color: selected ? accentPink : mutedText,
                    size: 21,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[index],
                    style: TextStyle(
                      color: selected ? accentPink : mutedText,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFF8EC7), size: 20),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFC6C7E9), fontSize: 9),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

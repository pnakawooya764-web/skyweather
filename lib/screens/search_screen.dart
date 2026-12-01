import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/app_colors.dart';
import '../widgets/app_widgets.dart';
import '../services/weather_service.dart';
import '../models/user_preferences_model.dart';
import '../services/preferences_service.dart';
import '../services/supabase_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  Timer? _debounce;
  bool _loading = false;
  String? _error;
  int _searchGeneration = 0;
  UserPreferences _preferences = const UserPreferences();

  final List<Map<String, dynamic>> cities = [];

  @override
  void initState() {
    super.initState();
    cities.clear();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    if (SupabaseService.client?.auth.currentUser == null) return;
    try {
      final preferences = await PreferencesService().load();
      if (mounted) setState(() => _preferences = preferences);
    } catch (_) {
      // Search remains available with the default units.
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        cities.clear();
        _loading = false;
        _error = null;
      });
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _searchCities(value),
    );
  }

  Future<void> _searchCities(String query) async {
    final generation = ++_searchGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final places = await _weatherService.searchCities(query);
      final results = await Future.wait(
        places.take(8).map((place) async {
          final latitude = (place['latitude'] as num).toDouble();
          final longitude = (place['longitude'] as num).toDouble();
          final name = place['name'] as String;
          final weather = await _weatherService.getCurrentWeather(
            latitude: latitude,
            longitude: longitude,
            city: name,
            temperatureUnit: _preferences.temperatureUnit,
            windSpeedUnit: _preferences.windSpeedUnit,
          );
          return <String, dynamic>{
            ...place,
            'name': name,
            'temperature':
                '${weather.temperature.round()}${_preferences.temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
            'weather': weather.condition,
            'icon': weather.condition == 'Clear sky'
                ? Icons.wb_sunny_outlined
                : Icons.cloud_queue_outlined,
            'weatherModel': weather,
          };
        }),
      );
      if (mounted && generation == _searchGeneration) {
        setState(() {
          cities
            ..clear()
            ..addAll(results);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && generation == _searchGeneration) {
        setState(() {
          cities.clear();
          _loading = false;
          _error =
              'City search is unavailable. Check your connection and try again.';
        });
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void openCity(Map<String, dynamic> city) {
    Navigator.pushNamed(context, '/weather-details', arguments: city);
  }

  @override
  Widget build(BuildContext context) {
    final filteredCities = cities;

    final recentCities = filteredCities.take(2).toList();

    return Scaffold(
      backgroundColor: AppColors.deepBlue,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            PageHeader(
              title: 'Search City',
              onBack: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: searchController,
                onChanged: _onSearchChanged,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search any city or location...',
                  hintStyle: const TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white70,
                    size: 22,
                  ),
                  suffixIcon: searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            _onSearchChanged('');
                            setState(() {});
                          },
                          icon: const Icon(Icons.close, color: Colors.white70),
                        ),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFF68DDF5),
                      width: 1.3,
                    ),
                  ),
                ),
              ),
            ),

            // Search description
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 4, 18, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Search over 10,000 cities worldwide',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),

            // Recent searches heading
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'RECENT SEARCHES',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Text(
                    '${recentCities.length} cities',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // City lists
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : filteredCities.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_city_outlined,
                            color: Colors.white38,
                            size: 48,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No cities found',
                            style: TextStyle(color: Colors.white, fontSize: 17),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Try another city name.',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        // Recent cities
                        ...recentCities.map(
                          (city) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RecentCityCard(
                              city: city,
                              onTap: () => openCity(city),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Popular cities heading
                        const Text(
                          'POPULAR CITIES',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Popular city grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredCities.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.45,
                              ),
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];

                            return _PopularCityCard(
                              city: city,
                              onTap: () => openCity(city),
                            );
                          },
                        ),
                      ],
                    ),
            ),

            // Existing bottom navigation
            const BottomNav(selected: 'Search'),
          ],
        ),
      ),
    );
  }
}

// Recent city card
class _RecentCityCard extends StatelessWidget {
  final Map<String, dynamic> city;
  final VoidCallback onTap;

  const _RecentCityCard({required this.city, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      city['weather'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                city['temperature'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.chevron_right, color: Colors.white54, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// Popular city card
class _PopularCityCard extends StatelessWidget {
  final Map<String, dynamic> city;
  final VoidCallback onTap;

  const _PopularCityCard({required this.city, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                city['name'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    city['icon'] as IconData,
                    color: const Color(0xFFFFD65A),
                    size: 27,
                  ),
                  Text(
                    city['temperature'],
                    style: const TextStyle(color: Colors.white, fontSize: 23),
                  ),
                ],
              ),
              Text(
                city['weather'],
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

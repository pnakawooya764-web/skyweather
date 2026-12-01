import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';
import '../widgets/app_widgets.dart';

class WeatherMapScreen extends StatefulWidget {
  const WeatherMapScreen({super.key});

  @override
  State<WeatherMapScreen> createState() => _WeatherMapScreenState();
}

class _WeatherMapScreenState extends State<WeatherMapScreen> {
  static const Color cyan = Color(0xFF69E3F4);
  static const Color mutedText = Color(0xFFB6C2D0);
  static const LatLng _initialPoint = LatLng(22.3039, 70.8022);

  final TextEditingController searchController = TextEditingController();
  final MapController _mapController = MapController();
  final WeatherService _weatherService = WeatherService();
  LatLng _point = _initialPoint;
  String _city = 'Rajkot';
  String _country = 'India';
  WeatherModel? _weather;
  bool _loading = true;
  String? _error;
  bool _loaded = false;
  String _temperatureUnit = 'celsius';
  String _windSpeedUnit = 'km/h';

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _point = LatLng(
      (args?['latitude'] as num?)?.toDouble() ?? _point.latitude,
      (args?['longitude'] as num?)?.toDouble() ?? _point.longitude,
    );
    _temperatureUnit = args?['temperatureUnit'] as String? ?? _temperatureUnit;
    _windSpeedUnit = args?['windSpeedUnit'] as String? ?? _windSpeedUnit;
    _city = args?['city'] as String? ?? _city;
    _country = args?['country'] as String? ?? _country;
    _loadWeather(_point, _city);
  }

  Future<void> _loadWeather(
    LatLng point,
    String city, {
    String? country,
  }) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _weatherService.getCurrentWeather(
        latitude: point.latitude,
        longitude: point.longitude,
        city: city,
        temperatureUnit: _temperatureUnit,
        windSpeedUnit: _windSpeedUnit,
      );
      if (!mounted) return;
      setState(() {
        _point = point;
        _city = city;
        _country = country ?? _country;
        _weather = result;
        _loading = false;
      });
      _mapController.move(point, 8);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Weather is unavailable. Check your connection.';
        });
      }
    }
  }

  Future<void> _searchCity(String query) async {
    if (query.trim().isEmpty) return;
    try {
      final matches = await _weatherService.searchCities(query);
      if (matches.isEmpty) throw StateError('No city found');
      final place = matches.first;
      await _loadWeather(
        LatLng(
          (place['latitude'] as num).toDouble(),
          (place['longitude'] as num).toDouble(),
        ),
        place['name'] as String,
        country: place['country'] as String? ?? '',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('City search failed. Try another name.'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF020718),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(initialCenter: _point, initialZoom: 8),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.flutter_weather_app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _point,
                          width: 32,
                          height: 32,
                          child: const Icon(
                            Icons.location_on,
                            color: cyan,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                    RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('© OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    children: [
                      Container(
                        height: 43,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xF21A202B),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .12),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: TextField(
                                controller: searchController,
                                onSubmitted: _searchCity,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Search radar or city location...',
                                  hintStyle: TextStyle(
                                    color: mutedText,
                                    fontSize: 11,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => _loadWeather(_point, _city),
                              icon: const Icon(
                                Icons.refresh,
                                color: cyan,
                                size: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD91A202B),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'OpenStreetMap • Weather overlays unavailable',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 122,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xF20B1020),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cyan.withValues(alpha: .4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_city${_country.isEmpty ? '' : ', $_country'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _loading
                              ? 'Loading current weather…'
                              : _error ??
                                    '${_weather?.condition ?? '—'} • ${_weather?.temperature.round() ?? '—'}${_temperatureUnit == 'fahrenheit' ? '°F' : '°C'}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_error != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 18,
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
              ],
            ),
          ),
          const BottomNav(selected: 'Map'),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import '../models/favorite_city_model.dart';
import '../services/favorites_service.dart';
import '../services/weather_service.dart';
import '../models/user_preferences_model.dart';
import '../services/preferences_service.dart';
import '../services/supabase_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const Color background = Color(0xFF1015A6);
  static const Color cardColor = Color(0xFF2936A6);
  static const Color pinkColor = Color(0xFFFF8295);
  static const Color cyanColor = Color(0xFF58E4F2);

  final TextEditingController cityController = TextEditingController();
  final FavoritesService _favoritesService = FavoritesService();
  final WeatherService _weatherService = WeatherService();
  bool _loading = true;
  String? _loadError;
  UserPreferences _preferences = const UserPreferences();

  final List<Map<String, dynamic>> cities = [];

  @override
  void initState() {
    super.initState();
    cities.clear();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      if (SupabaseService.client?.auth.currentUser != null) {
        try {
          _preferences = await PreferencesService().load();
        } catch (_) {
          // Keep default units when a preference read is unavailable.
        }
      }
      final saved = await _favoritesService.list();
      final values = await Future.wait(
        saved.map((item) async {
          final temperatureSymbol = _preferences.temperatureUnit == 'fahrenheit'
              ? '°F'
              : '°C';
          var temperature = '—$temperatureSymbol';
          var condition = 'Weather unavailable';
          var high = '—$temperatureSymbol';
          var low = '—$temperatureSymbol';
          try {
            final weather = await _weatherService.getCurrentWeather(
              latitude: item.latitude,
              longitude: item.longitude,
              city: item.cityName,
              temperatureUnit: _preferences.temperatureUnit,
              windSpeedUnit: _preferences.windSpeedUnit,
            );
            temperature = '${weather.temperature.round()}$temperatureSymbol';
            condition = weather.condition;
            high = '${weather.high.round()}$temperatureSymbol';
            low = '${weather.low.round()}$temperatureSymbol';
          } catch (_) {
            // Preserve the saved city when weather is unavailable.
          }
          return <String, dynamic>{
            'id': item.id,
            'name': item.cityName,
            'country': item.country ?? '',
            'temperature': temperature,
            'condition': condition,
            'high': high,
            'low': low,
            'icon': Icons.cloud_queue,
            'current': false,
            'latitude': item.latitude,
            'longitude': item.longitude,
          };
        }),
      );
      if (!mounted) return;
      setState(() {
        cities
          ..clear()
          ..addAll(values);
        _loading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError =
            'Could not load saved cities. Sign in and check your connection.';
      });
    }
  }

  Future<void> _persistFavorite(String name, BuildContext dialogContext) async {
    try {
      final matches = await _weatherService.searchCities(name);
      if (matches.isEmpty) throw StateError('City not found');
      final place = matches.first;
      await _favoritesService.add(
        FavoriteCity(
          cityName: place['name'] as String,
          country: place['country'] as String? ?? '',
          latitude: (place['latitude'] as num).toDouble(),
          longitude: (place['longitude'] as num).toDouble(),
        ),
      );
      if (!mounted || !dialogContext.mounted) return;
      Navigator.pop(dialogContext);
      await _loadFavorites();
    } catch (error) {
      if (!mounted) return;
      final message =
          error.toString().contains('not configured') ||
              error.toString().contains('Sign in')
          ? 'Sign in to save cities to your account.'
          : 'Could not save this city. Check its name and your connection.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  void addCity() {
    cityController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Add Favorite City',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: cityController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter city name',
            hintStyle: TextStyle(color: Colors.white60),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final name = cityController.text.trim();

              if (name.isEmpty) return;

              final exists = cities.any(
                (city) =>
                    (city['name'] as String).toLowerCase() ==
                    name.toLowerCase(),
              );

              if (exists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('City already exists')),
                );
                return;
              }

              await _persistFavorite(name, dialogContext);
            },
            child: const Text('Add', style: TextStyle(color: cyanColor)),
          ),
        ],
      ),
    );
  }

  Future<void> removeCity(int index) async {
    final name = cities[index]['name'] as String;
    final id = cities[index]['id'] as String?;
    if (id == null) return;
    try {
      await _favoritesService.remove(id);
      if (!mounted) return;
      setState(() => cities.removeAt(index));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove this saved city.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name removed from Favorite Cities')),
    );
  }

  void openPage(String route) {
    if (route == '/favorites') return;

    Navigator.pushNamed(context, route);
  }

  Widget buildCityCard(int index) {
    final city = cities[index];
    final bool isCurrent = city['current'] as bool;

    return Row(
      children: [
        Expanded(
          child: Material(
            color: cardColor,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SavedCityDetails(city: city),
                  ),
                );
              },
              child: SizedBox(
                height: 72,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 8, 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              city['name'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF547BC7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'CURRENT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 6,
                                ),
                              ),
                            ),
                          if (!isCurrent)
                            Icon(
                              city['icon'] as IconData,
                              color: const Color(0xFFFFD76A),
                              size: 13,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            city['temperature'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const Spacer(),
                          if (isCurrent)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  city['condition'] as String,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 7,
                                  ),
                                ),
                                Text(
                                  'H: ${city['high']}  L: ${city['low']}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 7,
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              'H: ${city['high']}  L: ${city['low']}',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 7,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!isCurrent) ...[
          const SizedBox(width: 5),
          InkWell(
            onTap: () => removeCity(index),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 34,
              height: 64,
              decoration: BoxDecoration(
                color: pinkColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget bottomItem(
    IconData icon,
    String label,
    String route, {
    bool selected = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => openPage(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? cyanColor : Colors.white70,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 8,
                  color: selected ? cyanColor : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 84, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Favorite Cities',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Material(
                          color: cyanColor,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: addCity,
                            child: const SizedBox(
                              width: 23,
                              height: 23,
                              child: Icon(
                                Icons.add,
                                color: background,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_loading)
                      const Center(child: CircularProgressIndicator()),
                    if (_loadError != null)
                      Text(
                        _loadError!,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    if (!_loading && _loadError == null && cities.isEmpty)
                      const Text(
                        'No saved cities yet.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ...List.generate(
                      cities.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: buildCityCard(index),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom navigation matching the Figma screen
            Container(
              margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF2936A6),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  bottomItem(Icons.home_outlined, 'Home', '/home'),
                  bottomItem(Icons.search, 'Search', '/search'),
                  bottomItem(Icons.location_on_outlined, 'Map', '/weather-map'),
                  bottomItem(
                    Icons.notifications_none,
                    'Alerts',
                    '/weather-alerts',
                  ),
                  bottomItem(
                    Icons.person_outline,
                    'Profile',
                    '/profile',
                    selected: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SavedCityDetails extends StatelessWidget {
  final Map<String, dynamic> city;

  const SavedCityDetails({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1015A6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1015A6),
        foregroundColor: Colors.white,
        title: Text(city['name'] as String),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              city['icon'] as IconData,
              color: const Color(0xFFFFD76A),
              size: 70,
            ),
            const SizedBox(height: 12),
            Text(
              city['temperature'] as String,
              style: const TextStyle(color: Colors.white, fontSize: 55),
            ),
            Text(
              city['condition'] as String,
              style: const TextStyle(color: Colors.white70, fontSize: 17),
            ),
            const SizedBox(height: 12),
            Text(
              'High: ${city['high']}     Low: ${city['low']}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

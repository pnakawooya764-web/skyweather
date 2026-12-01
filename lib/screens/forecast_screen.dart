import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../widgets/app_widgets.dart';
import '../services/weather_service.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherService _weatherService = WeatherService();
  List<List<String>> _days = [];
  bool _loading = true;
  String? _error;
  bool _loaded = false;
  double _latitude = 22.3039;
  double _longitude = 70.8022;
  String _temperatureUnit = 'celsius';
  String _windSpeedUnit = 'km/h';
  String get _temperatureSymbol =>
      _temperatureUnit == 'fahrenheit' ? '°F' : '°C';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _latitude = (args?['latitude'] as num?)?.toDouble() ?? _latitude;
    _longitude = (args?['longitude'] as num?)?.toDouble() ?? _longitude;
    _temperatureUnit = args?['temperatureUnit'] as String? ?? _temperatureUnit;
    _windSpeedUnit = args?['windSpeedUnit'] as String? ?? _windSpeedUnit;
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    try {
      final data = await _weatherService.getForecast(
        latitude: _latitude,
        longitude: _longitude,
        temperatureUnit: _temperatureUnit,
        windSpeedUnit: _windSpeedUnit,
      );
      final daily = data['daily'] as Map<String, dynamic>?;
      final dates = (daily?['time'] as List?)?.cast<String>() ?? [];
      final highs = (daily?['temperature_2m_max'] as List?) ?? [];
      final lows = (daily?['temperature_2m_min'] as List?) ?? [];
      final codes = (daily?['weather_code'] as List?) ?? [];
      final results = <List<String>>[];
      for (
        var i = 0;
        i < dates.length && i < highs.length && i < lows.length;
        i++
      ) {
        final date = DateTime.tryParse(dates[i]);
        final label = i == 0
            ? 'Today'
            : date == null
            ? ''
            : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday -
                  1];
        results.add([
          label,
          '${(highs[i] as num).round()}$_temperatureSymbol',
          '${(lows[i] as num).round()}$_temperatureSymbol',
          WeatherService.conditionForCode((codes[i] as num?)?.toInt() ?? -1),
        ]);
      }
      if (mounted) {
        setState(() {
          _days = results;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Forecast is unavailable. Check your connection.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;

    return Scaffold(
      backgroundColor: AppColors.deepBlue,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Forecast'),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : _days.isEmpty
                  ? const Center(
                      child: Text(
                        'No forecast data available.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: days.length,
                      itemBuilder: (_, index) {
                        final day = days[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  day[0],
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Icon(
                                day[3].contains('Clear')
                                    ? Icons.wb_sunny
                                    : Icons.cloud_queue,
                                color: Color(0xFFFFD05B),
                                size: 15,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                day[1],
                                style: const TextStyle(fontSize: 10),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                day[2],
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: Colors.white54,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                day[3],
                                style: const TextStyle(
                                  fontSize: 6,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            const BottomNav(selected: 'Home'),
          ],
        ),
      ),
    );
  }
}

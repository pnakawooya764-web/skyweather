import 'package:flutter/material.dart';
import '../widgets/app_widgets.dart';
import '../services/weather_service.dart';

class AirQualityScreen extends StatefulWidget {
  const AirQualityScreen({super.key});

  @override
  State<AirQualityScreen> createState() => _AirQualityScreenState();
}

class _AirQualityScreenState extends State<AirQualityScreen> {
  final WeatherService _service = WeatherService();
  Map<String, dynamic>? _current;
  String? _error;
  bool _loaded = false;
  double _latitude = 22.3039;
  double _longitude = 70.8022;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _latitude = (args?['latitude'] as num?)?.toDouble() ?? _latitude;
    _longitude = (args?['longitude'] as num?)?.toDouble() ?? _longitude;
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await _service.getAirQuality(
        latitude: _latitude,
        longitude: _longitude,
      );
      if (mounted) {
        setState(() => _current = response['current'] as Map<String, dynamic>?);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Air quality data is unavailable. Check your connection.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF210B91);
    const Color cardPurple = Color(0xFF35209B);
    const Color cyan = Color(0xFF69E3F4);
    const Color muted = Color(0xFFC6C0E8);
    final aqi = (_current?['us_aqi'] as num?)?.round();
    String pollutant(String key) =>
        (_current?[key] as num?)?.toStringAsFixed(1) ?? '—';
    final condition = aqi == null
        ? (_error ?? 'Loading…')
        : aqi <= 50
        ? 'Good'
        : aqi <= 100
        ? 'Moderate'
        : aqi <= 150
        ? 'Unhealthy for sensitive groups'
        : aqi <= 200
        ? 'Unhealthy'
        : aqi <= 300
        ? 'Very unhealthy'
        : 'Hazardous';

    return Scaffold(
      backgroundColor: purple,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Air Quality Index',
              onBack: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // AQI score card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: cardPurple,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'AIR QUALITY INDEX',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Circular AQI score
                          Container(
                            width: 126,
                            height: 126,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: cyan, width: 6),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  aqi?.toString() ?? '—',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'AQI',
                                  style: TextStyle(color: muted, fontSize: 11),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            condition,
                            style: TextStyle(
                              color: cyan,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _error ??
                                (aqi == null
                                    ? 'Waiting for a current reading.'
                                    : 'Current model estimate from Open-Meteo using Copernicus CAMS data.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            aqi == null
                                ? 'No current reading available.'
                                : 'US AQI: $aqi',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // AQI scale
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardPurple,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AQI SCALE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: const Row(
                              children: [
                                _ScalePart(color: Color(0xFF63E9A1)),
                                _ScalePart(color: Color(0xFFFFD75E)),
                                _ScalePart(color: Color(0xFFFFA05A)),
                                _ScalePart(color: Color(0xFFFF737C)),
                                _ScalePart(color: Color(0xFFB27CFF)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Good',
                                style: TextStyle(color: muted, fontSize: 10),
                              ),
                              Text(
                                'Moderate',
                                style: TextStyle(color: muted, fontSize: 10),
                              ),
                              Text(
                                'Poor',
                                style: TextStyle(color: muted, fontSize: 10),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'POLLUTANT BREAKDOWN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // First row
                    Row(
                      children: [
                        Expanded(
                          child: _PollutantCard(
                            name: 'PM2.5',
                            value: pollutant('pm2_5'),
                            unit: 'µg/m³',
                            progress:
                                (((_current?['pm2_5'] as num?)?.toDouble() ??
                                            0) /
                                        100)
                                    .clamp(0.0, 1.0),
                            color: Color(0xFF63E9A1),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _PollutantCard(
                            name: 'PM10',
                            value: pollutant('pm10'),
                            unit: 'µg/m³',
                            progress:
                                (((_current?['pm10'] as num?)?.toDouble() ??
                                            0) /
                                        100)
                                    .clamp(0.0, 1.0),
                            color: Color(0xFF70C8F8),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Second row
                    Row(
                      children: [
                        Expanded(
                          child: _PollutantCard(
                            name: 'O3 (Ozone)',
                            value: pollutant('ozone'),
                            unit: 'µg/m³',
                            progress:
                                (((_current?['ozone'] as num?)?.toDouble() ??
                                            0) /
                                        100)
                                    .clamp(0.0, 1.0),
                            color: Color(0xFFFFD75E),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _PollutantCard(
                            name: 'NO2',
                            value: pollutant('nitrogen_dioxide'),
                            unit: 'µg/m³',
                            progress:
                                (((_current?['nitrogen_dioxide'] as num?)
                                                ?.toDouble() ??
                                            0) /
                                        100)
                                    .clamp(0.0, 1.0),
                            color: Color(0xFFB49AFF),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Health recommendation
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cardPurple,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.eco_outlined,
                            color: Color(0xFF63E9A1),
                            size: 26,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Health Recommendation',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  aqi == null
                                      ? 'Recommendations are unavailable without a current reading.'
                                      : 'Current US AQI is $aqi. Follow local health guidance for activity decisions.',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _ScalePart extends StatelessWidget {
  final Color color;

  const _ScalePart({required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 8,
        margin: const EdgeInsets.only(right: 3),
        color: color,
      ),
    );
  }
}

class _PollutantCard extends StatelessWidget {
  final String name;
  final String value;
  final String unit;
  final double progress;
  final Color color;

  const _PollutantCard({
    required this.name,
    required this.value,
    required this.unit,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF38229D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            unit,
            style: const TextStyle(color: Color(0xFFC6C0E8), fontSize: 10),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

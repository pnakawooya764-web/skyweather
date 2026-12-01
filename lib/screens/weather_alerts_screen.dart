import 'package:flutter/material.dart';
import '../services/alerts_service.dart';
import '../models/user_preferences_model.dart';
import '../services/preferences_service.dart';

class WeatherAlertsScreen extends StatefulWidget {
  const WeatherAlertsScreen({super.key});

  @override
  State<WeatherAlertsScreen> createState() => _WeatherAlertsScreenState();
}

class _WeatherAlertsScreenState extends State<WeatherAlertsScreen> {
  final AlertsService _service = AlertsService();
  List<Map<String, dynamic>> _alerts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    try {
      final rows = await _service.list();
      var preferences = const UserPreferences();
      try {
        preferences = await PreferencesService().load();
      } catch (_) {
        // Show stored alerts with default categories if preference loading fails.
      }
      final categoryEnabled = <String, bool>{
        'severe_weather': preferences.severeWeatherNotifications,
        'heavy_rain': preferences.heavyRainNotifications,
        'thunderstorm': preferences.thunderstormNotifications,
        'high_uv': preferences.highUvNotifications,
      };
      final visibleRows = rows
          .where((row) => categoryEnabled[row['alert_type']] ?? true)
          .toList();
      if (mounted) {
        setState(() {
          _alerts = visibleRows;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              'Alerts could not be loaded. Sign in and check your connection.';
        });
      }
    }
  }

  Future<void> _markRead(Map<String, dynamic> alert) async {
    if (alert['is_read'] == true) return;
    try {
      await _service.markRead(alert['id'] as String);
      if (mounted) {
        setState(() => alert['is_read'] = true);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(context, 'Alert', 'Could not update this alert.');
      }
    }
  }

  static const Color background = Color(0xFF173D98);
  static const Color cardColor = Color(0xFF294D9D);
  static const Color cyan = Color(0xFF43DFF2);
  static const Color mutedText = Color(0xFF9EB4E2);
  static const Color white = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 9),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/home');
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.chevron_left, color: white, size: 22),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Active Alerts',
                      style: TextStyle(
                        color: white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _showMessage(
                        context,
                        'Notifications',
                        'You are viewing the latest weather alerts.',
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cardColor,
                        border: Border.all(color: const Color(0xFF4167B0)),
                      ),
                      child: const Icon(
                        Icons.notifications_none,
                        color: white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main alerts area
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: white),
                      ),
                    )
                  : _alerts.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No verified weather alerts are available for this location.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: mutedText, fontSize: 12),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      itemCount: _alerts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final alert = _alerts[index];
                        final type =
                            (alert['alert_type'] as String? ?? 'weather_alert')
                                .replaceAll('_', ' ')
                                .toUpperCase();
                        final severity =
                            (alert['severity'] as String? ?? 'moderate')
                                .toUpperCase();
                        final created = DateTime.tryParse(
                          alert['created_at'] as String? ?? '',
                        );
                        return _alertCard(
                          context: context,
                          label: severity,
                          labelColor:
                              severity == 'SEVERE' || severity == 'EXTREME'
                              ? const Color(0xFFFF8798)
                              : const Color(0xFFFF9D42),
                          time: created == null
                              ? ''
                              : created.toLocal().toString().split('.').first,
                          title: alert['title'] as String? ?? type,
                          subtitle: alert['city_name'] as String? ?? '',
                          description:
                              alert['description'] as String? ??
                              'No further details were provided.',
                          onTap: () => _markRead(alert),
                        );
                      },
                    ),
            ),

            // Bottom navigation
            _bottomNavigation(context),
          ],
        ),
      ),
    );
  }

  Widget _alertCard({
    required BuildContext context,
    required String label,
    required Color labelColor,
    required String time,
    required String title,
    required String subtitle,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 11),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: labelColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: white,
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  time,
                  style: const TextStyle(color: mutedText, fontSize: 8),
                ),
              ],
            ),

            const SizedBox(height: 7),

            Text(
              title,
              style: const TextStyle(
                color: white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              style: const TextStyle(color: mutedText, fontSize: 8),
            ),

            const SizedBox(height: 6),

            Text(
              description,
              style: const TextStyle(
                color: Color(0xFFE0E8FA),
                fontSize: 9,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavigation(BuildContext context) {
    return Container(
      height: 43,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF3155A5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF5474B9), width: 0.7),
      ),
      child: Row(
        children: [
          _navItem(context, Icons.home_outlined, 'Home', '/home'),
          _navItem(context, Icons.search, 'Search', '/search'),
          _navItem(context, Icons.location_on_outlined, 'Map', '/weather-map'),
          _navItem(
            context,
            Icons.notifications_none,
            'Alerts',
            '/weather-alerts',
            selected: true,
          ),
          _navItem(context, Icons.person_outline, 'Profile', '/profile'),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String label,
    String route, {
    bool selected = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (route == '/weather-alerts') return;
          Navigator.pushReplacementNamed(context, route);
        },
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 42,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? cyan : const Color(0xFFB4C4E5),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 7,
                  color: selected ? cyan : const Color(0xFFB4C4E5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: background,
        title: Text(title, style: const TextStyle(color: white, fontSize: 15)),
        content: Text(
          message,
          style: const TextStyle(color: white, fontSize: 12, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close', style: TextStyle(color: cyan)),
          ),
        ],
      ),
    );
  }
}

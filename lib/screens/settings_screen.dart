import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../widgets/app_widgets.dart';
import '../models/user_preferences_model.dart';
import '../services/preferences_service.dart';
import '../services/app_theme.dart';
import '../services/supabase_service.dart';
import '../services/app_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool weatherAlerts = true;
  bool dailyDigest = false;

  String unit = '°C';
  String windSpeedUnit = 'km/h';
  String _theme = 'dark';
  final _preferencesService = PreferencesService();
  final TextEditingController _preferredCityController =
      TextEditingController();
  bool _signedIn = false;
  String? _preferencesError;
  UserPreferences _preferences = const UserPreferences();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _signedIn = SupabaseService.client?.auth.currentUser != null;
    if (!_signedIn) return;
    try {
      final p = await _preferencesService.load();
      if (!mounted) return;
      setState(() {
        _preferences = p;
        appUserPreferences.value = p;
        _theme = p.theme;
        appThemeMode.value = themeModeFromPreference(p.theme);
        unit = p.temperatureUnit == 'fahrenheit' ? '°F' : '°C';
        windSpeedUnit = p.windSpeedUnit;
        weatherAlerts = p.notificationsEnabled;
        dailyDigest = p.dailyDigest;
        _preferredCityController.text = p.preferredCity ?? '';
        _preferencesError = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _preferencesError =
              'Could not load saved preferences. Changes will be retried when saved.';
        });
      }
    }
  }

  Future<void> _savePreferences() async {
    if (!_signedIn) return;
    try {
      final updated = _preferences.copyWith(
        temperatureUnit: unit.contains('F') ? 'fahrenheit' : 'celsius',
        windSpeedUnit: windSpeedUnit,
        notificationsEnabled: weatherAlerts,
        preferredCity: _preferredCityController.text.trim(),
        dailyDigest: dailyDigest,
        theme: _theme,
      );
      _preferences = updated;
      appUserPreferences.value = updated;
      await _preferencesService.save(updated);
      if (mounted) setState(() => _preferencesError = null);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sync preferences. Check your connection.'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _preferredCityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepBlue,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Settings',
              onBack: () => Navigator.maybePop(context),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title('UNIT PREFERENCES'),
                    if (_preferencesError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _preferencesError!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ),

                    _settingsCard(
                      child: Row(
                        children: [
                          const Expanded(child: Text('Temperature Unit')),
                          _unitButton('°C'),
                          const SizedBox(width: 6),
                          _unitButton('°F'),
                        ],
                      ),
                    ),

                    _settingsCard(
                      child: Row(
                        children: [
                          const Expanded(child: Text('Wind Speed')),
                          PopupMenuButton<String>(
                            initialValue: windSpeedUnit,
                            color: AppColors.card,
                            onSelected: (value) {
                              setState(() {
                                windSpeedUnit = value;
                              });
                              _savePreferences();
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'km/h',
                                child: Text(
                                  'km/h',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              PopupMenuItem(
                                value: 'm/s',
                                child: Text(
                                  'm/s',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              PopupMenuItem(
                                value: 'mph',
                                child: Text(
                                  'mph',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deepBlue,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(windSpeedUnit),
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    _settingsCard(
                      child: _notificationRow(
                        title: 'Use device location',
                        value: _preferences.locationEnabled,
                        onChanged: (value) {
                          setState(() {
                            _preferences = _preferences.copyWith(
                              locationEnabled: value,
                            );
                          });
                          _savePreferences();
                        },
                      ),
                    ),

                    _settingsCard(
                      child: TextField(
                        controller: _preferredCityController,
                        onSubmitted: (_) => _savePreferences(),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Preferred city (when location is off)',
                          labelStyle: const TextStyle(color: Colors.white70),
                          suffixIcon: IconButton(
                            onPressed: _savePreferences,
                            icon: const Icon(Icons.save_outlined),
                          ),
                        ),
                      ),
                    ),

                    _settingsCard(
                      child: Row(
                        children: [
                          const Expanded(child: Text('Theme')),
                          PopupMenuButton<String>(
                            initialValue: _theme,
                            color: AppColors.card,
                            onSelected: (value) {
                              setState(() => _theme = value);
                              appThemeMode.value = themeModeFromPreference(
                                value,
                              );
                              _savePreferences();
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'system',
                                child: Text('System'),
                              ),
                              PopupMenuItem(value: 'dark', child: Text('Dark')),
                              PopupMenuItem(
                                value: 'light',
                                child: Text('Light'),
                              ),
                            ],
                            child: Text(
                              _theme[0].toUpperCase() + _theme.substring(1),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    _title('NOTIFICATIONS'),

                    _settingsCard(
                      child: _notificationRow(
                        title: 'Weather Alerts',
                        value: weatherAlerts,
                        onChanged: (value) {
                          setState(() {
                            weatherAlerts = value;
                          });
                          _savePreferences();
                        },
                      ),
                    ),

                    _settingsCard(
                      child: _notificationRow(
                        title: 'Daily Forecast Digest',
                        value: dailyDigest,
                        onChanged: (value) {
                          setState(() {
                            dailyDigest = value;
                          });
                          _savePreferences();
                        },
                      ),
                    ),

                    _settingsCard(
                      child: _notificationRow(
                        title: 'Severe weather alerts',
                        value: _preferences.severeWeatherNotifications,
                        onChanged: (value) => _updateAlertPreference(
                          _preferences.copyWith(
                            severeWeatherNotifications: value,
                          ),
                        ),
                      ),
                    ),
                    _settingsCard(
                      child: _notificationRow(
                        title: 'Heavy rain alerts',
                        value: _preferences.heavyRainNotifications,
                        onChanged: (value) => _updateAlertPreference(
                          _preferences.copyWith(heavyRainNotifications: value),
                        ),
                      ),
                    ),
                    _settingsCard(
                      child: _notificationRow(
                        title: 'Thunderstorm alerts',
                        value: _preferences.thunderstormNotifications,
                        onChanged: (value) => _updateAlertPreference(
                          _preferences.copyWith(
                            thunderstormNotifications: value,
                          ),
                        ),
                      ),
                    ),
                    _settingsCard(
                      child: _notificationRow(
                        title: 'High UV alerts',
                        value: _preferences.highUvNotifications,
                        onChanged: (value) => _updateAlertPreference(
                          _preferences.copyWith(highUvNotifications: value),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    _settingsCard(
                      child: InkWell(
                        onTap: _showDataSource,
                        borderRadius: BorderRadius.circular(10),
                        child: const Row(
                          children: [
                            Expanded(child: Text('Meteorology Data Source')),
                            Text(
                              'SKY WEATHER',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: Colors.white70,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Center(
                      child: Text(
                        'Version 1.0.4 (Build 309)',
                        style: TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            const BottomNav(selected: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _title(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white70,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _settingsCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 13, color: Colors.white),
        child: IconTheme(
          data: const IconThemeData(color: Colors.white70),
          child: child,
        ),
      ),
    );
  }

  Widget _notificationRow({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(child: Text(title)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.cyan,
          activeTrackColor: const Color(0xFF17216F),
          inactiveThumbColor: Colors.white70,
          inactiveTrackColor: const Color(0xFF17216F),
        ),
      ],
    );
  }

  void _updateAlertPreference(UserPreferences updated) {
    setState(() => _preferences = updated);
    _savePreferences();
  }

  Widget _unitButton(String text) {
    final bool selected = unit == text;

    return GestureDetector(
      onTap: () {
        setState(() {
          unit = text;
        });
        _savePreferences();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF111A72) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: selected ? AppColors.cyan : Colors.white24),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showDataSource() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Meteorology Data Source',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'SKY WEATHER\n\n'
          'Weather and geocoding: Open-Meteo. Air quality: Open-Meteo and Copernicus CAMS. Map tiles: © OpenStreetMap contributors.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Close', style: TextStyle(color: AppColors.cyan)),
          ),
        ],
      ),
    );
  }
}

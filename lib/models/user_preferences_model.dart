class UserPreferences {
  final String temperatureUnit, windSpeedUnit, theme, language;
  final String? preferredCity, preferredCountry;
  final bool notificationsEnabled,
      severeWeatherNotifications,
      heavyRainNotifications,
      thunderstormNotifications,
      highUvNotifications,
      locationEnabled,
      dailyDigest;
  const UserPreferences({
    this.temperatureUnit = 'celsius',
    this.windSpeedUnit = 'km/h',
    this.theme = 'system',
    this.language = 'en',
    this.preferredCity,
    this.preferredCountry,
    this.notificationsEnabled = true,
    this.severeWeatherNotifications = true,
    this.heavyRainNotifications = true,
    this.thunderstormNotifications = true,
    this.highUvNotifications = true,
    this.locationEnabled = false,
    this.dailyDigest = false,
  });
  factory UserPreferences.fromJson(Map<String, dynamic> j) => UserPreferences(
    temperatureUnit: j['temperature_unit'] ?? 'celsius',
    windSpeedUnit: j['wind_speed_unit'] ?? 'km/h',
    theme: j['theme'] ?? 'system',
    language: j['language'] ?? 'en',
    preferredCity: j['preferred_city'],
    preferredCountry: j['preferred_country'],
    notificationsEnabled: j['notifications_enabled'] ?? true,
    severeWeatherNotifications: j['severe_weather_notifications'] ?? true,
    heavyRainNotifications: j['heavy_rain_notifications'] ?? true,
    thunderstormNotifications: j['thunderstorm_notifications'] ?? true,
    highUvNotifications: j['high_uv_notifications'] ?? true,
    locationEnabled: j['location_enabled'] ?? false,
    dailyDigest: j['daily_digest'] ?? false,
  );

  UserPreferences copyWith({
    String? temperatureUnit,
    String? windSpeedUnit,
    String? theme,
    String? language,
    String? preferredCity,
    String? preferredCountry,
    bool? notificationsEnabled,
    bool? severeWeatherNotifications,
    bool? heavyRainNotifications,
    bool? thunderstormNotifications,
    bool? highUvNotifications,
    bool? locationEnabled,
    bool? dailyDigest,
  }) => UserPreferences(
    temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    windSpeedUnit: windSpeedUnit ?? this.windSpeedUnit,
    theme: theme ?? this.theme,
    language: language ?? this.language,
    preferredCity: preferredCity ?? this.preferredCity,
    preferredCountry: preferredCountry ?? this.preferredCountry,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    severeWeatherNotifications:
        severeWeatherNotifications ?? this.severeWeatherNotifications,
    heavyRainNotifications:
        heavyRainNotifications ?? this.heavyRainNotifications,
    thunderstormNotifications:
        thunderstormNotifications ?? this.thunderstormNotifications,
    highUvNotifications: highUvNotifications ?? this.highUvNotifications,
    locationEnabled: locationEnabled ?? this.locationEnabled,
    dailyDigest: dailyDigest ?? this.dailyDigest,
  );
  Map<String, dynamic> toJson() => {
    'temperature_unit': temperatureUnit,
    'wind_speed_unit': windSpeedUnit,
    'theme': theme,
    'language': language,
    'preferred_city': preferredCity,
    'preferred_country': preferredCountry,
    'notifications_enabled': notificationsEnabled,
    'severe_weather_notifications': severeWeatherNotifications,
    'heavy_rain_notifications': heavyRainNotifications,
    'thunderstorm_notifications': thunderstormNotifications,
    'high_uv_notifications': highUvNotifications,
    'location_enabled': locationEnabled,
    'daily_digest': dailyDigest,
  };
}

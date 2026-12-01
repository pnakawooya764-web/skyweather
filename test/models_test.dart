import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_app/models/favorite_city_model.dart';
import 'package:flutter_weather_app/models/user_preferences_model.dart';

void main() {
  test(
    'user preferences round-trip without dropping notification categories',
    () {
      const original = UserPreferences(
        temperatureUnit: 'fahrenheit',
        windSpeedUnit: 'mph',
        theme: 'dark',
        language: 'en',
        preferredCity: 'Paris',
        locationEnabled: true,
        severeWeatherNotifications: false,
        heavyRainNotifications: true,
        thunderstormNotifications: false,
        highUvNotifications: true,
        dailyDigest: true,
      );
      final decoded = UserPreferences.fromJson(original.toJson());
      final edited = decoded.copyWith(windSpeedUnit: 'm/s');

      expect(edited.temperatureUnit, 'fahrenheit');
      expect(edited.windSpeedUnit, 'm/s');
      expect(edited.preferredCity, 'Paris');
      expect(edited.locationEnabled, isTrue);
      expect(edited.severeWeatherNotifications, isFalse);
      expect(edited.thunderstormNotifications, isFalse);
      expect(edited.dailyDigest, isTrue);
    },
  );

  test('favorite city model reads database fields', () {
    final city = FavoriteCity.fromJson({
      'id': 'favorite-id',
      'city_name': 'Toronto',
      'country': 'Canada',
      'latitude': 43.65,
      'longitude': -79.38,
    });

    expect(city.id, 'favorite-id');
    expect(city.cityName, 'Toronto');
    expect(city.country, 'Canada');
    expect(city.latitude, 43.65);
    expect(city.toJson()['city_name'], 'Toronto');
  });
}

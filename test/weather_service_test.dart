import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_weather_app/services/weather_service.dart';

void main() {
  test(
    'current weather parses Open-Meteo values and requests selected units',
    () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 68.0,
              'apparent_temperature': 70.0,
              'relative_humidity_2m': 55,
              'weather_code': 1,
              'wind_speed_10m': 8.5,
              'wind_direction_10m': 180,
              'visibility': 12000,
              'surface_pressure': 1008.2,
            },
            'daily': {
              'temperature_2m_max': [72.0],
              'temperature_2m_min': [60.0],
              'uv_index_max': [4.0],
            },
          }),
          200,
        );
      });

      final weather = await WeatherService(client: client).getCurrentWeather(
        latitude: 40,
        longitude: -74,
        city: 'New York',
        temperatureUnit: 'fahrenheit',
        windSpeedUnit: 'mph',
      );

      expect(weather.city, 'New York');
      expect(weather.temperature, 68);
      expect(weather.condition, 'Mainly clear');
      expect(weather.humidity, 55);
      expect(weather.pressure, 1008.2);
      expect(weather.temperatureUnit, 'fahrenheit');
      expect(weather.windSpeedUnit, 'mph');
      expect(requestedUri.queryParameters['temperature_unit'], 'fahrenheit');
      expect(requestedUri.queryParameters['wind_speed_unit'], 'mph');
    },
  );

  test('city geocoding response is returned as place records', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode({
          'results': [
            {
              'name': 'Paris',
              'country': 'France',
              'latitude': 48.86,
              'longitude': 2.35,
            },
          ],
        }),
        200,
      ),
    );

    final places = await WeatherService(client: client).searchCities('Paris');
    expect(places.single['name'], 'Paris');
    expect(places.single['country'], 'France');
  });
}

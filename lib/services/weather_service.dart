import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? _sharedClient;
  static final http.Client _sharedClient = http.Client();
  final http.Client _client;
  static const _base = 'https://api.open-meteo.com/v1/forecast';
  final Map<String, ({DateTime saved, WeatherModel weather})> _cache = {};

  Future<WeatherModel> getCurrentWeather({
    required double latitude,
    required double longitude,
    required String city,
    String temperatureUnit = 'celsius',
    String windSpeedUnit = 'km/h',
  }) async {
    final key = '$latitude,$longitude,$city,$temperatureUnit,$windSpeedUnit';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.saved) < const Duration(minutes: 10)) {
      return cached.weather;
    }
    final uri = Uri.parse(_base).replace(
      queryParameters: {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'temperature_unit': temperatureUnit == 'fahrenheit'
            ? 'fahrenheit'
            : 'celsius',
        'wind_speed_unit': _openMeteoWindUnit(windSpeedUnit),
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,is_day,precipitation,weather_code,wind_speed_10m,wind_direction_10m,visibility,surface_pressure,uv_index',
        'daily': 'temperature_2m_max,temperature_2m_min,uv_index_max',
        'forecast_days': '1',
        'timezone': 'auto',
      },
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Weather service returned HTTP ${response.statusCode}.');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>?;
    final daily = json['daily'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException(
        'Weather response did not include current conditions.',
      );
    }
    double number(String key) =>
        (current[key] as num?)?.toDouble() ?? double.nan;
    double dailyNumber(String key) =>
        ((daily?[key] as List?)?.first as num?)?.toDouble() ?? double.nan;
    final weather = WeatherModel(
      city: city,
      temperature: number('temperature_2m'),
      condition: conditionForCode(current['weather_code'] as int? ?? -1),
      high: dailyNumber('temperature_2m_max'),
      low: dailyNumber('temperature_2m_min'),
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windSpeed: number('wind_speed_10m'),
      uvIndex: ((daily?['uv_index_max'] as List?)?.first as num?)?.toInt() ?? 0,
      feelsLike: number('apparent_temperature'),
      windDirection: number('wind_direction_10m'),
      visibility: number('visibility'),
      pressure: number('surface_pressure'),
      temperatureUnit: temperatureUnit,
      windSpeedUnit: windSpeedUnit,
    );
    _cache[key] = (saved: DateTime.now(), weather: weather);
    return weather;
  }

  Future<List<Map<String, dynamic>>> searchCities(String name) async {
    if (name.trim().isEmpty) return [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name.trim(),
      'count': '8',
      'language': 'en',
      'format': 'json',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('City search failed with HTTP ${response.statusCode}.');
    }
    final rows = (jsonDecode(response.body)['results'] as List? ?? const []);
    return rows.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getForecast({
    required double latitude,
    required double longitude,
    String temperatureUnit = 'celsius',
    String windSpeedUnit = 'km/h',
  }) async {
    final uri = Uri.parse(_base).replace(
      queryParameters: {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'temperature_unit': temperatureUnit == 'fahrenheit'
            ? 'fahrenheit'
            : 'celsius',
        'wind_speed_unit': _openMeteoWindUnit(windSpeedUnit),
        'hourly':
            'temperature_2m,relative_humidity_2m,precipitation_probability,weather_code,wind_speed_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max',
        'forecast_days': '7',
        'timezone': 'auto',
      },
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception(
        'Forecast request failed with HTTP ${response.statusCode}.',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAirQuality({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current':
          'european_aqi,us_aqi,pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,ozone',
      'timezone': 'auto',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception(
        'Air quality request failed with HTTP ${response.statusCode}.',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static String conditionForCode(int code) => switch (code) {
    0 => 'Clear sky',
    1 => 'Mainly clear',
    2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    51 || 53 || 55 => 'Drizzle',
    61 || 63 || 65 => 'Rain',
    71 || 73 || 75 => 'Snow',
    80 || 81 || 82 => 'Rain showers',
    95 || 96 || 99 => 'Thunderstorm',
    _ => 'Unknown',
  };

  static String _openMeteoWindUnit(String unit) => switch (unit) {
    'm/s' => 'ms',
    'mph' => 'mph',
    _ => 'kmh',
  };
}

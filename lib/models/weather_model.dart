class WeatherModel {
  final String city;
  final double temperature;
  final String condition;
  final double high;
  final double low;
  final int humidity;
  final double windSpeed;
  final int uvIndex;
  final double feelsLike;
  final double windDirection;
  final double visibility;
  final double pressure;
  final String temperatureUnit;
  final String windSpeedUnit;

  WeatherModel({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.high,
    required this.low,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
    this.feelsLike = double.nan,
    this.windDirection = double.nan,
    this.visibility = double.nan,
    this.pressure = double.nan,
    this.temperatureUnit = 'celsius',
    this.windSpeedUnit = 'km/h',
  });
}

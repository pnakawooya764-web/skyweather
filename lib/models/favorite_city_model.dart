class FavoriteCity {
  final String? id;
  final String cityName;
  final String? country;
  final double latitude;
  final double longitude;
  const FavoriteCity({
    this.id,
    required this.cityName,
    this.country,
    required this.latitude,
    required this.longitude,
  });
  factory FavoriteCity.fromJson(Map<String, dynamic> json) => FavoriteCity(
    id: json['id'] as String?,
    cityName: json['city_name'] as String,
    country: json['country'] as String?,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );
  Map<String, dynamic> toJson() => {
    'city_name': cityName,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
  };
}

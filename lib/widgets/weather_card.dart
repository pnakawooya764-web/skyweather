import 'package:flutter/material.dart';

import '../models/weather_model.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const WeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),

        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF6BB6FF)],
        ),
      ),

      child: Column(
        children: [
          Text(
            weather.city,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          const Icon(Icons.cloud, size: 70, color: Colors.white),

          Text(
            '${weather.temperature.toInt()}°',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 60,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            weather.condition,

            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),

          const SizedBox(height: 10),

          Text(
            'H: ${weather.high.toInt()}°   '
            'L: ${weather.low.toInt()}°',

            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

class WeatherInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const WeatherInfo({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF4A90E2), size: 30),

          const SizedBox(height: 8),

          Text(title, style: const TextStyle(color: Colors.grey)),

          const SizedBox(height: 5),

          Text(
            value,

            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

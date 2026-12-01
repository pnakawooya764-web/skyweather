import 'package:flutter/material.dart';

class ForecastCard extends StatelessWidget {
  final String day;
  final String condition;
  final String temperature;

  const ForecastCard({
    super.key,
    required this.day,
    required this.condition,
    required this.temperature,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          children: [
            const Icon(Icons.cloud, size: 35, color: Colors.blue),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    day,

                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  Text(condition),
                ],
              ),
            ),

            Text(
              temperature,

              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

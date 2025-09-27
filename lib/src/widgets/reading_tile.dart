import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sensor_reading.dart';

class ReadingTile extends StatelessWidget {
  final SensorReading reading;

  const ReadingTile({
    super.key,
    required this.reading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM dd, yyyy HH:mm').format(reading.timestamp),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getHealthColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getHealthStatus(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _getHealthColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Temperature',
                    '${reading.temperature.toStringAsFixed(1)}°C',
                    Icons.thermostat,
                    Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Humidity',
                    '${reading.humidity.toStringAsFixed(1)}%',
                    Icons.water_drop,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'pH',
                    reading.ph.toStringAsFixed(1),
                    Icons.science,
                    Colors.purple,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Moisture',
                    '${reading.moisture.toStringAsFixed(1)}%',
                    Icons.opacity,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Nitrogen',
                    '${reading.nitrogen.toStringAsFixed(1)} ppm',
                    Icons.local_florist,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'P & K',
                    '${reading.phosphorus.toStringAsFixed(1)}/${reading.potassium.toStringAsFixed(1)} ppm',
                    Icons.eco,
                    Colors.brown,
                  ),
                ),
              ],
            ),
            if (reading.location != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    reading.location!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getHealthColor() {
    // Simple health assessment based on pH and moisture
    if (reading.ph >= 6.0 && reading.ph <= 7.5 && 
        reading.moisture >= 30 && reading.moisture <= 70) {
      return Colors.green;
    } else if (reading.ph >= 5.5 && reading.ph <= 8.0 && 
               reading.moisture >= 20 && reading.moisture <= 80) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String _getHealthStatus() {
    final color = _getHealthColor();
    if (color == Colors.green) return 'Good';
    if (color == Colors.orange) return 'Fair';
    return 'Poor';
  }
}

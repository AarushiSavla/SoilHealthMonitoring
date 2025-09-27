import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/sensor_reading.dart';

class CsvExporter {
  static Future<void> exportReadings(List<SensorReading> readings) async {
    try {
      // Create CSV data
      List<List<dynamic>> csvData = [
        [
          'Timestamp',
          'Temperature (°C)',
          'Humidity (%)',
          'pH',
          'Moisture (%)',
          'Nitrogen (ppm)',
          'Phosphorus (ppm)',
          'Potassium (ppm)',
          'Location',
        ],
      ];

      for (final reading in readings) {
        csvData.add([
          DateFormat('yyyy-MM-dd HH:mm:ss').format(reading.timestamp),
          reading.temperature,
          reading.humidity,
          reading.ph,
          reading.moisture,
          reading.nitrogen,
          reading.phosphorus,
          reading.potassium,
          reading.location ?? '',
        ]);
      }

      // Convert to CSV string
      String csvString = const ListToCsvConverter().convert(csvData);

      // Get directory and create file
      Directory? directory = await getExternalStorageDirectory();

      final String fileName = 'soil_readings_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      final File file = File('${directory?.path}/$fileName');

      // Write to file
      await file.writeAsString(csvString);

      print('CSV exported to: ${file.path}');
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }

  static Future<String> generateCsvString(List<SensorReading> readings) async {
    try {
      List<List<dynamic>> csvData = [
        [
          'Timestamp',
          'Temperature (°C)',
          'Humidity (%)',
          'pH',
          'Moisture (%)',
          'Nitrogen (ppm)',
          'Phosphorus (ppm)',
          'Potassium (ppm)',
          'Location',
        ],
      ];

      for (final reading in readings) {
        csvData.add([
          DateFormat('yyyy-MM-dd HH:mm:ss').format(reading.timestamp),
          reading.temperature,
          reading.humidity,
          reading.ph,
          reading.moisture,
          reading.nitrogen,
          reading.phosphorus,
          reading.potassium,
          reading.location ?? '',
        ]);
      }

      return const ListToCsvConverter().convert(csvData);
    } catch (e) {
      throw Exception('Failed to generate CSV string: $e');
    }
  }

  static Future<void> exportFilteredReadings(
    List<SensorReading> readings,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final filteredReadings = readings.where((reading) {
      return reading.timestamp.isAfter(startDate.subtract(const Duration(days: 1))) &&
          reading.timestamp.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    await exportReadings(filteredReadings);
  }

  // Function signature as requested in prompt
  static Future<String> exportReadingsToCsv(List<SensorReading> readings, String filename) async {
    try {
      // Create CSV data
      List<List<dynamic>> csvData = [
        [
          'Timestamp',
          'Temperature (°C)',
          'Humidity (%)',
          'pH',
          'Moisture (%)',
          'Nitrogen (ppm)',
          'Phosphorus (ppm)',
          'Potassium (ppm)',
          'Location',
        ],
      ];

      for (final reading in readings) {
        csvData.add([
          DateFormat('yyyy-MM-dd HH:mm:ss').format(reading.timestamp),
          reading.temperature,
          reading.humidity,
          reading.ph,
          reading.moisture,
          reading.nitrogen,
          reading.phosphorus,
          reading.potassium,
          reading.location ?? '',
        ]);
      }

      // Convert to CSV string
      String csvString = const ListToCsvConverter().convert(csvData);

      // Get directory and create file
      Directory? directory = await getExternalStorageDirectory();

      final File file = File('${directory?.path}/$filename');

      // Write to file
      await file.writeAsString(csvString);

      print('CSV exported to: ${file.path}');
      return file.path; // Return file path as requested
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }
}

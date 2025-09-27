import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/sensor_reading.dart';
import '../utils/constants.dart';

class ApiService {
  final String baseUrl;
  
  // Constructor with baseUrl parameter
  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? Constants.firebaseFunctionEndpoint;
  
  // Legacy static properties for backward compatibility
  static const String _legacyBaseUrl = 'https://api.soilmonitor.com/v1';
  String? get _apiKey => dotenv.env['API_KEY'];

  Future<List<SensorReading>> fetchSensorData({
    String? deviceId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      };

      final Map<String, String> queryParams = {};
      if (deviceId != null) queryParams['device_id'] = deviceId;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final Uri uri = Uri.parse('$_legacyBaseUrl/sensor-data').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((item) => SensorReading.fromMap(item)).toList();
      } else {
        throw Exception('Failed to fetch sensor data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> getRecommendations({
    required double ph,
    required double nitrogen,
    required double phosphorus,
    required double potassium,
    required double moisture,
  }) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      };

      final Map<String, dynamic> body = {
        'ph': ph,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
        'moisture': moisture,
      };

      final response = await http.post(
        Uri.parse('$_legacyBaseUrl/recommendations'),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get recommendations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<bool> sendAlert({
    required String type,
    required String message,
    required String deviceId,
  }) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      };

      final Map<String, dynamic> body = {
        'type': type,
        'message': message,
        'device_id': deviceId,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$_legacyBaseUrl/alerts'),
        headers: headers,
        body: json.encode(body),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getWeatherData({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      };

      final response = await http.get(
        Uri.parse('$_legacyBaseUrl/weather?lat=$latitude&lon=$longitude'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch weather data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  // Cloud Function proxy methods for AI-powered features
  Future<Map<String, dynamic>> requestFinalReport(Map<String, dynamic> payload) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      final response = await http.post(
        Uri.parse('$baseUrl/generateReport'),
        headers: headers,
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to generate final report: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<Map<String, dynamic>> requestRecommendation(Map<String, dynamic> payload) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      final response = await http.post(
        Uri.parse('$baseUrl/generateRecommendation'),
        headers: headers,
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to get recommendations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
}

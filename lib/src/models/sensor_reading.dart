import 'package:cloud_firestore/cloud_firestore.dart';

class SensorReading {
  final String id;
  final double temperature;
  final double humidity;
  final double ph;
  final double moisture; // Also accessible as soilMoisture for backward compatibility
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final DateTime timestamp;
  final String? location;
  final Map<String, dynamic>? additionalData; // Also accessible as extras for backward compatibility

  SensorReading({
    required this.id,
    required this.temperature,
    required this.humidity,
    required this.ph,
    required this.moisture,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.timestamp,
    this.location,
    this.additionalData,
  });

  factory SensorReading.fromMap(Map<String, dynamic> map) {
    return SensorReading(
      id: map['id'] ?? '',
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      ph: (map['ph'] ?? 0.0).toDouble(),
      moisture: (map['moisture'] ?? 0.0).toDouble(),
      nitrogen: (map['nitrogen'] ?? 0.0).toDouble(),
      phosphorus: (map['phosphorus'] ?? 0.0).toDouble(),
      potassium: (map['potassium'] ?? 0.0).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      location: map['location'],
      additionalData: map['additionalData'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'temperature': temperature,
      'humidity': humidity,
      'ph': ph,
      'moisture': moisture,
      'nitrogen': nitrogen,
      'phosphorus': phosphorus,
      'potassium': potassium,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'location': location,
      'additionalData': additionalData,
    };
  }

  SensorReading copyWith({
    String? id,
    double? temperature,
    double? humidity,
    double? ph,
    double? moisture,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    DateTime? timestamp,
    String? location,
    Map<String, dynamic>? additionalData,
  }) {
    return SensorReading(
      id: id ?? this.id,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      ph: ph ?? this.ph,
      moisture: moisture ?? this.moisture,
      nitrogen: nitrogen ?? this.nitrogen,
      phosphorus: phosphorus ?? this.phosphorus,
      potassium: potassium ?? this.potassium,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  // Backward compatibility getters
  double get soilMoisture => moisture;
  Map<String, dynamic>? get extras => additionalData;

  // Factory method for Firestore DocumentSnapshot
  factory SensorReading.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SensorReading(
      id: doc.id,
      temperature: (data['temperature'] ?? 0.0).toDouble(),
      humidity: (data['humidity'] ?? 0.0).toDouble(),
      ph: (data['ph'] ?? 0.0).toDouble(),
      moisture: (data['moisture'] ?? data['soilMoisture'] ?? 0.0).toDouble(),
      nitrogen: (data['nitrogen'] ?? 0.0).toDouble(),
      phosphorus: (data['phosphorus'] ?? 0.0).toDouble(),
      potassium: (data['potassium'] ?? 0.0).toDouble(),
      timestamp: data['timestamp'] is Timestamp 
          ? (data['timestamp'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['timestamp'] ?? 0),
      location: data['location'],
      additionalData: data['additionalData'] ?? data['extras'],
    );
  }
}

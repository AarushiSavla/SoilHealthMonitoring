import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/sensor_reading.dart';
import '../utils/constants.dart';

class FirestoreService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String farmId;
  List<SensorReading> _readings = [];
  bool _isLoading = false;

  FirestoreService({String? farmId}) : farmId = farmId ?? Constants.defaultFarmId;

  List<SensorReading> get readings => _readings;
  bool get isLoading => _isLoading;

  // Helper method to get collection reference
  CollectionReference get _sensorReadingsRef => 
      _firestore.collection(Constants.farmsCollection).doc(farmId).collection(Constants.sensorReadingsCollection);

  Future<void> addReading(SensorReading reading) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _sensorReadingsRef.doc(reading.id).set(reading.toMap());

      _readings.add(reading);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding reading: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReadings() async {
    try {
      _isLoading = true;
      notifyListeners();

      final QuerySnapshot snapshot = await _sensorReadingsRef
          .orderBy('timestamp', descending: true)
          .get();

      _readings = snapshot.docs
          .map((doc) => SensorReading.fromFirestore(doc))
          .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching readings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Real-time stream for latest reading
  Stream<SensorReading?> latestReadingStream() {
    return _sensorReadingsRef
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return SensorReading.fromFirestore(snapshot.docs.first);
          }
          return null;
        });
  }

  // Real-time stream for live readings with limit
  Stream<List<SensorReading>> liveReadingsStream({int limit = 50}) {
    return _sensorReadingsRef
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SensorReading.fromFirestore(doc))
            .toList());
  }

  Future<void> updateReading(String id, SensorReading reading) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _sensorReadingsRef.doc(id).update(reading.toMap());

      final index = _readings.indexWhere((r) => r.id == id);
      if (index != -1) {
        _readings[index] = reading;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating reading: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteReading(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _sensorReadingsRef.doc(id).delete();

      _readings.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting reading: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Paginated readings with filters
  Future<List<SensorReading>> fetchPagedReadings({
    DocumentSnapshot? lastDoc,
    int pageSize = 25,
    DateTime? from,
    DateTime? to,
    Map<String, dynamic> filters = const {},
  }) async {
    try {
      Query query = _sensorReadingsRef.orderBy('timestamp', descending: true);

      // Apply date filters
      if (from != null) {
        query = query.where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
      }
      if (to != null) {
        query = query.where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(to));
      }

      // Apply additional filters
      filters.forEach((key, value) {
        if (value != null) {
          query = query.where(key, isEqualTo: value);
        }
      });

      // Apply pagination
      if (lastDoc != null) {
        query = query.startAfterDocument(lastDoc);
      }
      query = query.limit(pageSize);

      final QuerySnapshot snapshot = await query.get();
      return snapshot.docs.map((doc) => SensorReading.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching paged readings: $e');
      return [];
    }
  }

  // Add simulated reading for development/testing
  Future<void> addSimulatedReading(SensorReading reading) async {
    try {
      // Generate realistic random values if not provided
      final simulatedReading = SensorReading(
        id: reading.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : reading.id,
        temperature: reading.temperature == 0 ? (15 + (Random().nextDouble() * 20)) : reading.temperature,
        humidity: reading.humidity == 0 ? (30 + (Random().nextDouble() * 40)) : reading.humidity,
        ph: reading.ph == 0 ? (5.5 + (Random().nextDouble() * 2.5)) : reading.ph,
        moisture: reading.moisture == 0 ? (20 + (Random().nextDouble() * 60)) : reading.moisture,
        nitrogen: reading.nitrogen == 0 ? (50 + (Random().nextDouble() * 200)) : reading.nitrogen,
        phosphorus: reading.phosphorus == 0 ? (20 + (Random().nextDouble() * 100)) : reading.phosphorus,
        potassium: reading.potassium == 0 ? (100 + (Random().nextDouble() * 300)) : reading.potassium,
        timestamp: reading.timestamp,
        location: reading.location ?? 'Simulated Location',
        additionalData: reading.additionalData ?? {'simulated': true, 'ec': 1.2 + (Random().nextDouble() * 0.8)},
      );

      await addReading(simulatedReading);
    } catch (e) {
      debugPrint('Error adding simulated reading: $e');
    }
  }

  // Backward compatibility method
  Stream<List<SensorReading>> getReadingsStream() {
    return liveReadingsStream();
  }
}

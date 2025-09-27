import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../widgets/reading_tile.dart';
import '../models/sensor_reading.dart';
import '../utils/constants.dart';

class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirestoreService>().fetchReadings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: () => _simulateReading(context),
            tooltip: 'Simulate Reading',
          ),
        ],
      ),
      body: Consumer<FirestoreService>(
        builder: (context, firestoreService, child) {
          return StreamBuilder<SensorReading?>(
            stream: firestoreService.latestReadingStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final latestReading = snapshot.data;
              if (latestReading == null) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.sensors_off,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No sensor readings available',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => firestoreService.fetchReadings(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Last updated info
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.update, color: Colors.green),
                              const SizedBox(width: 8),
                              Text(
                                'Last updated: ${_getRelativeTime(latestReading.timestamp)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Latest reading dashboard
                      _buildLatestReadingDashboard(latestReading),
                      
                      const SizedBox(height: 20),
                      
                      // Live readings stream
                      const Text(
                        'Recent Readings',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      StreamBuilder<List<SensorReading>>(
                        stream: firestoreService.liveReadingsStream(limit: 10),
                        builder: (context, streamSnapshot) {
                          if (streamSnapshot.hasData && streamSnapshot.data!.isNotEmpty) {
                            return Column(
                              children: streamSnapshot.data!.map((reading) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: ReadingTile(reading: reading),
                                );
                              }).toList(),
                            );
                          }
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddReadingDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddReadingDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final temperatureController = TextEditingController();
    final humidityController = TextEditingController();
    final phController = TextEditingController();
    final moistureController = TextEditingController();
    final nitrogenController = TextEditingController();
    final phosphorusController = TextEditingController();
    final potassiumController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Reading'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: temperatureController,
                  decoration: const InputDecoration(labelText: 'Temperature (°C)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: humidityController,
                  decoration: const InputDecoration(labelText: 'Humidity (%)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: phController,
                  decoration: const InputDecoration(labelText: 'pH'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: moistureController,
                  decoration: const InputDecoration(labelText: 'Moisture (%)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: nitrogenController,
                  decoration: const InputDecoration(labelText: 'Nitrogen (ppm)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: phosphorusController,
                  decoration: const InputDecoration(labelText: 'Phosphorus (ppm)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                TextFormField(
                  controller: potassiumController,
                  decoration: const InputDecoration(labelText: 'Potassium (ppm)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                // Add reading logic here
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  String _getRelativeTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return DateFormat('MMM dd, HH:mm').format(timestamp);
    }
  }

  Widget _buildLatestReadingDashboard(SensorReading reading) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Reading',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Temperature',
                    '${reading.temperature.toStringAsFixed(1)}°C',
                    Icons.thermostat,
                    Colors.red,
                    reading.temperature,
                    Constants.optimalTemperatureMin,
                    Constants.optimalTemperatureMax,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'Humidity',
                    '${reading.humidity.toStringAsFixed(1)}%',
                    Icons.water_drop,
                    Colors.blue,
                    reading.humidity,
                    Constants.minHumidity,
                    Constants.maxHumidity,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'pH',
                    reading.ph.toStringAsFixed(1),
                    Icons.science,
                    Colors.purple,
                    reading.ph,
                    Constants.optimalPhMin,
                    Constants.optimalPhMax,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'Moisture',
                    '${reading.moisture.toStringAsFixed(1)}%',
                    Icons.opacity,
                    Colors.green,
                    reading.moisture,
                    Constants.optimalMoistureMin,
                    Constants.optimalMoistureMax,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Nitrogen',
                    '${reading.nitrogen.toStringAsFixed(1)} ppm',
                    Icons.local_florist,
                    Colors.orange,
                    reading.nitrogen,
                    50,
                    250,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'P & K',
                    '${reading.phosphorus.toStringAsFixed(1)}/${reading.potassium.toStringAsFixed(1)} ppm',
                    Icons.eco,
                    Colors.brown,
                    (reading.phosphorus + reading.potassium) / 2,
                    50,
                    300,
                  ),
                ),
              ],
            ),
            // EC if available
            if (reading.additionalData?['ec'] != null) ...[
              const SizedBox(height: 12),
              _buildMetricCard(
                'EC',
                '${reading.additionalData!['ec'].toStringAsFixed(2)} mS/cm',
                Icons.electrical_services,
                Colors.indigo,
                reading.additionalData!['ec'].toDouble(),
                0.5,
                3.0,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color color,
    double currentValue,
    double minValue,
    double maxValue,
  ) {
    final progress = ((currentValue - minValue) / (maxValue - minValue)).clamp(0.0, 1.0);
    final isOptimal = progress >= 0.3 && progress <= 0.8;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOptimal ? color.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOptimal ? color : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isOptimal ? color : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              isOptimal ? color : Colors.grey[400]!,
            ),
          ),
        ],
      ),
    );
  }

  void _simulateReading(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();
    final simulatedReading = SensorReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      temperature: 0, // Will be filled by addSimulatedReading
      humidity: 0,
      ph: 0,
      moisture: 0,
      nitrogen: 0,
      phosphorus: 0,
      potassium: 0,
      timestamp: DateTime.now(),
    );
    
    firestoreService.addSimulatedReading(simulatedReading);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulated reading added successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

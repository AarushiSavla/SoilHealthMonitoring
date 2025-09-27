import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'live_screen.dart';
import 'past_screen.dart';
import 'report_screen.dart';
import 'recommendation_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soil Monitor'),
        actions: [
          Consumer<AuthService>(
            builder: (context, authService, child) {
              return IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => authService.signOut(),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                    context,
                    'Live Data',
                    Icons.sensors,
                    Colors.blue,
                    () => Navigator.pushNamed(context, '/live'),
                  ),
                  _buildDashboardCard(
                    context,
                    'Past Data',
                    Icons.history,
                    Colors.green,
                    () => Navigator.pushNamed(context, '/past'),
                  ),
                  _buildDashboardCard(
                    context,
                    'Final Report',
                    Icons.assessment,
                    Colors.orange,
                    () => Navigator.pushNamed(context, '/report'),
                  ),
                  _buildDashboardCard(
                    context,
                    'Recommendations',
                    Icons.lightbulb,
                    Colors.purple,
                    () => Navigator.pushNamed(context, '/recommendations'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Consumer<FirestoreService>(
              builder: (context, firestoreService, child) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Latest Reading',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (firestoreService.readings.isNotEmpty)
                          _buildLatestReading(firestoreService.readings.first)
                        else
                          const Text('No readings available'),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: color.withOpacity(0.1),
        highlightColor: color.withOpacity(0.05),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLatestReading(dynamic reading) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Temperature: ${reading.temperature.toStringAsFixed(1)}°C'),
            Text('Humidity: ${reading.humidity.toStringAsFixed(1)}%'),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('pH: ${reading.ph.toStringAsFixed(1)}'),
            Text('Moisture: ${reading.moisture.toStringAsFixed(1)}%'),
          ],
        ),
      ],
    );
  }
}

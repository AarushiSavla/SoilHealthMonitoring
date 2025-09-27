import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';
import '../models/sensor_reading.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _recommendations;
  bool _isLoading = false;
  bool _isOfflineMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _getRecommendations,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Recommendations',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _getRecommendations,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Get Recommendations',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _buildRecommendationsContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_recommendations == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Tap "Get Recommendations" to see AI suggestions',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Offline mode indicator
          if (_isOfflineMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.orange[800]),
                  const SizedBox(width: 8),
                  Text(
                    'Heuristic (offline) — caution',
                    style: TextStyle(
                      color: Colors.orange[800],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          
          // Identified Deficiencies
          _buildDeficienciesSection(),
          const SizedBox(height: 16),
          
          // Fertilizer Recommendations
          _buildFertilizerRecommendationsSection(),
          const SizedBox(height: 16),
          
          // Step-by-Step Guide
          _buildStepByStepGuideSection(),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getRecommendations() async {
    final firestoreService = context.read<FirestoreService>();
    
    if (firestoreService.readings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sensor readings available for recommendations')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _isOfflineMode = false;
    });

    try {
      final latestReading = firestoreService.readings.first;
      
      // Build payload with current reading + crop context
      final payload = {
        'current_reading': latestReading.toMap(),
        'crop_context': 'Chili', // Default crop context
      };

      // Call AI service
      final response = await _apiService.requestRecommendation(payload);
      
      setState(() {
        _isLoading = false;
        if (response['success'] == true) {
          _recommendations = response['data'];
          _isOfflineMode = false;
        } else {
          throw Exception('API returned unsuccessful response');
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      // Fallback to local heuristic when API is unreachable
      final latestReading = firestoreService.readings.first;
      final heuristicRecommendations = _generateHeuristicRecommendations(latestReading);
      
      setState(() {
        _recommendations = heuristicRecommendations;
        _isOfflineMode = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Using heuristic recommendations: $e')),
      );
    }
  }

  Map<String, dynamic> _generateHeuristicRecommendations(SensorReading reading) {
    final List<String> deficiencies = [];
    final List<Map<String, dynamic>> fertilizerRecommendations = [];
    final List<String> stepByStepGuide = [];

    // Local heuristic logic
    if (reading.ph < 5.5) {
      deficiencies.add('acidic');
      fertilizerRecommendations.add({
        'name': 'Lime',
        'purpose': 'Increase pH levels',
        'application_rate_kg_per_hectare': 1.5,
      });
    }

    if (reading.nitrogen < 100) {
      deficiencies.add('low nitrogen');
      fertilizerRecommendations.add({
        'name': 'Urea',
        'purpose': 'Increase nitrogen levels',
        'application_rate_kg_per_hectare': 2.0,
      });
    }

    if (reading.phosphorus < 50) {
      deficiencies.add('low phosphorus');
      fertilizerRecommendations.add({
        'name': 'DAP (Diammonium Phosphate)',
        'purpose': 'Increase phosphorus levels',
        'application_rate_kg_per_hectare': 1.0,
      });
    }

    if (reading.potassium < 150) {
      deficiencies.add('low potassium');
      fertilizerRecommendations.add({
        'name': 'Muriate of Potash',
        'purpose': 'Increase potassium levels',
        'application_rate_kg_per_hectare': 1.5,
      });
    }

    if (reading.moisture < 30) {
      deficiencies.add('low moisture');
    }

    // Generate conservative step-by-step guide
    stepByStepGuide.addAll([
      '1. Test soil pH and nutrient levels before application',
      '2. Apply fertilizers in small quantities as recommended',
      '3. Water the soil thoroughly after fertilizer application',
      '4. Monitor plant growth and soil conditions weekly',
      '5. Re-test soil after 2-3 weeks to assess improvement',
    ]);

    return {
      'identified_deficiencies': deficiencies,
      'fertilizer_recommendations': fertilizerRecommendations,
      'step_by_step_guide': stepByStepGuide,
    };
  }

  Widget _buildDeficienciesSection() {
    final deficiencies = _recommendations?['identified_deficiencies'] as List<dynamic>? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: Colors.red, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Identified Deficiencies',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (deficiencies.isEmpty)
              const Text('No deficiencies identified')
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: deficiencies.map((deficiency) => 
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 8, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(child: Text(deficiency.toString())),
                      ],
                    ),
                  ),
                ).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFertilizerRecommendationsSection() {
    final recommendations = _recommendations?['fertilizer_recommendations'] as List<dynamic>? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_florist, color: Colors.orange, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Fertilizer Recommendations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (recommendations.isEmpty)
              const Text('No fertilizer recommendations')
            else
              Column(
                children: recommendations.map((rec) {
                  final Map<String, dynamic> fertilizer = rec as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fertilizer['name']?.toString() ?? 'Unknown',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Purpose: ${fertilizer['purpose']?.toString() ?? 'N/A'}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            'Rate: ${fertilizer['application_rate_kg_per_hectare']?.toString() ?? 'N/A'} kg/hectare',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepByStepGuideSection() {
    final steps = _recommendations?['step_by_step_guide'] as List<dynamic>? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.list_alt, color: Colors.green, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Step-by-Step Guide',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (steps.isEmpty)
              const Text('No step-by-step guide available')
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: steps.map((step) => 
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(width: 8),
                        Expanded(child: Text(step.toString())),
                      ],
                    ),
                  ),
                ).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

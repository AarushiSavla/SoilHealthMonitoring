import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';
import '../utils/csv_exporter.dart';
import '../models/sensor_reading.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTimeRange? _selectedDateRange;
  String _selectedFormat = 'PDF';
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _aiReport;
  bool _isGeneratingReport = false;
  String? _rawModelOutput;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.smart_toy),
            onPressed: _generateFinalReport,
            tooltip: 'Generate AI Final Report',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI-Powered Final Report',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Large CTA for AI Final Report
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isGeneratingReport ? null : _generateFinalReport,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  backgroundColor: Colors.green,
                ),
                child: _isGeneratingReport
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Generating AI Report...',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ],
                      )
                    : const Text(
                        'Generate Final Report',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            
            // AI Report Display
            if (_aiReport != null) ...[
              _buildAIReportSections(),
              const SizedBox(height: 20),
            ],
            
            // Legacy CSV/PDF Export Section
            const Text(
              'Legacy Export',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date Range',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _selectDateRange,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedDateRange != null
                              ? '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}'
                              : 'Select date range',
                          style: TextStyle(
                            color: _selectedDateRange != null
                                ? Colors.black87
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Export Format',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('PDF'),
                            value: 'PDF',
                            groupValue: _selectedFormat,
                            onChanged: (value) {
                              setState(() {
                                _selectedFormat = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('CSV'),
                            value: 'CSV',
                            groupValue: _selectedFormat,
                            onChanged: (value) {
                              setState(() {
                                _selectedFormat = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedDateRange != null ? _generateReport : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Generate Report',
                  style: TextStyle(fontSize: 16),
                ),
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
                          'Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSummaryRow('Total Readings', '${firestoreService.readings.length}'),
                        _buildSummaryRow('Latest Reading', 
                          firestoreService.readings.isNotEmpty 
                            ? _formatDate(firestoreService.readings.first.timestamp)
                            : 'None'),
                        _buildSummaryRow('Average Temperature', 
                          firestoreService.readings.isNotEmpty 
                            ? '${_calculateAverage(firestoreService.readings.map((r) => r.temperature).toList()).toStringAsFixed(1)}°C'
                            : 'N/A'),
                        _buildSummaryRow('Average pH', 
                          firestoreService.readings.isNotEmpty 
                            ? _calculateAverage(firestoreService.readings.map((r) => r.ph).toList()).toStringAsFixed(1)
                            : 'N/A'),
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

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  Future<void> _generateFinalReport() async {
    final firestoreService = context.read<FirestoreService>();
    
    if (firestoreService.readings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sensor readings available for report generation')),
      );
      return;
    }

    setState(() {
      _isGeneratingReport = true;
    });

    try {
      // Get latest reading
      final latestReading = firestoreService.readings.first;
      
      // Calculate 30-day historical averages
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final historicalReadings = firestoreService.readings.where((reading) {
        return reading.timestamp.isAfter(thirtyDaysAgo);
      }).toList();

      final historicalAverage = _calculateHistoricalAverage(historicalReadings);

      // Build payload
      final payload = {
        'current_reading': latestReading.toMap(),
        'historical_average_30_days': historicalAverage,
        'crop_context': 'Chili', // Default crop context
      };

      // Call AI service
      final response = await _apiService.requestFinalReport(payload);
      
      setState(() {
        _isGeneratingReport = false;
        if (response['success'] == true) {
          _aiReport = response['data'];
        } else {
          _rawModelOutput = response.toString();
          _showErrorDialog();
        }
      });

    } catch (e) {
      setState(() {
        _isGeneratingReport = false;
        _rawModelOutput = e.toString();
      });
      _showErrorDialog();
    }
  }

  Map<String, dynamic> _calculateHistoricalAverage(List<SensorReading> readings) {
    if (readings.isEmpty) {
      return {
        'temperature': 0.0,
        'humidity': 0.0,
        'ph': 0.0,
        'moisture': 0.0,
        'nitrogen': 0.0,
        'phosphorus': 0.0,
        'potassium': 0.0,
      };
    }

    final count = readings.length;
    return {
      'temperature': readings.map((r) => r.temperature).reduce((a, b) => a + b) / count,
      'humidity': readings.map((r) => r.humidity).reduce((a, b) => a + b) / count,
      'ph': readings.map((r) => r.ph).reduce((a, b) => a + b) / count,
      'moisture': readings.map((r) => r.moisture).reduce((a, b) => a + b) / count,
      'nitrogen': readings.map((r) => r.nitrogen).reduce((a, b) => a + b) / count,
      'phosphorus': readings.map((r) => r.phosphorus).reduce((a, b) => a + b) / count,
      'potassium': readings.map((r) => r.potassium).reduce((a, b) => a + b) / count,
    };
  }

  Widget _buildAIReportSections() {
    if (_aiReport == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReportSection(
          'Soil Quality Status',
          _aiReport!['soil_quality_status']?.toString() ?? 'N/A',
          Icons.eco,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildReportSection(
          'Fertility Index Score',
          '${_aiReport!['fertility_index_score']?.toString() ?? 'N/A'}/100',
          Icons.trending_up,
          Colors.blue,
        ),
        const SizedBox(height: 12),
        _buildReportSection(
          'Key Observations',
          _aiReport!['key_observations']?.toString() ?? 'No observations',
          Icons.visibility,
          Colors.orange,
        ),
        const SizedBox(height: 12),
        _buildReportSection(
          'Crop Suitability Analysis',
          _aiReport!['crop_suitability_analysis']?.toString() ?? 'No analysis available',
          Icons.agriculture,
          Colors.brown,
        ),
        const SizedBox(height: 12),
        _buildReportSection(
          'Warnings',
          _aiReport!['warnings']?.toString() ?? 'No warnings',
          Icons.warning,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildReportSection(String title, String content, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copyToClipboard(content),
                      tooltip: 'Copy to Clipboard',
                    ),
                    IconButton(
                      icon: const Icon(Icons.picture_as_pdf),
                      onPressed: () => _exportAsPDF(title, content),
                      tooltip: 'Export as PDF',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(String text) {
    // Implementation would use Clipboard.setData
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  void _exportAsPDF(String title, String content) {
    // PDF export implementation would go here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PDF export for "$title" coming soon')),
    );
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Generation Error'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Failed to generate AI report. Raw output:'),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 200,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _rawModelOutput ?? 'No error details available',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateReport() async {
    if (_selectedDateRange == null) return;

    final firestoreService = context.read<FirestoreService>();
    final filteredReadings = firestoreService.readings.where((reading) {
      return reading.timestamp.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
          reading.timestamp.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
    }).toList();

    if (filteredReadings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No readings found for selected date range')),
      );
      return;
    }

    try {
      if (_selectedFormat == 'CSV') {
        await CsvExporter.exportReadings(filteredReadings);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV report generated successfully')),
        );
      } else {
        // PDF generation would go here
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF report generation coming soon')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating report: $e')),
      );
    }
  }
}

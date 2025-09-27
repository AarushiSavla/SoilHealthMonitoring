import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../widgets/reading_tile.dart';
import '../models/sensor_reading.dart';
import '../utils/csv_exporter.dart';

class PastScreen extends StatefulWidget {
  const PastScreen({super.key});

  @override
  State<PastScreen> createState() => _PastScreenState();
}

class _PastScreenState extends State<PastScreen> {
  DateTimeRange? _selectedDateRange;
  List<SensorReading> _readings = [];
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _hasMoreData = true;
  Map<String, dynamic> _filters = {};
  
  // Filter controllers
  final TextEditingController _phMinController = TextEditingController();
  final TextEditingController _phMaxController = TextEditingController();
  final TextEditingController _moistureMinController = TextEditingController();
  final TextEditingController _moistureMaxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _phMinController.dispose();
    _phMaxController.dispose();
    _moistureMinController.dispose();
    _moistureMaxController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _readings.clear();
      _lastDocument = null;
      _hasMoreData = true;
    });

    await _loadMoreData();
  }

  Future<void> _loadMoreData() async {
    if (_isLoading || !_hasMoreData) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final firestoreService = context.read<FirestoreService>();
      final newReadings = await firestoreService.fetchPagedReadings(
        lastDoc: _lastDocument,
        pageSize: 25,
        from: _selectedDateRange?.start,
        to: _selectedDateRange?.end,
        filters: _filters,
      );

      setState(() {
        _readings.addAll(newReadings);
        _hasMoreData = newReadings.length == 25; // If we got less than pageSize, no more data
        _isLoading = false;
      });

      // Update last document for pagination
      if (newReadings.isNotEmpty) {
        // This would need to be implemented in FirestoreService to return the last document
        // For now, we'll use a simple approach
        _lastDocument = null; // Reset for next page
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Past Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFiltersDialog,
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter summary
          if (_selectedDateRange != null || _filters.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_selectedDateRange != null)
                    Text(
                      'Date Range: ${_formatDate(_selectedDateRange!.start)} to ${_formatDate(_selectedDateRange!.end)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  if (_filters.isNotEmpty)
                    Text(
                      'Filters: ${_filters.entries.map((e) => '${e.key}: ${e.value}').join(', ')}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
          
          // DataTable
          Expanded(
            child: _readings.isEmpty && !_isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No readings found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadInitialData,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Timestamp')),
                                DataColumn(label: Text('Temp (°C)')),
                                DataColumn(label: Text('Humidity (%)')),
                                DataColumn(label: Text('pH')),
                                DataColumn(label: Text('Moisture (%)')),
                                DataColumn(label: Text('N (ppm)')),
                                DataColumn(label: Text('P (ppm)')),
                                DataColumn(label: Text('K (ppm)')),
                                DataColumn(label: Text('Location')),
                              ],
                              rows: _readings.map((reading) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(DateFormat('MMM dd, HH:mm').format(reading.timestamp))),
                                    DataCell(Text(reading.temperature.toStringAsFixed(1))),
                                    DataCell(Text(reading.humidity.toStringAsFixed(1))),
                                    DataCell(Text(reading.ph.toStringAsFixed(1))),
                                    DataCell(Text(reading.moisture.toStringAsFixed(1))),
                                    DataCell(Text(reading.nitrogen.toStringAsFixed(1))),
                                    DataCell(Text(reading.phosphorus.toStringAsFixed(1))),
                                    DataCell(Text(reading.potassium.toStringAsFixed(1))),
                                    DataCell(Text(reading.location ?? 'N/A')),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        
                        // Pagination controls
                        if (_hasMoreData || _readings.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Showing ${_readings.length} readings'),
                                Row(
                                  children: [
                                    if (_isLoading)
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    else if (_hasMoreData)
                                      ElevatedButton(
                                        onPressed: _loadMoreData,
                                        child: const Text('Load More'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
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
      await _loadInitialData();
    }
  }

  void _showFiltersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Readings'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phMinController,
                      decoration: const InputDecoration(
                        labelText: 'pH Min',
                        hintText: 'e.g., 5.5',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _phMaxController,
                      decoration: const InputDecoration(
                        labelText: 'pH Max',
                        hintText: 'e.g., 7.5',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _moistureMinController,
                      decoration: const InputDecoration(
                        labelText: 'Moisture Min (%)',
                        hintText: 'e.g., 30',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _moistureMaxController,
                      decoration: const InputDecoration(
                        labelText: 'Moisture Max (%)',
                        hintText: 'e.g., 70',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _phMinController.clear();
              _phMaxController.clear();
              _moistureMinController.clear();
              _moistureMaxController.clear();
              setState(() {
                _filters.clear();
              });
              Navigator.pop(context);
              _loadInitialData();
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _filters.clear();
                if (_phMinController.text.isNotEmpty) {
                  _filters['ph_min'] = double.tryParse(_phMinController.text);
                }
                if (_phMaxController.text.isNotEmpty) {
                  _filters['ph_max'] = double.tryParse(_phMaxController.text);
                }
                if (_moistureMinController.text.isNotEmpty) {
                  _filters['moisture_min'] = double.tryParse(_moistureMinController.text);
                }
                if (_moistureMaxController.text.isNotEmpty) {
                  _filters['moisture_max'] = double.tryParse(_moistureMaxController.text);
                }
              });
              Navigator.pop(context);
              _loadInitialData();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    if (_readings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to export')),
      );
      return;
    }

    try {
      final fileName = 'soil_readings_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      await CsvExporter.exportReadingsToCsv(_readings, fileName);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data exported to $fileName')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

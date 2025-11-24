import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/measurement.dart';
import '../providers/measurement_provider.dart';
import '../services/export_service.dart';
import 'measurement_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _sortBy = 'date';
  String _filterSpecies = 'all';

  @override
  void initState() {
    super.initState();
    context.read<MeasurementProvider>().loadAllMeasurements();
  }

  List<Measurement> _getFilteredMeasurements(List<Measurement> measurements) {
    var filtered = measurements;

    // Filter by species
    if (_filterSpecies != 'all') {
      filtered = filtered.where((m) => m.species == _filterSpecies).toList();
    }

    // Sort
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'date':
          return b.timestamp.compareTo(a.timestamp);
        case 'area':
          return b.leafAreaCm2.compareTo(a.leafAreaCm2);
        case 'confidence':
          return b.confidenceScore.compareTo(a.confidenceScore);
        default:
          return 0;
      }
    });

    return filtered;
  }

  Future<void> _exportData() async {
    final provider = context.read<MeasurementProvider>();
    final exportService = ExportService();

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await exportService.shareCSV(provider.measurements);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data exported successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MeasurementProvider>();
    final measurements = _getFilteredMeasurements(provider.measurements);
    
    // Get unique species for filter
    final species = provider.measurements
        .map((m) => m.species)
        .where((s) => s != null && s.isNotEmpty)
        .toSet()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurement History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: measurements.isEmpty ? null : _exportData,
            tooltip: 'Export to CSV',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort by',
            onSelected: (value) {
              setState(() => _sortBy = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'date', child: Text('Date')),
              const PopupMenuItem(value: 'area', child: Text('Area')),
              const PopupMenuItem(value: 'confidence', child: Text('Confidence')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          if (species.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text('Filter: '),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filterSpecies == 'all',
                      onSelected: (selected) {
                        if (selected) setState(() => _filterSpecies = 'all');
                      },
                    ),
                    ...species.map((s) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(s!),
                        selected: _filterSpecies == s,
                        onSelected: (selected) {
                          if (selected) setState(() => _filterSpecies = s);
                        },
                      ),
                    )),
                  ],
                ),
              ),
            ),

          // Measurements list
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : measurements.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No measurements yet',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start by capturing a leaf',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => provider.loadAllMeasurements(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: measurements.length,
                          itemBuilder: (context, index) {
                            final measurement = measurements[index];
                            return _MeasurementCard(
                              measurement: measurement,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MeasurementDetailScreen(
                                      measurement: measurement,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  final Measurement measurement;
  final VoidCallback onTap;

  const _MeasurementCard({
    required this.measurement,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(measurement.imagePath),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${measurement.leafAreaCm2.toStringAsFixed(2)} cm²',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (measurement.species != null)
                      Text(
                        measurement.species!,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.green,
                        ),
                      ),
                    if (measurement.plantId != null)
                      Text(
                        'Plant: ${measurement.plantId}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      dateFormat.format(measurement.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.stars,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${(measurement.confidenceScore * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}


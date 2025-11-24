import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/measurement.dart';
import '../providers/measurement_provider.dart';

class MeasurementDetailScreen extends StatelessWidget {
  final Measurement measurement;

  const MeasurementDetailScreen({
    super.key,
    required this.measurement,
  });

  Future<void> _deleteMeasurement(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Measurement'),
        content: const Text('Are you sure you want to delete this measurement?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<MeasurementProvider>().deleteMeasurement(measurement.id!);
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Measurement deleted')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMMM dd, yyyy • HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurement Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteMeasurement(context),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image
            Image.file(
              File(measurement.imagePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 300,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, size: 64),
                );
              },
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main result
                  Card(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            '${measurement.leafAreaCm2.toStringAsFixed(2)} cm²',
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Leaf Area',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.stars,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Confidence: ${(measurement.confidenceScore * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Timestamp
                  Text(
                    dateFormat.format(measurement.timestamp),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Technical Details
                  Text(
                    'Technical Details',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'Leaf Area (pixels)',
                            value: measurement.leafAreaPixels.toString(),
                          ),
                          const Divider(),
                          _DetailRow(
                            label: 'Reference Area (pixels)',
                            value: measurement.referenceAreaPixels.toString(),
                          ),
                          const Divider(),
                          _DetailRow(
                            label: 'Calibration Factor',
                            value: measurement.calibrationFactor.toStringAsFixed(6),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Metadata
                  if (_hasMetadata())
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Metadata',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                if (measurement.projectId != null)
                                  _DetailRow(
                                    label: 'Project',
                                    value: measurement.projectId!,
                                  ),
                                if (measurement.plantId != null) ...[
                                  if (measurement.projectId != null) const Divider(),
                                  _DetailRow(
                                    label: 'Plant ID',
                                    value: measurement.plantId!,
                                  ),
                                ],
                                if (measurement.species != null) ...[
                                  if (measurement.projectId != null || measurement.plantId != null)
                                    const Divider(),
                                  _DetailRow(
                                    label: 'Species',
                                    value: measurement.species!,
                                  ),
                                ],
                                if (measurement.healthStatus != null) ...[
                                  if (measurement.projectId != null ||
                                      measurement.plantId != null ||
                                      measurement.species != null)
                                    const Divider(),
                                  _DetailRow(
                                    label: 'Health Status',
                                    value: measurement.healthStatus!,
                                  ),
                                ],
                                if (measurement.latitude != null &&
                                    measurement.longitude != null) ...[
                                  const Divider(),
                                  _DetailRow(
                                    label: 'Location',
                                    value:
                                        '${measurement.latitude!.toStringAsFixed(6)}, ${measurement.longitude!.toStringAsFixed(6)}',
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                  // Notes
                  if (measurement.notes != null && measurement.notes!.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          'Notes',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(measurement.notes!),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasMetadata() {
    return measurement.projectId != null ||
        measurement.plantId != null ||
        measurement.species != null ||
        measurement.healthStatus != null ||
        (measurement.latitude != null && measurement.longitude != null);
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}


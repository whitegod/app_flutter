import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../models/measurement.dart';
import '../models/project.dart';
import '../providers/measurement_provider.dart';
import '../providers/project_provider.dart';
import '../services/image_processing_service.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final ProcessingResult result;

  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.result,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _formKey = GlobalKey<FormState>();
  Project? _selectedProject;
  String? _plantId;
  String? _species;
  String? _notes;
  String? _healthStatus;
  Position? _currentPosition;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() => _currentPosition = position);
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _saveMeasurement() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    setState(() => _isSaving = true);

    final measurement = Measurement(
      imagePath: widget.imagePath,
      leafAreaCm2: widget.result.leafAreaCm2,
      leafAreaPixels: widget.result.leafAreaPixels,
      referenceAreaPixels: widget.result.referenceAreaPixels,
      calibrationFactor: widget.result.calibrationFactor,
      confidenceScore: widget.result.confidenceScore,
      timestamp: DateTime.now(),
      projectId: _selectedProject?.id,
      plantId: _plantId,
      species: _species,
      notes: _notes,
      healthStatus: _healthStatus,
      latitude: _currentPosition?.latitude,
      longitude: _currentPosition?.longitude,
    );

    try {
      await context.read<MeasurementProvider>().addMeasurement(measurement);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Measurement saved successfully')),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final projects = context.watch<ProjectProvider>().projects;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurement Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            tooltip: 'Go to Home',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Result visualization
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (widget.result.visualizedImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            widget.result.visualizedImage!,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(widget.imagePath),
                            fit: BoxFit.contain,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Main result
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${widget.result.leafAreaCm2.toStringAsFixed(2)} cm²',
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Details
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Details',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        label: 'Confidence',
                        value: '${(widget.result.confidenceScore * 100).toStringAsFixed(0)}%',
                        icon: Icons.stars,
                      ),
                      _DetailRow(
                        label: 'Leaf Pixels',
                        value: widget.result.leafAreaPixels.toString(),
                        icon: Icons.filter_none,
                      ),
                      _DetailRow(
                        label: 'Reference Pixels',
                        value: widget.result.referenceAreaPixels.toString(),
                        icon: Icons.crop_square,
                      ),
                      _DetailRow(
                        label: 'Calibration Factor',
                        value: widget.result.calibrationFactor.toStringAsFixed(6),
                        icon: Icons.straighten,
                      ),
                      if (_currentPosition != null)
                        _DetailRow(
                          label: 'Location',
                          value: '${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
                          icon: Icons.location_on,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Metadata form
              Text(
                'Add Metadata (Optional)',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              // Project selector
              DropdownButtonFormField<Project>(
                decoration: const InputDecoration(
                  labelText: 'Project',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.folder),
                ),
                value: _selectedProject,
                items: projects.map((project) {
                  return DropdownMenuItem(
                    value: project,
                    child: Text(project.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedProject = value);
                },
              ),
              const SizedBox(height: 12),

              // Plant ID
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Plant ID',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.tag),
                ),
                onSaved: (value) => _plantId = value,
              ),
              const SizedBox(height: 12),

              // Species
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Species',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.nature),
                ),
                onSaved: (value) => _species = value,
              ),
              const SizedBox(height: 12),

              // Health Status
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.health_and_safety),
                ),
                items: ['Healthy', 'Diseased', 'Damaged', 'Wilting']
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) => _healthStatus = value,
              ),
              const SizedBox(height: 12),

              // Notes
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 3,
                onSaved: (value) => _notes = value,
              ),
              const SizedBox(height: 24),

              // Save button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveMeasurement,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Save Measurement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}


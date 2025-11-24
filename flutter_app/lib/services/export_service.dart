import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/measurement.dart';

class ExportService {
  Future<String> exportToCSV(List<Measurement> measurements, {String? projectName}) async {
    // Create CSV data
    final List<List<dynamic>> rows = [];

    // Header row
    rows.add([
      'ID',
      'Timestamp',
      'Leaf Area (cm²)',
      'Leaf Area (pixels)',
      'Reference Area (pixels)',
      'Calibration Factor',
      'Confidence Score',
      'Project ID',
      'Plant ID',
      'Species',
      'Health Status',
      'Latitude',
      'Longitude',
      'Notes',
    ]);

    // Data rows
    for (final measurement in measurements) {
      rows.add([
        measurement.id ?? '',
        measurement.timestamp.toIso8601String(),
        measurement.leafAreaCm2.toStringAsFixed(2),
        measurement.leafAreaPixels,
        measurement.referenceAreaPixels,
        measurement.calibrationFactor.toStringAsFixed(6),
        measurement.confidenceScore.toStringAsFixed(2),
        measurement.projectId ?? '',
        measurement.plantId ?? '',
        measurement.species ?? '',
        measurement.healthStatus ?? '',
        measurement.latitude?.toStringAsFixed(6) ?? '',
        measurement.longitude?.toStringAsFixed(6) ?? '',
        measurement.notes ?? '',
      ]);
    }

    // Convert to CSV
    final String csv = const ListToCsvConverter().convert(rows);

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final filename = projectName != null 
        ? 'leaf_measurements_${projectName}_$timestamp.csv'
        : 'leaf_measurements_$timestamp.csv';
    final filePath = '${directory.path}/$filename';

    final file = File(filePath);
    await file.writeAsString(csv);

    return filePath;
  }

  Future<void> shareCSV(List<Measurement> measurements, {String? projectName}) async {
    final filePath = await exportToCSV(measurements, projectName: projectName);
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'Leaf Area Measurements',
    );
  }

  Future<Map<String, dynamic>> generateSummaryStatistics(List<Measurement> measurements) async {
    if (measurements.isEmpty) {
      return {
        'count': 0,
        'averageArea': 0.0,
        'minArea': 0.0,
        'maxArea': 0.0,
        'totalArea': 0.0,
        'averageConfidence': 0.0,
      };
    }

    final areas = measurements.map((m) => m.leafAreaCm2).toList();
    final confidences = measurements.map((m) => m.confidenceScore).toList();

    areas.sort();
    confidences.sort();

    return {
      'count': measurements.length,
      'averageArea': areas.reduce((a, b) => a + b) / areas.length,
      'minArea': areas.first,
      'maxArea': areas.last,
      'totalArea': areas.reduce((a, b) => a + b),
      'averageConfidence': confidences.reduce((a, b) => a + b) / confidences.length,
      'medianArea': areas[areas.length ~/ 2],
    };
  }
}


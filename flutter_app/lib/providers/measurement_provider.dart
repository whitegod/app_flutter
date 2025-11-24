import 'package:flutter/foundation.dart';
import '../models/measurement.dart';
import '../services/database_service.dart';

class MeasurementProvider with ChangeNotifier {
  List<Measurement> _measurements = [];
  bool _isLoading = false;
  String? _error;

  List<Measurement> get measurements => _measurements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllMeasurements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _measurements = await DatabaseService.instance.getAllMeasurements();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMeasurementsByProject(String projectId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _measurements = await DatabaseService.instance.getMeasurementsByProject(projectId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMeasurement(Measurement measurement) async {
    try {
      final id = await DatabaseService.instance.createMeasurement(measurement);
      await loadAllMeasurements();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateMeasurement(Measurement measurement) async {
    try {
      await DatabaseService.instance.updateMeasurement(measurement);
      await loadAllMeasurements();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteMeasurement(int id) async {
    try {
      await DatabaseService.instance.deleteMeasurement(id);
      _measurements.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  List<Measurement> getMeasurementsByDateRange(DateTime start, DateTime end) {
    return _measurements.where((m) {
      return m.timestamp.isAfter(start) && m.timestamp.isBefore(end);
    }).toList();
  }

  List<Measurement> getMeasurementsBySpecies(String species) {
    return _measurements.where((m) => m.species == species).toList();
  }

  double getAverageLeafArea() {
    if (_measurements.isEmpty) return 0.0;
    final total = _measurements.fold(0.0, (sum, m) => sum + m.leafAreaCm2);
    return total / _measurements.length;
  }
}


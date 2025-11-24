class Measurement {
  final int? id;
  final String imagePath;
  final double leafAreaCm2;
  final int leafAreaPixels;
  final int referenceAreaPixels;
  final double calibrationFactor;
  final double confidenceScore;
  final DateTime timestamp;
  
  // Metadata
  final String? projectId;
  final String? plantId;
  final String? species;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final String? healthStatus;
  
  Measurement({
    this.id,
    required this.imagePath,
    required this.leafAreaCm2,
    required this.leafAreaPixels,
    required this.referenceAreaPixels,
    required this.calibrationFactor,
    required this.confidenceScore,
    required this.timestamp,
    this.projectId,
    this.plantId,
    this.species,
    this.notes,
    this.latitude,
    this.longitude,
    this.healthStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'leafAreaCm2': leafAreaCm2,
      'leafAreaPixels': leafAreaPixels,
      'referenceAreaPixels': referenceAreaPixels,
      'calibrationFactor': calibrationFactor,
      'confidenceScore': confidenceScore,
      'timestamp': timestamp.toIso8601String(),
      'projectId': projectId,
      'plantId': plantId,
      'species': species,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'healthStatus': healthStatus,
    };
  }

  factory Measurement.fromMap(Map<String, dynamic> map) {
    return Measurement(
      id: map['id'] as int?,
      imagePath: map['imagePath'] as String,
      leafAreaCm2: map['leafAreaCm2'] as double,
      leafAreaPixels: map['leafAreaPixels'] as int,
      referenceAreaPixels: map['referenceAreaPixels'] as int,
      calibrationFactor: map['calibrationFactor'] as double,
      confidenceScore: map['confidenceScore'] as double,
      timestamp: DateTime.parse(map['timestamp'] as String),
      projectId: map['projectId'] as String?,
      plantId: map['plantId'] as String?,
      species: map['species'] as String?,
      notes: map['notes'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      healthStatus: map['healthStatus'] as String?,
    );
  }

  Measurement copyWith({
    int? id,
    String? imagePath,
    double? leafAreaCm2,
    int? leafAreaPixels,
    int? referenceAreaPixels,
    double? calibrationFactor,
    double? confidenceScore,
    DateTime? timestamp,
    String? projectId,
    String? plantId,
    String? species,
    String? notes,
    double? latitude,
    double? longitude,
    String? healthStatus,
  }) {
    return Measurement(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      leafAreaCm2: leafAreaCm2 ?? this.leafAreaCm2,
      leafAreaPixels: leafAreaPixels ?? this.leafAreaPixels,
      referenceAreaPixels: referenceAreaPixels ?? this.referenceAreaPixels,
      calibrationFactor: calibrationFactor ?? this.calibrationFactor,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      timestamp: timestamp ?? this.timestamp,
      projectId: projectId ?? this.projectId,
      plantId: plantId ?? this.plantId,
      species: species ?? this.species,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      healthStatus: healthStatus ?? this.healthStatus,
    );
  }
}


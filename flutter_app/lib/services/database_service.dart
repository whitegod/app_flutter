import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/measurement.dart';
import '../models/project.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('leaf_area.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Projects table
    await db.execute('''
      CREATE TABLE projects(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        measurementCount INTEGER DEFAULT 0
      )
    ''');

    // Measurements table
    await db.execute('''
      CREATE TABLE measurements(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        imagePath TEXT NOT NULL,
        leafAreaCm2 REAL NOT NULL,
        leafAreaPixels INTEGER NOT NULL,
        referenceAreaPixels INTEGER NOT NULL,
        calibrationFactor REAL NOT NULL,
        confidenceScore REAL NOT NULL,
        timestamp TEXT NOT NULL,
        projectId TEXT,
        plantId TEXT,
        species TEXT,
        notes TEXT,
        latitude REAL,
        longitude REAL,
        healthStatus TEXT,
        FOREIGN KEY (projectId) REFERENCES projects(id) ON DELETE SET NULL
      )
    ''');

    // Create indices for better query performance
    await db.execute('CREATE INDEX idx_measurements_timestamp ON measurements(timestamp)');
    await db.execute('CREATE INDEX idx_measurements_projectId ON measurements(projectId)');
  }

  // Project CRUD operations
  Future<int> createProject(Project project) async {
    final db = await database;
    await db.insert('projects', project.toMap());
    return 0;
  }

  Future<List<Project>> getAllProjects() async {
    final db = await database;
    final result = await db.query(
      'projects',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Project.fromMap(map)).toList();
  }

  Future<Project?> getProject(String id) async {
    final db = await database;
    final maps = await db.query(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Project.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProject(Project project) async {
    final db = await database;
    return await db.update(
      'projects',
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  Future<int> deleteProject(String id) async {
    final db = await database;
    
    // Set projectId to null for all measurements in this project
    await db.update(
      'measurements',
      {'projectId': null},
      where: 'projectId = ?',
      whereArgs: [id],
    );
    
    return await db.delete(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Measurement CRUD operations
  Future<int> createMeasurement(Measurement measurement) async {
    final db = await database;
    final id = await db.insert('measurements', measurement.toMap());
    
    // Update project measurement count
    if (measurement.projectId != null) {
      await _updateProjectMeasurementCount(measurement.projectId!);
    }
    
    return id;
  }

  Future<List<Measurement>> getAllMeasurements() async {
    final db = await database;
    final result = await db.query(
      'measurements',
      orderBy: 'timestamp DESC',
    );
    return result.map((map) => Measurement.fromMap(map)).toList();
  }

  Future<List<Measurement>> getMeasurementsByProject(String projectId) async {
    final db = await database;
    final result = await db.query(
      'measurements',
      where: 'projectId = ?',
      whereArgs: [projectId],
      orderBy: 'timestamp DESC',
    );
    return result.map((map) => Measurement.fromMap(map)).toList();
  }

  Future<Measurement?> getMeasurement(int id) async {
    final db = await database;
    final maps = await db.query(
      'measurements',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Measurement.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMeasurement(Measurement measurement) async {
    final db = await database;
    return await db.update(
      'measurements',
      measurement.toMap(),
      where: 'id = ?',
      whereArgs: [measurement.id],
    );
  }

  Future<int> deleteMeasurement(int id) async {
    final db = await database;
    
    // Get the measurement to find its project
    final measurement = await getMeasurement(id);
    
    final result = await db.delete(
      'measurements',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    // Update project measurement count
    if (measurement?.projectId != null) {
      await _updateProjectMeasurementCount(measurement!.projectId!);
    }
    
    return result;
  }

  Future<void> _updateProjectMeasurementCount(String projectId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM measurements WHERE projectId = ?',
      [projectId],
    );
    
    final count = Sqflite.firstIntValue(result) ?? 0;
    
    await db.update(
      'projects',
      {'measurementCount': count},
      where: 'id = ?',
      whereArgs: [projectId],
    );
  }

  // Statistics
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;
    
    final totalMeasurements = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM measurements')
    ) ?? 0;
    
    final totalProjects = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM projects')
    ) ?? 0;
    
    final avgArea = (await db.rawQuery(
      'SELECT AVG(leafAreaCm2) as avg FROM measurements'
    )).first['avg'] as double? ?? 0.0;
    
    return {
      'totalMeasurements': totalMeasurements,
      'totalProjects': totalProjects,
      'averageLeafArea': avgArea,
    };
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}


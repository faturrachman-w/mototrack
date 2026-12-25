import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mototrack.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        plate_number TEXT,
        tank_capacity REAL NOT NULL DEFAULT 4.5,
        odometer_km REAL NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        title TEXT,
        distance_km REAL NOT NULL DEFAULT 0,
        duration_sec INTEGER NOT NULL DEFAULT 0,
        avg_speed REAL NOT NULL DEFAULT 0,
        top_speed REAL NOT NULL DEFAULT 0,
        estimated_fuel_l REAL NOT NULL DEFAULT 0,
        started_at TEXT NOT NULL,
        ended_at TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE fuel_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        fuel_type TEXT NOT NULL,
        total_price INTEGER NOT NULL,
        liters REAL NOT NULL,
        odometer_km REAL NOT NULL,
        is_full_tank INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE service_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        last_service_km REAL NOT NULL,
        interval_km REAL NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )
    ''');

    final vehicleId = await db.insert('vehicles', {
      'name': 'Honda Vario 160',
      'plate_number': 'P 4821 XZ',
      'tank_capacity': 5.5,
      'odometer_km': 12450.0,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('service_reminders', {
      'vehicle_id': vehicleId,
      'title': 'Ganti Oli Mesin',
      'last_service_km': 10600.0,
      'interval_km': 2000.0,
    });
    await db.insert('service_reminders', {
      'vehicle_id': vehicleId,
      'title': 'Ganti Oli Gardan',
      'last_service_km': 9250.0,
      'interval_km': 8000.0,
    });
    await db.insert('service_reminders', {
      'vehicle_id': vehicleId,
      'title': 'Servis CVT & Belt',
      'last_service_km': 7950.0,
      'interval_km': 10000.0,
    });
  }
  // ===== VEHICLES =====
  Future getActiveVehicle() async {
    final db = await database;
    final res = await db.query(
      'vehicles',
      where: 'is_active = 1',
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> updateVehicleOdometer(int vehicleId, double newOdometer) async {
    final db = await database;
    return await db.update(
      'vehicles',
      {'odometer_km': newOdometer},
      where: 'id = ?',
      whereArgs: [vehicleId],
    );
  }

  // ===== SERVICE REMINDERS =====
  Future<List> getServiceReminders(int vehicleId) async {
    final db = await database;
    return await db.query(
      'service_reminders',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
    );
  }

  // ===== FUEL LOGS =====
  Future<int> insertFuelLog({
    required int vehicleId,
    required String fuelType,
    required int totalPrice,
    required double liters,
    required double odometerKm,
    required bool isFullTank,
  }) async {
    final db = await database;
    final id = await db.insert('fuel_logs', {
      'vehicle_id': vehicleId,
      'fuel_type': fuelType,
      'total_price': totalPrice,
      'liters': liters,
      'odometer_km': odometerKm,
      'is_full_tank': isFullTank ? 1 : 0,
      'created_at': DateTime.now().toIso8601String(),
      'is_synced': 0,
    });

    await updateVehicleOdometer(vehicleId, odometerKm);
    return id;
  }

  Future<List> getFuelLogs(int vehicleId) async {
    final db = await database;
    return await db.query(
      'fuel_logs',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'created_at DESC',
    );
  }

  // ===== TRIPS =====
  Future<int> insertTrip({
    required int vehicleId,
    required String title,
    required double distanceKm,
    required int durationSec,
    required double avgSpeed,
    required double topSpeed,
    required double estimatedFuelL,
    required String startedAt,
    String? endedAt,
  }) async {
    final db = await database;
    return await db.insert('trips', {
      'vehicle_id': vehicleId,
      'title': title,
      'distance_km': distanceKm,
      'duration_sec': durationSec,
      'avg_speed': avgSpeed,
      'top_speed': topSpeed,
      'estimated_fuel_l': estimatedFuelL,
      'started_at': startedAt,
      'ended_at': endedAt,
      'is_synced': 0,
    });
  }

  Future<List> getTrips(int vehicleId) async {
    final db = await database;
    return await db.query(
      'trips',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'started_at DESC',
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

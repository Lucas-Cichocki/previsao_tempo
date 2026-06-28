import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/location_model.dart';

class LocationRepository {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'location.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE location (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  
  static Future<void> saveOrUpdate(double lat, double lon) async {
    final db = await database;

    final rows = await db.query('location', limit: 1);

    if (rows.isEmpty) {
      
      final model = LocationModel(
        latitude: lat,
        longitude: lon,
        updatedAt: DateTime.now(),
      );
      await db.insert('location', model.toMap());
    } else {
      final saved = LocationModel.fromMap(rows.first);
     
      final latChanged = (saved.latitude - lat).abs() > 0.001;
      final lonChanged = (saved.longitude - lon).abs() > 0.001;

      if (latChanged || lonChanged) {
        await db.update(
          'location',
          {
            'latitude': lat,
            'longitude': lon,
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [saved.id],
        );
      }
    }
  }

  
  static Future<LocationModel?> getSavedLocation() async {
    final db = await database;
    final rows = await db.query('location', limit: 1);
    if (rows.isEmpty) return null;
    return LocationModel.fromMap(rows.first);
  }
}

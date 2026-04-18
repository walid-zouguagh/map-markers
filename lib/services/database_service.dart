import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'favorites.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            lat REAL,
            lon REAL
          )
        ''');
      },
    );
  }

  Future<void> saveFavorite(String name, double lat, double lon) async {
    try {
      final db = await database;
      print("DEBUG: Attempting DB Insert...");
      await db.insert('favorites', {
        'name': name,
        'lat': lat,
        'lon': lon,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      print("DEBUG: DB Insert Success!");
    } catch (e) {
      print(
        "DEBUG: DB ERROR: $e",
      ); // This will tell us if the table is missing!
    }
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await database;
    return await db.query('favorites');
  }

  Future<void> deleteFavorite(int id) async {
    final db = await database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}

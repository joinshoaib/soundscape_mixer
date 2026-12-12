import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class AppDatabase {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'soundscape.db'),
      version: 1,
      onCreate: _onCreate,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE SavedMixes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE SavedMixItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mixId INTEGER NOT NULL,
        soundId TEXT NOT NULL,
        volume REAL NOT NULL,
        sortOrder INTEGER NOT NULL,
        FOREIGN KEY (mixId) REFERENCES SavedMixes(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE AppSettings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE PremiumUnlocks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        unlockDateTime INTEGER NOT NULL,
        expiryDateTime INTEGER NOT NULL,
        unlockType TEXT NOT NULL
      )
    ''');
  }
}

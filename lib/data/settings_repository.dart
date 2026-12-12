import 'package:sqflite/sqflite.dart';

import 'database.dart';

class SettingsRepository {
  Future<String?> get(String key) async {
    final db = await AppDatabase.instance;
    final rows = await db.query(
      'AppSettings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> set(String key, String value) async {
    final db = await AppDatabase.instance;
    await db.insert('AppSettings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

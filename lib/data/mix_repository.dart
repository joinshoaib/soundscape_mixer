import 'package:sqflite/sqflite.dart';

import 'database.dart';

class SavedMix {
  final int id;
  final String name;
  final DateTime createdAt;
  final List<SavedMixItem> items;

  SavedMix({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.items,
  });
}

class SavedMixItem {
  final String soundId;
  final double volume;

  SavedMixItem({required this.soundId, required this.volume});
}

class MixRepository {
  Future<int> saveMix(String name, List<SavedMixItem> items) async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    return await db.transaction((txn) async {
      final mixId = await txn.insert('SavedMixes', {
        'name': name,
        'createdAt': now,
        'updatedAt': now,
      });
      for (var i = 0; i < items.length; i++) {
        await txn.insert('SavedMixItems', {
          'mixId': mixId,
          'soundId': items[i].soundId,
          'volume': items[i].volume,
          'sortOrder': i,
        });
      }
      return mixId;
    });
  }

  Future<List<SavedMix>> loadAllMixes() async {
    final db = await AppDatabase.instance;
    final mixRows = await db.query('SavedMixes', orderBy: 'createdAt DESC');
    final result = <SavedMix>[];
    for (final m in mixRows) {
      final itemRows = await db.query(
        'SavedMixItems',
        where: 'mixId = ?',
        whereArgs: [m['id']],
        orderBy: 'sortOrder ASC',
      );
      result.add(
        SavedMix(
          id: m['id'] as int,
          name: m['name'] as String,
          createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int),
          items: itemRows
              .map(
                (r) => SavedMixItem(
                  soundId: r['soundId'] as String,
                  volume: (r['volume'] as num).toDouble(),
                ),
              )
              .toList(),
        ),
      );
    }
    return result;
  }

  Future<void> deleteMix(int mixId) async {
    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      await txn.delete('SavedMixItems', where: 'mixId = ?', whereArgs: [mixId]);
      await txn.delete('SavedMixes', where: 'id = ?', whereArgs: [mixId]);
    });
  }
}

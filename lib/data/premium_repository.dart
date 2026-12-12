import 'database.dart';

class PremiumRepository {
  /// Returns true if there is a valid (non-expired) unlock.
  Future<bool> isPremiumUnlocked() async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = await db.query(
      'PremiumUnlocks',
      where: 'expiryDateTime > ?',
      whereArgs: [now],
      orderBy: 'expiryDateTime DESC',
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Grants a 24-hour premium unlock.
  Future<void> grantUnlock() async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('PremiumUnlocks', {
      'unlockDateTime': now,
      'expiryDateTime': now + const Duration(hours: 24).inMilliseconds,
      'unlockType': 'rewarded_ad',
    });
  }

  /// Returns remaining time until expiry (Duration.zero if expired/none).
  Future<Duration> remainingTime() async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = await db.query(
      'PremiumUnlocks',
      where: 'expiryDateTime > ?',
      whereArgs: [now],
      orderBy: 'expiryDateTime DESC',
      limit: 1,
    );
    if (rows.isEmpty) return Duration.zero;
    final expiry = rows.first['expiryDateTime'] as int;
    return Duration(milliseconds: expiry - now);
  }
}

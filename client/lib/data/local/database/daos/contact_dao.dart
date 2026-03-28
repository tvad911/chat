import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:client/data/local/database/app_database.dart';

/// Data Access Object for contacts.
class ContactDao {
  Future<Database> get _db => AppDatabase.instance;

  /// Insert or update a contact.
  Future<void> upsert(Map<String, dynamic> contact) async {
    final db = await _db;
    await db.insert('contacts', contact,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get all contacts sorted by display name.
  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await _db;
    return db.query('contacts', orderBy: 'display_name ASC');
  }

  /// Search contacts by username or display name.
  Future<List<Map<String, dynamic>>> search(String query) async {
    final db = await _db;
    return db.query(
      'contacts',
      where: 'username LIKE ? OR display_name LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'display_name ASC',
    );
  }

  /// Get a single contact by user ID.
  Future<Map<String, dynamic>?> getByUserId(String userId) async {
    final db = await _db;
    final results = await db.query(
      'contacts',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  /// Update online status for a contact.
  Future<void> updateOnlineStatus(
    String userId, {
    required bool isOnline,
    int? lastSeen,
  }) async {
    final db = await _db;
    final data = <String, dynamic>{'is_online': isOnline ? 1 : 0};
    if (lastSeen != null) data['last_seen'] = lastSeen;

    await db.update('contacts', data,
        where: 'user_id = ?', whereArgs: [userId]);
  }

  /// Delete a contact.
  Future<int> delete(String userId) async {
    final db = await _db;
    return db.delete('contacts', where: 'user_id = ?', whereArgs: [userId]);
  }

  /// Get contacts that are currently online.
  Future<List<Map<String, dynamic>>> getOnline() async {
    final db = await _db;
    return db.query('contacts', where: 'is_online = 1');
  }
}

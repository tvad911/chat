import 'dart:typed_data';

import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:client/data/local/database/app_database.dart';

/// Data Access Object for Signal Protocol session state.
class KeyDao {
  Future<Database> get _db => AppDatabase.instance;

  /// Store or update a serialized session.
  Future<void> storeSession(String address, Uint8List sessionData) async {
    final db = await _db;
    await db.insert(
      'signal_sessions',
      {
        'address': address,
        'session_data': sessionData,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Load a serialized session by address.
  Future<Uint8List?> loadSession(String address) async {
    final db = await _db;
    final results = await db.query(
      'signal_sessions',
      where: 'address = ?',
      whereArgs: [address],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return results.first['session_data'] as Uint8List?;
  }

  /// Check if a session exists.
  Future<bool> hasSession(String address) async {
    final db = await _db;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM signal_sessions WHERE address = ?',
        [address],
      ),
    );
    return (count ?? 0) > 0;
  }

  /// Delete a session.
  Future<int> deleteSession(String address) async {
    final db = await _db;
    return db.delete(
      'signal_sessions',
      where: 'address = ?',
      whereArgs: [address],
    );
  }

  /// Delete all sessions (used on logout).
  Future<int> deleteAllSessions() async {
    final db = await _db;
    return db.delete('signal_sessions');
  }
}

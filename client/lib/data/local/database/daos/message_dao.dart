import 'dart:typed_data';

import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:client/data/local/database/app_database.dart';

/// Data Access Object for encrypted messages.
class MessageDao {
  Future<Database> get _db => AppDatabase.instance;

  /// Insert a message.
  Future<void> insert(Map<String, dynamic> message) async {
    final db = await _db;
    await db.insert('messages', message,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get messages for a conversation, paginated.
  Future<List<Map<String, dynamic>>> getByConversation(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await _db;
    return db.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
  }

  /// Get the latest message for each conversation (for conversation list).
  Future<List<Map<String, dynamic>>> getLatestPerConversation() async {
    final db = await _db;
    return db.rawQuery('''
      SELECT m.* FROM messages m
      INNER JOIN (
        SELECT conversation_id, MAX(timestamp) as max_ts
        FROM messages
        GROUP BY conversation_id
      ) latest ON m.conversation_id = latest.conversation_id
        AND m.timestamp = latest.max_ts
      ORDER BY m.timestamp DESC
    ''');
  }

  /// Mark messages as read.
  Future<int> markAsRead(String conversationId) async {
    final db = await _db;
    return db.update(
      'messages',
      {'is_read': 1},
      where: 'conversation_id = ? AND is_read = 0',
      whereArgs: [conversationId],
    );
  }

  /// Delete a message by ID.
  Future<int> delete(String messageId) async {
    final db = await _db;
    return db.delete('messages', where: 'id = ?', whereArgs: [messageId]);
  }

  /// Get unread count for a conversation.
  Future<int> unreadCount(String conversationId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM messages WHERE conversation_id = ? AND is_read = 0',
      [conversationId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Delete all messages for a conversation.
  Future<int> deleteByConversation(String conversationId) async {
    final db = await _db;
    return db.delete(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
    );
  }
}

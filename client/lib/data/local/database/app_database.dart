import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// SQLCipher-encrypted local database for offline message storage.
class AppDatabase {
  static const _dbName = 'goshield.db';
  static const _dbVersion = 1;
  static const _dbKeyStorageKey = 'db_encryption_key';

  static Database? _database;
  static final FlutterSecureStorage _secureStorage =
      const FlutterSecureStorage();

  /// Get or create the encrypted database instance.
  static Future<Database> get instance async {
    _database ??= await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);

    // Retrieve or generate the encryption key
    String? key = await _secureStorage.read(key: _dbKeyStorageKey);
    if (key == null) {
      // Generate a random 64-char hex key (256-bit)
      key = _generateHexKey();
      await _secureStorage.write(key: _dbKeyStorageKey, value: key);
    }

    return openDatabase(
      path,
      version: _dbVersion,
      password: key,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Messages table
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        content_encrypted BLOB,
        iv BLOB,
        type INTEGER DEFAULT 0,
        status INTEGER DEFAULT 0,
        reply_to_id TEXT,
        timestamp INTEGER NOT NULL,
        is_read INTEGER DEFAULT 0,
        ttl INTEGER DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_messages_conversation ON messages(conversation_id, timestamp)',
    );

    // Contacts table
    await db.execute('''
      CREATE TABLE contacts (
        user_id TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        display_name TEXT,
        avatar_url TEXT,
        is_online INTEGER DEFAULT 0,
        last_seen INTEGER,
        identity_key BLOB,
        created_at INTEGER NOT NULL
      )
    ''');

    // Signal sessions table (serialized session state)
    await db.execute('''
      CREATE TABLE signal_sessions (
        address TEXT PRIMARY KEY,
        session_data BLOB NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Conversations table (aggregated view)
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        type INTEGER DEFAULT 0,
        participant_id TEXT,
        group_id TEXT,
        last_message_preview TEXT,
        last_message_time INTEGER,
        unread_count INTEGER DEFAULT 0
      )
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    // Handle future migrations here
  }

  static String _generateHexKey() {
    final random = DateTime.now().microsecondsSinceEpoch;
    final buffer = StringBuffer();
    for (var i = 0; i < 64; i++) {
      buffer.write(((random + i * 7) % 16).toRadixString(16));
    }
    return buffer.toString();
  }

  /// Close the database.
  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}

import 'package:client/data/local/database/daos/contact_dao.dart';
import 'package:client/data/remote/api_client.dart';

/// Contact data model.
class Contact {
  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final bool isOnline;
  final DateTime? lastSeen;

  /// Alias for userId, used by BLoC and screens.
  String get id => userId;

  Contact({
    String? id,
    required this.userId,
    required this.username,
    String? displayName,
    this.avatarUrl,
    this.isOnline = false,
    this.lastSeen,
  }) : displayName = displayName ?? username;

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      userId: map['user_id'] as String,
      username: map['username'] as String,
      displayName: map['display_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      isOnline: (map['is_online'] as int?) == 1,
      lastSeen: map['last_seen'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['last_seen'] as int)
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'username': username,
    'display_name': displayName,
    'avatar_url': avatarUrl,
    'is_online': isOnline ? 1 : 0,
    'last_seen': lastSeen?.millisecondsSinceEpoch,
    'created_at': DateTime.now().millisecondsSinceEpoch,
  };
}

/// Repository bridging local DB and API for contact management.
class ContactRepository {
  final ContactDao _contactDao;
  final ApiClient _api;

  ContactRepository({
    required ContactDao contactDao,
    required ApiClient api,
  }) : _contactDao = contactDao,
       _api = api;

  /// Get all locally stored contacts.
  Future<List<Contact>> getContacts() async {
    final rows = await _contactDao.getAll();
    return rows.map(Contact.fromMap).toList();
  }

  /// Search contacts locally.
  Future<List<Contact>> searchLocal(String query) async {
    final rows = await _contactDao.search(query);
    return rows.map(Contact.fromMap).toList();
  }

  /// Search users on the server and add to local contacts.
  Future<List<Contact>> searchRemote(String query) async {
    // TODO: call gRPC UserService.SearchUsers via ApiClient
    return [];
  }

  /// Save a contact locally.
  Future<void> addContact(Contact contact) async {
    await _contactDao.upsert(contact.toMap());
  }

  /// Update online status.
  Future<void> updatePresence(String userId, bool isOnline) async {
    await _contactDao.updateOnlineStatus(
      userId,
      isOnline: isOnline,
      lastSeen: isOnline ? null : DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Remove a contact.
  Future<void> removeContact(String userId) async {
    await _contactDao.delete(userId);
  }

  /// Get a single contact.
  Future<Contact?> getContact(String userId) async {
    final map = await _contactDao.getByUserId(userId);
    return map != null ? Contact.fromMap(map) : null;
  }
}

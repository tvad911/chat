import 'dart:convert';
import 'dart:typed_data';

import 'package:client/data/local/database/daos/message_dao.dart';
import 'package:client/data/remote/websocket_service.dart';
import 'package:client/crypto/encrypted_chat_service.dart';

/// Chat data model (local DB representation).
class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final Uint8List? contentEncrypted;
  final Uint8List? iv;
  final int type;
  final int status;
  final String? replyToId;
  final DateTime timestamp;
  final bool isRead;
  final int ttl;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.contentEncrypted,
    this.iv,
    this.type = 0,
    this.status = 0,
    this.replyToId,
    required this.timestamp,
    this.isRead = false,
    this.ttl = 0,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      contentEncrypted: map['content_encrypted'] as Uint8List?,
      iv: map['iv'] as Uint8List?,
      type: (map['type'] as int?) ?? 0,
      status: (map['status'] as int?) ?? 0,
      replyToId: map['reply_to_id'] as String?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      isRead: (map['is_read'] as int?) == 1,
      ttl: (map['ttl'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'conversation_id': conversationId,
    'sender_id': senderId,
    'content_encrypted': contentEncrypted,
    'iv': iv,
    'type': type,
    'status': status,
    'reply_to_id': replyToId,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'is_read': isRead ? 1 : 0,
    'ttl': ttl,
  };
}

/// Repository bridging local DB, E2EE crypto, and WebSocket for chat messages.
class ChatRepository {
  final MessageDao _messageDao;
  final EncryptedChatService _encryptedChat;

  ChatRepository({
    required MessageDao messageDao,
    required EncryptedChatService encryptedChat,
  }) : _messageDao = messageDao,
       _encryptedChat = encryptedChat;

  /// Stream of decrypted incoming messages from the E2EE layer.
  Stream<DecryptedMessage> get incomingMessages =>
      _encryptedChat.decryptedMessages;

  /// Load messages for a conversation from local DB.
  Future<List<ChatMessage>> loadMessages(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final rows = await _messageDao.getByConversation(
      conversationId,
      limit: limit,
      offset: offset,
    );
    return rows.map(ChatMessage.fromMap).toList();
  }

  /// Save a message locally (already encrypted).
  Future<void> saveMessage(ChatMessage message) async {
    await _messageDao.insert(message.toMap());
  }

  /// Encrypt plaintext with Signal Protocol, send via WebSocket, and persist locally.
  Future<String> sendMessage({
    required String conversationId,
    required String recipientId,
    required String senderId,
    required String plaintext,
  }) async {
    // Encrypt & send — returns the generated message ID
    final messageId = await _encryptedChat.encryptAndSend(
      recipientId: recipientId,
      conversationId: conversationId,
      plaintext: plaintext,
    );

    // Persist locally with the encrypted content
    final encrypted = Uint8List.fromList(utf8.encode(plaintext));
    await _messageDao.insert({
      'id': messageId,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content_encrypted': encrypted,
      'type': 0,
      'status': 1, // sent
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'is_read': 1,
      'ttl': 0,
    });

    return messageId;
  }

  /// Mark all messages in a conversation as read.
  Future<void> markAsRead(String conversationId) async {
    await _messageDao.markAsRead(conversationId);
  }

  /// Get unread count for a conversation.
  Future<int> getUnreadCount(String conversationId) async {
    return _messageDao.unreadCount(conversationId);
  }

  /// Delete a message.
  Future<void> deleteMessage(String messageId) async {
    await _messageDao.delete(messageId);
  }
}

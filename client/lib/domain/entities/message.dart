import 'package:equatable/equatable.dart';

/// Message entity — represents a single chat message.
class Message extends Equatable {
  final String id;
  final String senderId;
  final String? receiverId;
  final String? groupId;
  final String content; // Decrypted text (client-side only)
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final String? replyToId;
  final int? ttl; // Self-destruct seconds, 0 = permanent

  const Message({
    required this.id,
    required this.senderId,
    this.receiverId,
    this.groupId,
    required this.content,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    required this.timestamp,
    this.replyToId,
    this.ttl,
  });

  bool get isDirectMessage => receiverId != null && groupId == null;
  bool get isGroupMessage => groupId != null;

  @override
  List<Object?> get props =>
      [id, senderId, receiverId, groupId, content, type, status, timestamp];
}

enum MessageType { text, image, video, audio, file, voiceNote }

enum MessageStatus { sending, sent, delivered, read, failed }

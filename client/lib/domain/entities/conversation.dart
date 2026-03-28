import 'package:equatable/equatable.dart';

/// Conversation entity — represents a chat thread (direct or group).
class Conversation extends Equatable {
  final String id;
  final String title;
  final String? avatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool isGroup;
  final bool isOnline;

  const Conversation({
    required this.id,
    required this.title,
    this.avatarUrl,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isGroup = false,
    this.isOnline = false,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        lastMessage,
        lastMessageTime,
        unreadCount,
        isGroup,
        isOnline,
      ];
}

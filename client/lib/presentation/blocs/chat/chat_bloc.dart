import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:client/data/repositories/chat_repository.dart';
import 'package:client/crypto/encrypted_chat_service.dart';
import 'package:client/domain/entities/message.dart';

// ─── Events ──────────────────────────────────────

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatEvent {
  final String conversationId;
  const LoadMessages({required this.conversationId});
  @override
  List<Object?> get props => [conversationId];
}

class SendMessage extends ChatEvent {
  final String id;
  final String conversationId;
  final String content;
  final String receiverId;

  const SendMessage({
    required this.id,
    required this.conversationId,
    required this.content,
    required this.receiverId,
  });

  @override
  List<Object?> get props => [id, conversationId, content, receiverId];
}

class ReceiveMessage extends ChatEvent {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime timestamp;

  const ReceiveMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, conversationId, senderId, content, timestamp];
}

class MarkAsRead extends ChatEvent {
  final String conversationId;
  const MarkAsRead({required this.conversationId});
  @override
  List<Object?> get props => [conversationId];
}

class LoadMoreMessages extends ChatEvent {
  final String conversationId;
  const LoadMoreMessages({required this.conversationId});
  @override
  List<Object?> get props => [conversationId];
}

// ─── States ──────────────────────────────────────

abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final String conversationId;
  final List<Message> messages;
  final bool hasMore;

  const ChatLoaded({
    required this.conversationId,
    required this.messages,
    this.hasMore = true,
  });

  @override
  List<Object?> get props => [conversationId, messages, hasMore];

  ChatLoaded copyWith({
    List<Message>? messages,
    bool? hasMore,
  }) =>
      ChatLoaded(
        conversationId: conversationId,
        messages: messages ?? this.messages,
        hasMore: hasMore ?? this.hasMore,
      );
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── BLoC ────────────────────────────────────────

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepo;
  StreamSubscription<DecryptedMessage>? _incomingSub;
  static const _pageSize = 50;

  ChatBloc({required ChatRepository chatRepository})
      : _chatRepo = chatRepository,
        super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<ReceiveMessage>(_onReceiveMessage);
    on<MarkAsRead>(_onMarkAsRead);
    on<LoadMoreMessages>(_onLoadMore);

    // Subscribe to decrypted incoming messages from E2EE pipeline
    _incomingSub = _chatRepo.incomingMessages.listen((decrypted) {
      add(ReceiveMessage(
        id: decrypted.messageId,
        conversationId: decrypted.conversationId,
        senderId: decrypted.senderId,
        content: decrypted.plaintext,
        timestamp: decrypted.timestamp,
      ));
    });
  }

  @override
  Future<void> close() {
    _incomingSub?.cancel();
    return super.close();
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final chatMessages = await _chatRepo.loadMessages(
        event.conversationId,
        limit: _pageSize,
      );
      final messages = chatMessages
          .map((cm) => Message(
                id: cm.id,
                senderId: cm.senderId,
                receiverId: cm.conversationId,
                content: '', // Encrypted content — decrypted on-demand
                timestamp: cm.timestamp,
                status: _mapStatus(cm.status),
              ))
          .toList();
      emit(ChatLoaded(
        conversationId: event.conversationId,
        messages: messages,
        hasMore: chatMessages.length >= _pageSize,
      ));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    final current = state;
    if (current is ChatLoaded) {
      // Optimistically add the message
      final msg = Message(
        id: event.id,
        senderId: 'me',
        receiverId: event.receiverId,
        content: event.content,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
      );
      final updated = [...current.messages, msg];
      emit(current.copyWith(messages: updated));

      try {
        // Encrypt via Signal Protocol + send via WebSocket
        await _chatRepo.sendMessage(
          conversationId: event.conversationId,
          recipientId: event.receiverId,
          senderId: 'me',
          plaintext: event.content,
        );
      } catch (e) {
        emit(current); // Revert on failure
      }
    }
  }

  Future<void> _onReceiveMessage(
    ReceiveMessage event,
    Emitter<ChatState> emit,
  ) async {
    final current = state;
    if (current is ChatLoaded &&
        current.conversationId == event.conversationId) {
      final msg = Message(
        id: event.id,
        senderId: event.senderId,
        receiverId: 'me',
        content: event.content, // Already decrypted by EncryptedChatService
        timestamp: event.timestamp,
        status: MessageStatus.delivered,
      );
      final updated = [...current.messages, msg];
      emit(current.copyWith(messages: updated));

      // Persist decrypted incoming message locally
      await _chatRepo.saveMessage(ChatMessage(
        id: event.id,
        conversationId: event.conversationId,
        senderId: event.senderId,
        timestamp: event.timestamp,
      ));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsRead event,
    Emitter<ChatState> emit,
  ) async {
    await _chatRepo.markAsRead(event.conversationId);
  }

  Future<void> _onLoadMore(
    LoadMoreMessages event,
    Emitter<ChatState> emit,
  ) async {
    final current = state;
    if (current is ChatLoaded && current.hasMore) {
      final older = await _chatRepo.loadMessages(
        event.conversationId,
        limit: _pageSize,
        offset: current.messages.length,
      );
      final olderMessages = older
          .map((cm) => Message(
                id: cm.id,
                senderId: cm.senderId,
                receiverId: cm.conversationId,
                content: '',
                timestamp: cm.timestamp,
                status: _mapStatus(cm.status),
              ))
          .toList();
      emit(current.copyWith(
        messages: [...olderMessages, ...current.messages],
        hasMore: older.length >= _pageSize,
      ));
    }
  }

  MessageStatus _mapStatus(int status) {
    switch (status) {
      case 0:
        return MessageStatus.sending;
      case 1:
        return MessageStatus.sent;
      case 2:
        return MessageStatus.delivered;
      case 3:
        return MessageStatus.read;
      default:
        return MessageStatus.sent;
    }
  }
}

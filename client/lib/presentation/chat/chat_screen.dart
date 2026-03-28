import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:client/di/injection.dart';
import 'package:client/domain/entities/message.dart';
import 'package:client/data/remote/websocket_service.dart';
import 'package:client/presentation/blocs/chat/chat_bloc.dart';
import 'package:client/presentation/shared/widgets/user_avatar.dart';
import 'package:client/presentation/shared/widgets/encrypted_badge.dart';

/// Chat screen — message bubbles, input bar, typing indicator.
/// Driven by ChatBloc for real data flow.
class ChatScreen extends StatefulWidget {
  final String recipientId;
  final String recipientName;
  final String? recipientAvatar;
  final bool isOnline;

  const ChatScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
    this.recipientAvatar,
    this.isOnline = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final _uuid = const Uuid();

  late final ChatBloc _chatBloc;
  late final StreamSubscription _typingSub;
  late AnimationController _sendBtnController;
  bool _isTyping = false;

  String get _conversationId => widget.recipientId; // 1:1 = recipientId

  @override
  void initState() {
    super.initState();
    _sendBtnController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _messageController.addListener(_onTextChanged);

    // Get BLoC from DI — it auto-subscribes to decrypted incoming messages
    _chatBloc = getIt<ChatBloc>();
    _chatBloc.add(LoadMessages(conversationId: _conversationId));

    // Only listen for TYPING indicators on raw WS (not E2EE)
    final ws = getIt<WebSocketService>();
    _typingSub = ws.messages
        .where((e) => e.type == 'TYPING')
        .listen((envelope) {
      final convId = envelope.payload['conversation_id'] as String?;
      if (convId == _conversationId) {
        setState(() => _isTyping = envelope.payload['is_typing'] == true);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _sendBtnController.dispose();
    _typingSub.cancel();
    _chatBloc.close();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _messageController.text.trim().isNotEmpty;
    if (hasText) {
      _sendBtnController.forward();
    } else {
      _sendBtnController.reverse();
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final msgId = _uuid.v4();
    _chatBloc.add(SendMessage(
      id: msgId,
      conversationId: _conversationId,
      content: text,
      receiverId: widget.recipientId,
    ));

    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _chatBloc,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  if (state is ChatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ChatError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is ChatLoaded) {
                    final messages = state.messages;
                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        // Load more when reaching top
                        if (notification is ScrollEndNotification &&
                            _scrollController.position.pixels <=
                                _scrollController.position.minScrollExtent + 50) {
                          _chatBloc.add(LoadMoreMessages(
                            conversationId: _conversationId,
                          ));
                        }
                        return false;
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: messages.length + (_isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == messages.length && _isTyping) {
                            return _buildTypingBubble();
                          }
                          return _buildMessageBubble(messages[index]);
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),

            // E2EE indicator
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 12, color: AppColors.textMuted),
                  SizedBox(width: 4),
                  Text(
                    'Mã hóa đầu-cuối',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),

            // Input bar
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      titleSpacing: 0,
      title: Row(
        children: [
          UserAvatar(
            displayName: widget.recipientName,
            imageUrl: widget.recipientAvatar,
            size: 36,
            isOnline: widget.isOnline,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.recipientName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  widget.isOnline ? 'Đang hoạt động' : 'Ngoại tuyến',
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.isOnline ? AppColors.online : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        const EncryptedBadge(iconSize: 12),
        IconButton(
          icon: const Icon(Icons.videocam_outlined),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.call_outlined),
          onPressed: () {},
        ),
        PopupMenuButton<String>(
          onSelected: (value) {},
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'search', child: Text('Tìm kiếm')),
            const PopupMenuItem(value: 'media', child: Text('Ảnh & Video')),
            const PopupMenuItem(value: 'mute', child: Text('Tắt thông báo')),
            const PopupMenuItem(value: 'clear', child: Text('Xóa cuộc trò chuyện')),
          ],
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isMe = message.senderId == 'me';
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: 4,
          bottom: 4,
          left: isMe ? 60 : 0,
          right: isMe ? 0 : 60,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.bgElevated,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: (isMe ? AppColors.primary : Colors.black).withAlpha(25),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.textPrimary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    color: isMe
                        ? Colors.white.withAlpha(180)
                        : AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.status == MessageStatus.read
                        ? Icons.done_all
                        : message.status == MessageStatus.delivered
                            ? Icons.done_all
                            : Icons.done,
                    size: 14,
                    color: message.status == MessageStatus.read
                        ? Colors.lightBlueAccent
                        : Colors.white.withAlpha(180),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 4, bottom: 4, right: 60),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDot(0),
            _buildDot(1),
            _buildDot(2),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 150),
      builder: (_, value, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: AppColors.textMuted.withAlpha((100 + (value * 80).toInt())),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border(
          top: BorderSide(color: AppColors.primary.withAlpha(25)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file_outlined,
                  color: AppColors.textMuted),
              onPressed: () {},
            ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: AppColors.bgInput,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary.withAlpha(38)),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Nhập tin nhắn...',
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            AnimatedBuilder(
              animation: _sendBtnController,
              builder: (_, __) {
                return GestureDetector(
                  onTap: _sendMessage,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _messageController.text.trim().isNotEmpty
                          ? AppColors.primaryGradient
                          : null,
                      color: _messageController.text.trim().isEmpty
                          ? AppColors.bgElevated
                          : null,
                    ),
                    child: Icon(
                      _messageController.text.trim().isNotEmpty
                          ? Icons.send
                          : Icons.mic,
                      color: _messageController.text.trim().isNotEmpty
                          ? Colors.white
                          : AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

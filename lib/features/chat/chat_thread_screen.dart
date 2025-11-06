import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../app/advanced_theme.dart';
import '../../providers/auth_provider.dart';
import 'chat_service.dart';
import 'models/message_model.dart';
import 'models/conversation_model.dart';

/// 💬 Chat Thread Screen
/// Full messaging interface with composer

class ChatThreadScreen extends StatefulWidget {
  final String conversationId;

  const ChatThreadScreen({
    super.key,
    required this.conversationId,
  });

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _chatService = ChatService();
  
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    // Mark as seen when opening (will get userId from AuthProvider in build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUid = authProvider.isLoggedIn ? authProvider.userId : 'demo-user-001';
      _chatService.markAsSeen(widget.conversationId, currentUserId: currentUid);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);

    try {
      // Get current user ID
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUid = authProvider.isLoggedIn ? authProvider.userId : 'demo-user-001';
      
      await _chatService.sendMessage(
        conversationId: widget.conversationId,
        text: text,
        currentUserId: currentUid,
      );

      _messageController.clear();
      
      // Scroll to bottom
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل إرسال الرسالة: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('المحادثة'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // TODO: Show conversation info
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatService.getMessages(widget.conversationId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: DarYAdvancedColors.primary,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: DarYAdvancedColors.error,
                        ),
                        const SizedBox(height: DarYSpacing.lg),
                        const Text('حدث خطأ في تحميل الرسائل'),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: DarYAdvancedColors.grey,
                        ),
                        const SizedBox(height: DarYSpacing.lg),
                        const Text(
                          'لا توجد رسائل بعد',
                          style: TextStyle(
                            fontSize: 16,
                            color: DarYAdvancedColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: DarYSpacing.sm),
                        const Text(
                          'ابدأ المحادثة الآن',
                          style: TextStyle(
                            fontSize: 14,
                            color: DarYAdvancedColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final messages = snapshot.data!;
                final currentUid = authProvider.userId;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, // Start from bottom
                  padding: const EdgeInsets.all(DarYSpacing.md),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.isSentByMe(currentUid);
                    
                    // Show date separator for first message of each day
                    Widget? dateSeparator;
                    if (index == messages.length - 1 ||
                        !_isSameDay(message.timestamp, messages[index + 1].timestamp)) {
                      dateSeparator = _buildDateSeparator(message.timestamp);
                    }

                    return Column(
                      children: [
                        if (dateSeparator != null) dateSeparator,
                        _MessageBubble(
                          message: message,
                          isMe: isMe,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          // Message composer
          _buildComposer(),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    String dateText;
    if (messageDate == today) {
      dateText = 'اليوم';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      dateText = 'أمس';
    } else {
      dateText = DateFormat('dd MMMM yyyy', 'ar').format(date);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DarYSpacing.md,
            vertical: DarYSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: DarYAdvancedColors.greyLight,
            borderRadius: BorderRadius.circular(DarYRadius.full),
          ),
          child: Text(
            dateText,
            style: const TextStyle(
              fontSize: 12,
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.all(DarYSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: DarYAdvancedColors.background,
                  borderRadius: BorderRadius.circular(DarYRadius.full),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'اكتب رسالة...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: DarYSpacing.lg,
                      vertical: DarYSpacing.md,
                    ),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: DarYSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: DarYAdvancedColors.primary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: _isSending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                color: Colors.white,
                onPressed: _isSending ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _MessageBubble({
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm', 'ar');

    return Padding(
      padding: const EdgeInsets.only(bottom: DarYSpacing.sm),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: DarYAdvancedColors.greyLight,
              child: Icon(
                Icons.person,
                size: 18,
                color: DarYAdvancedColors.grey,
              ),
            ),
            const SizedBox(width: DarYSpacing.xs),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DarYSpacing.md,
                vertical: DarYSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isMe
                    ? DarYAdvancedColors.primary
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(DarYRadius.lg),
                  topRight: const Radius.circular(DarYRadius.lg),
                  bottomLeft: Radius.circular(isMe ? DarYRadius.lg : 4),
                  bottomRight: Radius.circular(isMe ? 4 : DarYRadius.lg),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: isMe ? Colors.white : DarYAdvancedColors.textDark,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeFormat.format(message.timestamp),
                    style: TextStyle(
                      color: isMe
                          ? Colors.white.withOpacity(0.7)
                          : DarYAdvancedColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: DarYSpacing.xs),
            CircleAvatar(
              radius: 16,
              backgroundColor: DarYAdvancedColors.primary.withOpacity(0.2),
              child: Icon(
                Icons.person,
                size: 18,
                color: DarYAdvancedColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}


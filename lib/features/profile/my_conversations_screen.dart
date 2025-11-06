import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../app/advanced_theme.dart';
import '../../providers/auth_provider.dart';
import '../chat/chat_service.dart';
import '../chat/models/conversation_model.dart';

/// 💬 My Conversations Screen
/// Shows all user conversations from Profile

class MyConversationsScreen extends StatelessWidget {
  const MyConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatService = ChatService();

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('محادثاتي'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Conversation>>(
        stream: chatService.getMyConversations(),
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
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: DarYAdvancedColors.error,
                  ),
                  const SizedBox(height: DarYSpacing.lg),
                  const Text(
                    'حدث خطأ في تحميل المحادثات',
                    style: TextStyle(
                      fontSize: 16,
                      color: DarYAdvancedColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: DarYSpacing.md),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Trigger rebuild
                      (context as Element).markNeedsBuild();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 80,
                    color: DarYAdvancedColors.grey,
                  ),
                  const SizedBox(height: DarYSpacing.lg),
                  const Text(
                    'لا توجد محادثات بعد',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DarYSpacing.sm),
                  const Text(
                    'ابدأ المحادثة مع أصحاب العقارات',
                    style: TextStyle(
                      color: DarYAdvancedColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: DarYSpacing.xl),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('تصفح العقارات'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DarYAdvancedColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: DarYSpacing.xl,
                        vertical: DarYSpacing.md,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final conversations = snapshot.data!;
          final currentUid = authProvider.userId;

          return ListView.separated(
            padding: const EdgeInsets.all(DarYSpacing.md),
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const SizedBox(height: DarYSpacing.sm),
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final hasUnread = !conversation.hasSeenMessage(currentUid);

              return _ConversationTile(
                conversation: conversation,
                hasUnread: hasUnread,
                onTap: () {
                  // TODO: Navigate to chat thread
                  context.push('/chat/${conversation.id}');
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final bool hasUnread;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.hasUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm', 'ar');
    final dateFormat = DateFormat('dd/MM', 'ar');
    final now = DateTime.now();
    final isToday = conversation.lastTimestamp.day == now.day &&
        conversation.lastTimestamp.month == now.month &&
        conversation.lastTimestamp.year == now.year;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DarYRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(DarYSpacing.md),
        decoration: BoxDecoration(
          color: hasUnread 
              ? DarYAdvancedColors.primary.withOpacity(0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(DarYRadius.lg),
          border: Border.all(
            color: hasUnread
                ? DarYAdvancedColors.primary.withOpacity(0.3)
                : DarYAdvancedColors.greyLight,
            width: hasUnread ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Property image
            ClipRRect(
              borderRadius: BorderRadius.circular(DarYRadius.md),
              child: conversation.propertyImage != null
                  ? CachedNetworkImage(
                      imageUrl: conversation.propertyImage!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 60,
                        height: 60,
                        color: DarYAdvancedColors.greyLight,
                      ),
                      errorWidget: (_, __, ___) => Container(
                        width: 60,
                        height: 60,
                        color: DarYAdvancedColors.greyLight,
                        child: const Icon(
                          Icons.home_rounded,
                          color: DarYAdvancedColors.grey,
                        ),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: DarYAdvancedColors.greyLight,
                      child: const Icon(
                        Icons.home_rounded,
                        color: DarYAdvancedColors.grey,
                      ),
                    ),
            ),
            const SizedBox(width: DarYSpacing.md),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.propertyTitle ?? 'محادثة',
                          style: TextStyle(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                            fontSize: 16,
                            color: DarYAdvancedColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: DarYSpacing.sm),
                      Text(
                        isToday
                            ? timeFormat.format(conversation.lastTimestamp)
                            : dateFormat.format(conversation.lastTimestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: hasUnread
                              ? DarYAdvancedColors.primary
                              : DarYAdvancedColors.textTertiary,
                          fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.lastMessage ?? 'لا توجد رسائل',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: hasUnread
                                ? DarYAdvancedColors.textDark
                                : DarYAdvancedColors.textSecondary,
                            fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: DarYSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DarYAdvancedColors.primary,
                            borderRadius: BorderRadius.circular(DarYRadius.full),
                          ),
                          child: const Text(
                            'جديد',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: DarYSpacing.sm),
            Icon(
              Icons.chevron_left_rounded,
              color: hasUnread
                  ? DarYAdvancedColors.primary
                  : DarYAdvancedColors.grey,
            ),
          ],
        ),
      ),
    );
  }
}


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/advanced_theme.dart';

/// 💬 Conversations Screen
/// Lists all chat conversations with demo data fallback

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  List<DemoConversation> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);

    try {
      final jsonString = await rootBundle.loadString('assets/chat/demo_conversations.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      _conversations = jsonData.map((json) => DemoConversation.fromJson(json)).toList();
      debugPrint('✅ Loaded ${_conversations.length} demo conversations');
      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('❌ Error loading conversations: $e');
      // Create default conversations if file not found
      _conversations = _createDefaultConversations();
      setState(() => _isLoading = false);
    }
  }

  List<DemoConversation> _createDefaultConversations() {
    final now = DateTime.now();
    return [
      DemoConversation(
        id: 'conv_001',
        propertyId: 'prop_001',
        propertyTitle: 'شقة فاخرة في العشار',
        propertyImage: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800',
        ownerName: 'أحمد الحسيني',
        ownerAvatar: '',
        lastMessage: 'مرحباً، هل العقار لا يزال متاحاً؟',
        lastMessageTime: _formatTime(now.subtract(const Duration(hours: 2))),
        unreadCount: 2,
        isOnline: true,
      ),
      DemoConversation(
        id: 'conv_002',
        propertyId: 'prop_005',
        propertyTitle: 'بيت عائلي في الجبيلة',
        propertyImage: 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=800',
        ownerName: 'فاطمة العلي',
        ownerAvatar: '',
        lastMessage: 'شكراً على الاستفسار',
        lastMessageTime: _formatTime(now.subtract(const Duration(days: 1))),
        unreadCount: 0,
        isOnline: false,
      ),
      DemoConversation(
        id: 'conv_003',
        propertyId: 'prop_010',
        propertyTitle: 'أرض استثمارية في التويسة',
        propertyImage: 'https://images.unsplash.com/photo-1605146769289-440113cc3d00?w=800',
        ownerName: 'محمد الجبوري',
        ownerAvatar: '',
        lastMessage: 'متى يمكنني زيارة الموقع؟',
        lastMessageTime: _formatTime(now.subtract(const Duration(days: 2))),
        unreadCount: 1,
        isOnline: false,
      ),
    ];
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return 'منذ ${diff.inMinutes} دقيقة';
      }
      return 'منذ ${diff.inHours} ساعة';
    } else if (diff.inDays == 1) {
      return 'أمس';
    } else {
      return 'منذ ${diff.inDays} أيام';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('المحادثات'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 100,
                        color: DarYAdvancedColors.textTertiary,
                      ),
                      const SizedBox(height: DarYSpacing.lg),
                      const Text(
                        'لا توجد محادثات بعد',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.sm),
                      const Text(
                        'ابدأ المحادثة مع أصحاب العقارات',
                        style: TextStyle(
                          color: DarYAdvancedColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.xl),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.search_rounded),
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
                )
              : ListView.builder(
                  physics: const ClampingScrollPhysics(), // Faster scrolling
                  cacheExtent: 500, // Cache more for smoother scrolling
                  padding: const EdgeInsets.all(DarYSpacing.sm),
                  itemCount: _conversations.length,
                  itemBuilder: (context, index) {
                    final conversation = _conversations[index];
                    return RepaintBoundary(
                      key: ValueKey('conversation_${conversation.id}'),
                      child: _buildConversationTile(conversation, index),
                    );
                  },
                ),
    );
  }

  Widget _buildConversationTile(DemoConversation conversation, int index) {
    final theme = Theme.of(context);
    // lastMessageTime is already formatted as a readable string
    final timeDisplay = conversation.lastMessageTime;

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('محادثة مع ${conversation.ownerName}'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(DarYRadius.md),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: DarYSpacing.sm,
          vertical: DarYSpacing.xs,
        ),
        padding: const EdgeInsets.all(DarYSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(DarYRadius.md),
          border: Border.all(
            color: conversation.unreadCount > 0
                ? DarYAdvancedColors.primary.withOpacity(0.3)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar with online indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: DarYAdvancedColors.greyLight,
                  backgroundImage: CachedNetworkImageProvider(conversation.ownerAvatar),
                ),
                if (conversation.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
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
                          conversation.ownerName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: conversation.unreadCount > 0
                                ? FontWeight.bold
                                : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        timeDisplay,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: DarYAdvancedColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conversation.propertyTitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: DarYAdvancedColors.primary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.lastMessage,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: conversation.unreadCount > 0
                                ? DarYAdvancedColors.textPrimary
                                : DarYAdvancedColors.textSecondary,
                            fontWeight: conversation.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (conversation.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DarYAdvancedColors.primary,
                            borderRadius: BorderRadius.circular(DarYRadius.sm),
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Property thumbnail
            const SizedBox(width: DarYSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(DarYRadius.sm),
              child: CachedNetworkImage(
                imageUrl: conversation.propertyImage,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: DarYAdvancedColors.greyLight,
                ),
                errorWidget: (_, __, ___) => Container(
                  color: DarYAdvancedColors.greyLight,
                  child: const Icon(
                    Icons.home_rounded,
                    color: DarYAdvancedColors.grey,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Demo Conversation Model
class DemoConversation {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String propertyImage;
  final String ownerName;
  final String ownerAvatar;
  final String lastMessage;
  final String lastMessageTime;
  final int unreadCount;
  final bool isOnline;

  DemoConversation({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyImage,
    required this.ownerName,
    required this.ownerAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.isOnline,
  });

  factory DemoConversation.fromJson(Map<String, dynamic> json) {
    return DemoConversation(
      id: json['id'] ?? '',
      propertyId: json['property_id'] ?? '',
      propertyTitle: json['property_title'] ?? '',
      propertyImage: json['property_image'] ?? '',
      ownerName: json['owner_name'] ?? '',
      ownerAvatar: json['owner_avatar'] ?? '',
      lastMessage: json['last_message'] ?? '',
      lastMessageTime: json['last_message_time'] ?? '',
      unreadCount: json['unread_count'] ?? 0,
      isOnline: json['is_online'] ?? false,
    );
  }
}

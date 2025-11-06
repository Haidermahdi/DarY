import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../app/advanced_theme.dart';
import '../../app/demo_user.dart';

/// 📈 بورصة العقار Screen
/// أخبار العقارات مع تعليقات وصور

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('بورصة العقار'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showCreatePostDialog(context),
            tooltip: 'إنشاء خبر جديد',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('market_news')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: DarYSpacing.md),
                  Text('حدث خطأ: ${snapshot.error}'),
                ],
              ),
            );
          }

          final posts = snapshot.data?.docs ?? [];

          if (posts.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Refresh handled by stream
            },
            child: ListView.builder(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(), // Faster scrolling
              cacheExtent: 500, // Cache more for smoother scrolling
              padding: const EdgeInsets.all(DarYSpacing.md),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final post = posts[index];
                return RepaintBoundary(
                  key: ValueKey('post_${post.id}'),
                  child: _PostCard(post: post),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePostDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('خبر جديد'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(DarYSpacing.xl),
            decoration: BoxDecoration(
              color: DarYAdvancedColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              size: 64,
              color: DarYAdvancedColors.primary,
            ),
          ),
          const SizedBox(height: DarYSpacing.lg),
          Text(
            'لا توجد أخبار حالياً',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DarYAdvancedColors.textDark,
                ),
          ),
          const SizedBox(height: DarYSpacing.sm),
          Text(
            'كن أول من يشارك خبراً عن سوق العقارات',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DarYSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => _showCreatePostDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('إنشاء خبر جديد'),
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

  Future<void> _showCreatePostDialog(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _CreatePostSheet(),
    );
  }
}

class _PostCard extends StatelessWidget {
  final QueryDocumentSnapshot post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final data = post.data() as Map<String, dynamic>;
    final authorName = data['author_name'] ?? 'مستخدم';
    final authorPhoto = data['author_photo'];
    final content = data['content'] ?? '';
    final images = List<String>.from(data['images'] ?? []);
    final documents = List<String>.from(data['documents'] ?? []);
    final likes = List<String>.from(data['likes'] ?? []);
    final commentsCount = data['comments_count'] ?? 0;
    final createdAt = (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now();

    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'demo-user';

    return Container(
      margin: const EdgeInsets.only(bottom: DarYSpacing.lg),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: DarYAdvancedColors.primary.withOpacity(0.1),
                  backgroundImage: authorPhoto != null
                      ? CachedNetworkImageProvider(authorPhoto)
                      : null,
                  child: authorPhoto == null
                      ? const Icon(Icons.person, color: DarYAdvancedColors.primary)
                      : null,
                ),
                const SizedBox(width: DarYSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: DarYAdvancedColors.textDark,
                        ),
                      ),
                      Text(
                        _formatDate(createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: DarYAdvancedColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: DarYAdvancedColors.textSecondary),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Content
          if (content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
              child: Text(
                content,
                style: const TextStyle(
                  fontSize: 15,
                  color: DarYAdvancedColors.textDark,
                  height: 1.5,
                ),
              ),
            ),

          // Images
          if (images.isNotEmpty) ...[
            const SizedBox(height: DarYSpacing.md),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(), // Faster scrolling
                cacheExtent: 200, // Cache for smoother horizontal scrolling
                padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(left: DarYSpacing.sm),
                    width: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(DarYRadius.md),
                      image: DecorationImage(
                        image: CachedNetworkImageProvider(images[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Documents
          if (documents.isNotEmpty) ...[
            const SizedBox(height: DarYSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
              child: Wrap(
                spacing: DarYSpacing.sm,
                runSpacing: DarYSpacing.sm,
                children: documents.map((doc) {
                  return Chip(
                    avatar: const Icon(Icons.insert_drive_file, size: 18),
                    label: Text(_getFileName(doc)),
                    backgroundColor: DarYAdvancedColors.primary.withOpacity(0.1),
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      color: DarYAdvancedColors.primary,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // Actions
          Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: Row(
              children: [
                _ActionButton(
                  icon: likes.contains(currentUserId)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  label: likes.length.toString(),
                  color: likes.contains(currentUserId) ? Colors.red : DarYAdvancedColors.textSecondary,
                  onTap: () => _toggleLike(post.id, currentUserId),
                ),
                const SizedBox(width: DarYSpacing.xl),
                _ActionButton(
                  icon: Icons.comment_outlined,
                  label: commentsCount.toString(),
                  color: DarYAdvancedColors.textSecondary,
                  onTap: () => _showComments(context, post.id),
                ),
                const Spacer(),
                _ActionButton(
                  icon: Icons.share_outlined,
                  label: 'مشاركة',
                  color: DarYAdvancedColors.textSecondary,
                  onTap: () {},
                ),
              ],
            ),
          ),

          // Comments Preview
          if (commentsCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DarYSpacing.md,
                0,
                DarYSpacing.md,
                DarYSpacing.md,
              ),
              child: TextButton(
                onPressed: () => _showComments(context, post.id),
                child: Text('عرض $commentsCount تعليق'),
              ),
            ),
        ],
      ),
    );
  }

  void _toggleLike(String postId, String userId) {
    final postRef = FirebaseFirestore.instance.collection('market_news').doc(postId);
    postRef.get().then((doc) {
      if (doc.exists) {
        final data = doc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);
        
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        
        postRef.update({'likes': likes});
      }
    });
  }

  void _showComments(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CommentsSheet(postId: postId),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'منذ ${difference.inMinutes} دقيقة';
      }
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    }
    return DateFormat('yyyy/MM/dd').format(date);
  }

  String _getFileName(String url) {
    final uri = Uri.parse(url);
    final path = uri.pathSegments.last;
    return path.length > 20 ? '${path.substring(0, 20)}...' : path;
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DarYRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DarYSpacing.sm,
          vertical: DarYSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: DarYSpacing.xs),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet();

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final _contentController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _picker = ImagePicker();
  final List<String> _images = [];
  final List<String> _documents = [];
  bool _isUploading = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (mounted) {
      setState(() {
        // In production, upload to Firebase Storage
        _images.addAll(images.map((e) => e.path));
      });
    }
  }

  Future<void> _pickDocuments() async {
    // In production, use file_picker package
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ميزة رفع المستندات قريباً')),
      );
    }
  }

  Future<void> _submitPost() async {
    if (_contentController.text.trim().isEmpty && _images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال محتوى أو إضافة صورة')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final user = _auth.currentUser;
      final userName = user?.displayName ?? DemoUser.getUserDisplayName();
      final userPhoto = user?.photoURL ?? DemoUser.getUserPhotoURL();

      await _firestore.collection('market_news').add({
        'author_id': user?.uid ?? 'demo-user',
        'author_name': userName,
        'author_photo': userPhoto,
        'content': _contentController.text.trim(),
        'images': _images,
        'documents': _documents,
        'likes': [],
        'comments_count': 0,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم نشر الخبر بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: DarYAdvancedColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(DarYRadius.xl)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DarYAdvancedColors.greyLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                    const Spacer(),
                    const Text(
                      'إنشاء خبر جديد',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _isUploading ? null : _submitPost,
                      child: _isUploading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'نشر',
                              style: TextStyle(
                                color: DarYAdvancedColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(DarYSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _contentController,
                        maxLines: null,
                        decoration: const InputDecoration(
                          hintText: 'ماذا تريد أن تشارك؟',
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: DarYSpacing.lg),
                      
                      // Images Preview
                      if (_images.isNotEmpty)
                        Wrap(
                          spacing: DarYSpacing.sm,
                          runSpacing: DarYSpacing.sm,
                          children: _images.asMap().entries.map((entry) {
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(DarYRadius.md),
                                  child: entry.value.startsWith('http')
                                      ? CachedNetworkImage(
                                          imageUrl: entry.value,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          memCacheWidth: 200, // 2x for better quality
                                          memCacheHeight: 200,
                                          placeholder: (context, url) => Container(
                                            width: 100,
                                            height: 100,
                                            color: Colors.grey.shade200,
                                            child: const Center(
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            width: 100,
                                            height: 100,
                                            color: Colors.grey.shade200,
                                            child: const Icon(Icons.image, size: 32),
                                          ),
                                        )
                                      : Image.file(
                                          File(entry.value),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: IconButton(
                                    icon: const Icon(Icons.close, size: 20),
                                    color: Colors.white,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black54,
                                      padding: const EdgeInsets.all(4),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _images.removeAt(entry.key);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),

              // Bottom Actions
              Container(
                padding: const EdgeInsets.all(DarYSpacing.md),
                decoration: const BoxDecoration(
                  color: DarYAdvancedColors.background,
                  border: Border(
                    top: BorderSide(color: DarYAdvancedColors.greyLight),
                  ),
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.image_outlined),
                        onPressed: _pickImages,
                        tooltip: 'إضافة صورة',
                      ),
                      IconButton(
                        icon: const Icon(Icons.insert_drive_file_outlined),
                        onPressed: _pickDocuments,
                        tooltip: 'إضافة مستند',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final String postId;

  const _CommentsSheet({required this.postId});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _commentController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    try {
      final user = _auth.currentUser;
      await _firestore
          .collection('market_news')
          .doc(widget.postId)
          .collection('comments')
          .add({
        'author_id': user?.uid ?? 'demo-user',
        'author_name': user?.displayName ?? DemoUser.getUserDisplayName(),
        'author_photo': user?.photoURL ?? DemoUser.getUserPhotoURL(),
        'content': text,
        'created_at': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('market_news').doc(widget.postId).update({
        'comments_count': FieldValue.increment(1),
      });

      _commentController.clear();
      
      if (mounted) {
        // Focus will automatically move to show the new comment
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, sheetScrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: DarYAdvancedColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(DarYRadius.xl)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DarYAdvancedColors.greyLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
                child: Row(
                  children: [
                    const Text(
                      'التعليقات',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('market_news')
                      .doc(widget.postId)
                      .collection('comments')
                      .orderBy('created_at', descending: false)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final comments = snapshot.data?.docs ?? [];

                    if (comments.isEmpty) {
                      return const Center(
                        child: Text('لا توجد تعليقات بعد'),
                      );
                    }

                    return ListView.builder(
                      controller: sheetScrollController,
                      physics: const ClampingScrollPhysics(), // Faster scrolling
                      cacheExtent: 500, // Cache more for smoother scrolling
                      padding: const EdgeInsets.all(DarYSpacing.md),
                      reverse: false,
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index].data() as Map<String, dynamic>;
                        return RepaintBoundary(
                          key: ValueKey('comment_${comments[index].id}'),
                          child: _CommentItem(comment: comment),
                        );
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.only(
                  left: DarYSpacing.md,
                  right: DarYSpacing.md,
                  top: DarYSpacing.md,
                  bottom: MediaQuery.of(context).viewInsets.bottom + DarYSpacing.md,
                ),
                decoration: const BoxDecoration(
                  color: DarYAdvancedColors.background,
                  border: Border(
                    top: BorderSide(color: DarYAdvancedColors.greyLight),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'اكتب تعليقاً...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(DarYRadius.full),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: DarYSpacing.md,
                              vertical: DarYSpacing.sm,
                            ),
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submitComment(),
                        ),
                      ),
                      const SizedBox(width: DarYSpacing.sm),
                      IconButton(
                        icon: const Icon(Icons.send, color: DarYAdvancedColors.primary),
                        onPressed: _submitComment,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentItem extends StatelessWidget {
  final Map<String, dynamic> comment;

  const _CommentItem({required this.comment});

  @override
  Widget build(BuildContext context) {
    final authorName = comment['author_name'] ?? 'مستخدم';
    final authorPhoto = comment['author_photo'];
    final content = comment['content'] ?? '';
    final createdAt = (comment['created_at'] as Timestamp?)?.toDate() ?? DateTime.now();

    return Padding(
      padding: const EdgeInsets.only(bottom: DarYSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: DarYAdvancedColors.primary.withOpacity(0.1),
            backgroundImage: authorPhoto != null
                ? CachedNetworkImageProvider(authorPhoto)
                : null,
            child: authorPhoto == null
                ? const Icon(Icons.person, size: 18, color: DarYAdvancedColors.primary)
                : null,
          ),
          const SizedBox(width: DarYSpacing.sm),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.background,
                borderRadius: BorderRadius.circular(DarYRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authorName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd, HH:mm').format(createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: DarYAdvancedColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


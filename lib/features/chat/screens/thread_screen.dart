import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../../../models/thread.dart';
import '../../../models/message.dart';
import '../../../repositories/chat_repo.dart';
import '../../../repositories/auth_repo.dart';
import '../../../services/storage_service.dart' show FirebaseStorageService;
import '../widgets/message_bubble.dart';
import '../../common/empty_state.dart';

class ThreadScreen extends ConsumerStatefulWidget {
  final String threadId;

  const ThreadScreen({super.key, required this.threadId});

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  List<File> _attachments = [];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() {
        _attachments.addAll(images.map((file) => File(file.path)));
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty && _attachments.isEmpty) return;

    final authRepo = ref.read(authRepoProvider);
    if (authRepo == null) return;

    final chatRepo = ref.read(chatRepoProvider);
    final threads = await chatRepo.threadsStream(authRepo.id).first;
    final thread = threads.firstWhere((t) => t.id == widget.threadId);

    final otherParticipantId = thread.participants
        .firstWhere((id) => id != authRepo.id);

    List<String> attachmentUrls = [];
    if (_attachments.isNotEmpty) {
      final storageService = FirebaseStorageService();
      // Upload images to Firebase Storage
      for (final attachment in _attachments) {
        try {
          final url = await storageService.uploadMessageAttachment(
            conversationId: widget.threadId,
            imageFile: attachment,
            fileName: '${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          attachmentUrls.add(url);
        } catch (e) {
          debugPrint('Error uploading attachment: $e');
        }
      }
    }

    await chatRepo.sendMessage(
      threadId: widget.threadId,
      senderId: authRepo.id,
      receiverId: otherParticipantId,
      body: _messageController.text.trim(),
      attachments: attachmentUrls,
    );

    _messageController.clear();
    setState(() => _attachments.clear());

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.watch(authRepoProvider);
    if (authRepo == null) {
      return const Scaffold(
        body: Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    final chatRepo = ref.watch(chatRepoProvider);
    final messagesStream = chatRepo.messagesStream(widget.threadId);

    // Mark as read
    chatRepo.markAsRead(widget.threadId, authRepo.id);

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<List<Thread>>(
          stream: chatRepo.threadsStream(authRepo.id),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final thread = snapshot.data!.firstWhere(
                (t) => t.id == widget.threadId,
                orElse: () => Thread(id: widget.threadId, participants: []),
              );
              final otherId = thread.participants.firstWhere(
                (id) => id != authRepo.id,
                orElse: () => '',
              );
              if (otherId.isNotEmpty && otherId.length > 8) {
                return Text('المحادثة ${otherId.substring(0, 8)}...');
              }
              return const Text('المحادثة');
            }
            return const Text('المحادثة');
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: messagesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('خطأ: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const EmptyState(
                    message: 'لا توجد رسائل بعد',
                    icon: Icons.chat_bubble_outline,
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    final isMe = message.senderId == authRepo.id;
                    return MessageBubble(
                      message: message,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          if (_attachments.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _attachments.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        Image.file(
                          _attachments[index],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _attachments.removeAt(index);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.image_outlined),
                      onPressed: _pickImages,
                      tooltip: 'إضافة صورة',
                    ),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالة...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _sendMessage,
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(12),
                      ),
                      child: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import '../chat/conversations_screen.dart';

/// 💬 My Chats Screen (Wrapper)
/// Redirects to ConversationsScreen with proper context

class MyChatsScreen extends StatelessWidget {
  const MyChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simply show the conversations screen
    return const ConversationsScreen();
  }
}


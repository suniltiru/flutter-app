import 'package:flutter/material.dart';
import '../../chat/screens/chat_screen.dart';

class ClientChatScreen extends StatelessWidget {
  final String chatId;

  const ClientChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  Widget build(BuildContext context) {
    return ChatScreen(
      chatId: chatId,
      muaName: chatId,
    );
  }
}

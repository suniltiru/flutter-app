import 'package:flutter/material.dart';
import '../../shared/models/chat_model.dart';
import '../../shared/models/message_model.dart';

class ChatProvider extends ChangeNotifier {
  List<ChatModel> _chats = [];
  List<MessageModel> _messages = [];
  ChatModel? _selectedChat;
  bool _isLoading = false;
  bool _isSendingMessage = false;
  String _searchQuery = '';

  List<ChatModel> get chats => _chats;
  List<MessageModel> get messages => _messages;
  ChatModel? get selectedChat => _selectedChat;
  bool get isLoading => _isLoading;
  bool get isSendingMessage => _isSendingMessage;
  String get searchQuery => _searchQuery;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setSendingMessage(bool sending) {
    _isSendingMessage = sending;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedChat(ChatModel? chat) {
    _selectedChat = chat;
    notifyListeners();
  }

  Future<void> loadChats() async {
    setLoading(true);

    await Future.delayed(const Duration(seconds: 1));

    _chats = [];

    setLoading(false);
    notifyListeners();
  }

  Future<void> loadMessages(String chatId) async {
    setLoading(true);

    await Future.delayed(const Duration(milliseconds: 500));

    // Example messages for demo - different messages for different chats
    final now = DateTime.now();
    
    if (chatId == 'chat_1') {
      // Chat with Sarah Johnson - Bridal makeup inquiry
      _messages = [
        MessageModel(
          id: '1',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Hi! Can you do my makeup for my wedding?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 2)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '2',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Of course! I\'d love to help with your wedding makeup. When is the big day?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 55)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '3',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Next month! June 15th. I want something classic and elegant.',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '4',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Perfect! That sounds beautiful. I offer bridal makeup packages. Can we schedule a consultation?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 45)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '5',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Yes! How much does it cost?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 40)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '6',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'My bridal makeup starts at €150. Would you like to book a time?',
          type: 'text',
          timestamp: now.subtract(const Duration(minutes: 20)),
          isRead: false,
          readBy: [],
        ),
      ];
    } else if (chatId == 'chat_2') {
      // Chat with Emma Wilson - Confirmed booking
      _messages = [
        MessageModel(
          id: '1',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Hi! Thank you for booking with me. I\'m looking forward to working with you!',
          type: 'text',
          timestamp: now.subtract(const Duration(days: 1, hours: 2)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '2',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Thank you! I\'m so excited. What should I prepare for the appointment?',
          type: 'text',
          timestamp: now.subtract(const Duration(days: 1)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '3',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Just come with clean skin and any inspiration photos you have. I\'ll bring all the products!',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 23)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '4',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Perfect! See you tomorrow at 10 AM.',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 22)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '5',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Thank you for the booking! See you tomorrow at 10 AM.',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1)),
          isRead: true,
          readBy: ['current_user'],
        ),
      ];
    } else {
      // Default messages
      _messages = [
        MessageModel(
          id: '1',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Hello! Thank you for your interest. How can I help you?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 2)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '2',
          chatId: chatId,
          senderId: 'current_user',
          message: 'Hi! I\'m looking for bridal makeup for my wedding day.',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 45)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '3',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'Great! When is your wedding?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
          isRead: true,
          readBy: ['current_user'],
        ),
        MessageModel(
          id: '4',
          chatId: chatId,
          senderId: 'current_user',
          message: 'June 15th. What are your available time slots?',
          type: 'text',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 15)),
          isRead: true,
          readBy: ['mua_id'],
        ),
        MessageModel(
          id: '5',
          chatId: chatId,
          senderId: 'mua_id',
          message: 'I still have availability on June 15th! I\'d be happy to send you my portfolio.',
          type: 'text',
          timestamp: now.subtract(const Duration(minutes: 45)),
          isRead: true,
          readBy: ['current_user'],
        ),
      ];
    }

    setLoading(false);
    notifyListeners();
  }

  Future<bool> sendMessage({
    required String chatId,
    required String content,
    String? messageType,
    String? mediaUrl,
    Map<String, dynamic>? metadata,
  }) async {
    setSendingMessage(true);

    await Future.delayed(const Duration(milliseconds: 300));

    final newMessage = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: chatId,
      senderId: 'current_user',
      message: content,
      type: messageType ?? 'text',
      timestamp: DateTime.now(),
      isRead: false,
      readBy: [],
      audioUrl: messageType == 'audio' ? mediaUrl : null,
      imageUrl: messageType == 'image' ? mediaUrl : null,
      fileUrl: messageType == 'file' ? mediaUrl : null,
      duration: metadata?['duration']?.toString(),
      fileName: metadata?['fileName'],
    );

    _messages.add(newMessage);

    setSendingMessage(false);
    notifyListeners();
    return true;
  }

  Future<String?> createOrGetChat({
    required String clientId,
    required String muaId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  Future<bool> sendTextMessage(String content) async {
    if (_selectedChat == null) return false;

    return await sendMessage(
      chatId: _selectedChat!.id,
      content: content,
      messageType: 'text',
    );
  }

  Future<bool> sendImageMessage(String imageUrl) async {
    if (_selectedChat == null) return false;

    return await sendMessage(
      chatId: _selectedChat!.id,
      content: 'Image',
      messageType: 'image',
      mediaUrl: imageUrl,
    );
  }

  Future<bool> sendAudioMessage(String audioUrl, int duration) async {
    if (_selectedChat == null) return false;

    return await sendMessage(
      chatId: _selectedChat!.id,
      content: 'Audio message',
      messageType: 'audio',
      mediaUrl: audioUrl,
      metadata: {'duration': duration},
    );
  }

  Future<bool> sendFileMessage(
      String fileUrl, String fileName, int fileSize) async {
    if (_selectedChat == null) return false;

    return await sendMessage(
      chatId: _selectedChat!.id,
      content: fileName,
      messageType: 'file',
      mediaUrl: fileUrl,
      metadata: {
        'fileName': fileName,
        'fileSize': fileSize,
      },
    );
  }

  List<ChatModel> getFilteredChats() {
    if (_searchQuery.isEmpty) {
      return _chats;
    }

    return _chats.where((chat) {
      return chat.channelName
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  int getUnreadCount() {
    return _chats.fold(0, (total, chat) {
      return total + (chat.unreadCount['current_user_id'] ?? 0);
    });
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  void clearChats() {
    _chats = [];
    _selectedChat = null;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}

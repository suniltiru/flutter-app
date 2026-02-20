import 'dart:convert';
import 'logger_service.dart';
import 'package:http/http.dart' as http;
import '../../shared/models/chat_model.dart';
import '../../shared/models/message_model.dart';

class SocketChatService {
  static const String baseUrl =
      'http://localhost:3000'; // Replace with your backend URL
  static final Map<String, List<MessageModel>> _messageCache = {};
  static final Map<String, Function(MessageModel)> _messageListeners = {};

  // Create or get chat room
  static Future<String> createChatRoom({
    required String clientId,
    required String muaId,
    String? channelName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/chats'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'clientId': clientId,
          'muaId': muaId,
          'channelName': channelName ?? 'Chat',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['chatId'];
      } else {
        // Return mock chat ID for demo
        return 'chat_${clientId}_$muaId';
      }
    } catch (e) {
      // Return mock chat ID for demo
      return 'chat_${clientId}_$muaId';
    }
  }

  // Send text message
  static Future<void> sendTextMessage({
    required String chatId,
    required String senderId,
    required String message,
  }) async {
    try {
      final newMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: chatId,
        senderId: senderId,
        message: message,
        type: 'text',
        timestamp: DateTime.now(),
        isRead: false,
        readBy: [senderId],
      );

      // Add to cache
      _messageCache.putIfAbsent(chatId, () => []).add(newMessage);

      // Notify listeners
      _messageListeners[chatId]?.call(newMessage);

      // Send to server (mock for now)
      await http.post(
        Uri.parse('$baseUrl/api/chats/$chatId/messages'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(newMessage.toMap()),
      );
    } catch (e) {
      // Handle error - message still added to cache for demo
      LoggerService.debug('Failed to send message: $e');
    }
  }

  // Send voice message
  static Future<void> sendVoiceMessage({
    required String chatId,
    required String senderId,
    required String audioPath,
    required String duration,
  }) async {
    try {
      final newMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: chatId,
        senderId: senderId,
        message: 'Voice message',
        audioUrl: audioPath, // For demo, use local path
        duration: duration,
        type: 'voice',
        timestamp: DateTime.now(),
        isRead: false,
        readBy: [senderId],
      );

      // Add to cache
      _messageCache.putIfAbsent(chatId, () => []).add(newMessage);

      // Notify listeners
      _messageListeners[chatId]?.call(newMessage);
    } catch (e) {
      LoggerService.debug('Failed to send voice message: $e');
    }
  }

  // Send image message
  static Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String imagePath,
  }) async {
    try {
      final newMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: chatId,
        senderId: senderId,
        message: 'Image',
        imageUrl: imagePath, // For demo, use local path
        type: 'image',
        timestamp: DateTime.now(),
        isRead: false,
        readBy: [senderId],
      );

      // Add to cache
      _messageCache.putIfAbsent(chatId, () => []).add(newMessage);

      // Notify listeners
      _messageListeners[chatId]?.call(newMessage);
    } catch (e) {
      LoggerService.debug('Failed to send image message: $e');
    }
  }

  // Get chat messages (mock data for demo)
  static List<MessageModel> getChatMessages(String chatId) {
    return _messageCache[chatId] ?? _getMockMessages(chatId);
  }

  // Get user chats (mock data for demo)
  static List<ChatModel> getUserChats(String userId) {
    return _getMockChats(userId);
  }

  // Add message listener
  static void addMessageListener(
      String chatId, Function(MessageModel) listener) {
    _messageListeners[chatId] = listener;
  }

  // Remove message listener
  static void removeMessageListener(String chatId) {
    _messageListeners.remove(chatId);
  }

  // Mock messages for demo
  static List<MessageModel> _getMockMessages(String chatId) {
    final now = DateTime.now();
    return [
      MessageModel(
        id: '1',
        chatId: chatId,
        senderId: 'mua_1',
        message:
            'Hi! I\'m available for your appointment. What style are you looking for?',
        type: 'text',
        timestamp: now.subtract(const Duration(minutes: 30)),
        isRead: true,
        readBy: ['client_1', 'mua_1'],
      ),
      MessageModel(
        id: '2',
        chatId: chatId,
        senderId: 'client_1',
        message: 'I\'m looking for a natural bridal look for my wedding!',
        type: 'text',
        timestamp: now.subtract(const Duration(minutes: 25)),
        isRead: true,
        readBy: ['client_1', 'mua_1'],
      ),
      MessageModel(
        id: '3',
        chatId: chatId,
        senderId: 'mua_1',
        message:
            'Perfect! I specialize in bridal makeup. When is your wedding?',
        type: 'text',
        timestamp: now.subtract(const Duration(minutes: 20)),
        isRead: false,
        readBy: ['mua_1'],
      ),
    ];
  }

  // Mock chats for demo
  static List<ChatModel> _getMockChats(String userId) {
    final now = DateTime.now();
    return [
      ChatModel(
        id: 'chat_1',
        participants: [userId, 'mua_1'],
        lastMessage:
            'Perfect! I specialize in bridal makeup. When is your wedding?',
        lastMessageTime: now.subtract(const Duration(minutes: 20)),
        unreadCount: {userId: 1, 'mua_1': 0},
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(minutes: 20)),
        channelName: 'Sarah Johnson',
      ),
      ChatModel(
        id: 'chat_2',
        participants: [userId, 'mua_2'],
        lastMessage: 'Thank you for the booking! See you tomorrow at 10 AM.',
        lastMessageTime: now.subtract(const Duration(hours: 1)),
        unreadCount: {userId: 0, 'mua_2': 0},
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 1)),
        channelName: 'Emma Wilson',
      ),
      ChatModel(
        id: 'chat_3',
        participants: [userId, 'mua_3'],
        lastMessage: 'I can do a glamorous evening look for your party!',
        lastMessageTime: now.subtract(const Duration(hours: 3)),
        unreadCount: {userId: 0, 'mua_3': 0},
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        channelName: 'Lisa Chen',
      ),
    ];
  }
}

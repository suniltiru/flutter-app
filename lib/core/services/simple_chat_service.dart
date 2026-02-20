import 'logger_service.dart';

class SimpleChatService {
  static List<Map<String, dynamic>> _chats = [
    {
      'id': '1',
      'name': 'Sarah Johnson',
      'lastMessage': 'Thanks for the amazing makeup!',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'unreadCount': 2,
      'avatar': 'assets/images/placeholders/avatar1.jpg',
    },
    {
      'id': '2',
      'name': 'Emma Wilson',
      'lastMessage': 'Can we reschedule for tomorrow?',
      'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
      'unreadCount': 0,
      'avatar': 'assets/images/placeholders/avatar2.jpg',
    },
    {
      'id': '3',
      'name': 'Lisa Chen',
      'lastMessage': 'Perfect! See you at 3 PM',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'unreadCount': 1,
      'avatar': 'assets/images/placeholders/avatar3.jpg',
    },
  ];

  static List<Map<String, dynamic>> _messages = [
    {
      'id': '1',
      'senderId': 'current_user_id',
      'message': 'Hi Sarah! How are you?',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 10)),
      'type': 'text',
    },
    {
      'id': '2',
      'senderId': '1',
      'message': 'Hello! I\'m great, thanks for asking! How was your day?',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 8)),
      'type': 'text',
    },
    {
      'id': '3',
      'senderId': 'current_user_id',
      'message':
          'It was wonderful! I had a great time with the makeup session.',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 6)),
      'type': 'text',
    },
    {
      'id': '4',
      'senderId': '1',
      'message': 'Thanks for the amazing makeup!',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'type': 'text',
    },
  ];

  static Future<List<Map<String, dynamic>>> getChats(String userId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return chats for the user
    return List.from(_chats);
  }

  static Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    // Return messages for the chat
    return List.from(_messages);
  }

  static Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String message,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 200));

    // Add new message to the list
    final newMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'senderId': senderId,
      'message': message,
      'timestamp': DateTime.now(),
      'type': 'text',
    };

    _messages.add(newMessage);
  }

  static Future<void> markAsRead(String chatId, String userId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 100));

    // Find and update the chat
    final chatIndex = _chats.indexWhere((chat) => chat['id'] == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex]['unreadCount'] = 0;
    }
  }

  static Future<void> deleteMessage(String messageId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 200));

    // Remove message from the list
    _messages.removeWhere((message) => message['id'] == messageId);
  }

  static Future<void> blockUser(String userId, String blockedUserId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    // Remove chat with blocked user
    _chats.removeWhere((chat) => chat['id'] == blockedUserId);
  }

  static Future<void> reportUser(
      String userId, String reportedUserId, String reason) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    LoggerService.debug('User $reportedUserId reported for: $reason');
  }

  static Future<Map<String, dynamic>> getChatDetails(String chatId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 200));

    // Find chat details
    final chat = _chats.firstWhere(
      (chat) => chat['id'] == chatId,
      orElse: () => {
        'id': chatId,
        'name': 'Unknown User',
        'avatar': 'assets/images/placeholders/avatar4.jpg',
        'timestamp': DateTime.now(),
        'unreadCount': 0,
      },
    );

    return chat;
  }

  static Future<List<Map<String, dynamic>>> searchChats(String query) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));

    if (query.isEmpty) {
      return getChats('current_user_id');
    }

    // Filter chats by name
    return _chats.where((chat) {
      final name = chat['name']?.toString().toLowerCase() ?? '';
      return name.contains(query.toLowerCase());
    }).toList();
  }

  static Future<void> createChat(String userId, String otherUserId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Create new chat
    final newChat = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': 'New Contact',
      'lastMessage': 'Chat started',
      'timestamp': DateTime.now(),
      'unreadCount': 0,
      'avatar': 'assets/images/placeholders/avatar5.jpg',
    };

    _chats.add(newChat);
  }
}

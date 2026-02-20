class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String message;
  final String type; // 'text', 'voice', 'image', 'file'
  final DateTime timestamp;
  final bool isRead;
  final List<String> readBy;
  final String? audioUrl;
  final String? imageUrl;
  final String? fileUrl;
  final String? duration; // For voice messages
  final String? fileName; // For file messages
  
  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
    required this.readBy,
    this.audioUrl,
    this.imageUrl,
    this.fileUrl,
    this.duration,
    this.fileName,
  });
  
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'text',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']?.millisecondsSinceEpoch ?? 0),
      isRead: map['isRead'] ?? false,
      readBy: List<String>.from(map['readBy'] ?? []),
      audioUrl: map['audioUrl'],
      imageUrl: map['imageUrl'],
      fileUrl: map['fileUrl'],
      duration: map['duration'],
      fileName: map['fileName'],
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'message': message,
      'type': type,
      'timestamp': timestamp,
      'isRead': isRead,
      'readBy': readBy,
      'audioUrl': audioUrl,
      'imageUrl': imageUrl,
      'fileUrl': fileUrl,
      'duration': duration,
      'fileName': fileName,
    };
  }
}

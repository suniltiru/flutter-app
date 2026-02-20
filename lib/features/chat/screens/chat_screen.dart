import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import '../../../core/services/logger_service.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../shared/widgets/notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import '../../mua/screens/mua_profile_screen.dart';
import '../../client/screens/booking_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:async';
import 'package:image_picker/image_picker.dart';

// Message type enum
enum MessageType { text, voice, image, file }

// Message class
class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String message;
  final DateTime timestamp;
  final MessageType type;
  final String? mediaUrl;
  final Map<String, dynamic>? metadata;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.message,
    required this.timestamp,
    required this.type,
    this.mediaUrl,
    this.metadata,
  });

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] ?? '',
      chatId: map['chat_id'] ?? '',
      senderId: map['sender_id'] ?? '',
      message: map['content'] ?? '',
      timestamp:
          DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      type: _getMessageType(map['message_type'] ?? 'text'),
      mediaUrl: map['media_url'],
      metadata: map['metadata'],
    );
  }

  static MessageType _getMessageType(String type) {
    switch (type) {
      case 'voice':
        return MessageType.voice;
      case 'image':
        return MessageType.image;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }
}

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String? clientId;
  final String? muaId;
  final String? muaName;
  final String? muaImage;

  const ChatScreen({
    Key? key,
    required this.chatId,
    this.clientId,
    this.muaId,
    this.muaName,
    this.muaImage,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isVoiceRecorderVisible = false;
  bool _isEmojiPickerVisible = false;
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  Timer? _blinkTimer;
  double _slideOffset = 0.0;
  bool _isCancelling = false;
  bool _isBlinking = false;
  List<Message> _messages = [];
  bool _isLoading = true;
  StreamSubscription? _messageSubscription;
  bool _isMuaOnline = false;

  @override
  void initState() {
    super.initState();
    _setupRealtimeSubscription();
    _checkMuaOnlineStatus();
    // Listen to text changes to show/hide send button and hide voice recorder
    _messageController.addListener(() {
      if (_messageController.text.trim().isNotEmpty && _isVoiceRecorderVisible) {
        setState(() {
          _isVoiceRecorderVisible = false;
        });
      } else {
        setState(() {});
      }
    });
    // Load messages after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessages();
    });
  }

  Future<void> _loadMessages() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.loadMessages(widget.chatId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    _recordingTimer?.cancel();
    _blinkTimer?.cancel();
    _messageSubscription?.cancel();
    super.dispose();
  }

  void _setupRealtimeSubscription() {
    // Real-time updates disabled (no backend)
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _sendTextMessage() async {
    if (_messageController.text.trim().isNotEmpty) {
      try {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        final messageText = _messageController.text.trim();

        print('📤 Sending message: $messageText');
        print('📊 Messages before: ${chatProvider.messages.length}');

        _messageController.clear();

        final success = await chatProvider.sendMessage(
          chatId: widget.chatId,
          content: messageText,
          messageType: 'text',
        );

        print('✅ Send success: $success');
        print('📊 Messages after: ${chatProvider.messages.length}');

        if (success) {
          _scrollToBottom();
        } else {
          _showErrorSnackBar('Failed to send message');
        }
      } catch (e) {
        print('❌ Error sending message: $e');
        LoggerService.debug('Error sending message: $e');
        _showErrorSnackBar('Failed to send message');
      }
    }
  }

  Future<void> _pickAndSendImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        
        // For now, we'll send the image path as content
        // In a real app, you would upload the image to a server first
        final success = await chatProvider.sendMessage(
          chatId: widget.chatId,
          content: image.path,
          messageType: 'image',
        );

        if (success) {
          _scrollToBottom();
        } else {
          _showErrorSnackBar('Failed to send image');
        }
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      LoggerService.debug('Error picking image: $e');
      _showErrorSnackBar('Failed to pick image');
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _startVoiceRecording(bool isDark) {
    setState(() {
      _isRecording = true;
      _recordingDuration = Duration.zero;
      _isEmojiPickerVisible = false;
      _slideOffset = 0.0;
      _isCancelling = false;
      _isBlinking = true;
    });

    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _recordingDuration = Duration(seconds: _recordingDuration.inSeconds + 1);
        });
      }
    });

    // Blink animation for recording icon
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted && _isRecording) {
        setState(() {
          _isBlinking = !_isBlinking;
        });
      } else {
        timer.cancel();
      }
    });

    HapticFeedback.mediumImpact();
    _scrollToBottom();
  }

  void _stopVoiceRecording({bool cancelled = false}) {
    _recordingTimer?.cancel();
    _blinkTimer?.cancel();
    
    if (!cancelled && _isRecording && _recordingDuration.inSeconds > 0) {
      // Send voice message
      _sendVoiceMessage();
    } else if (cancelled) {
      // Show cancelled message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recording cancelled'),
          duration: Duration(seconds: 1),
        ),
      );
    }

    setState(() {
      _isRecording = false;
      _recordingDuration = Duration.zero;
      _slideOffset = 0.0;
      _isCancelling = false;
      _isBlinking = false;
    });

    HapticFeedback.mediumImpact();
  }

  Future<void> _sendVoiceMessage() async {
    try {
      // For now, simulate sending a voice message
      // In a real app, you would record audio and upload it
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      
      final success = await chatProvider.sendMessage(
        chatId: widget.chatId,
        content: 'Voice message (${_formatDuration(_recordingDuration)})',
        messageType: 'voice',
      );

      if (success) {
        _scrollToBottom();
      } else {
        _showErrorSnackBar('Failed to send voice message');
      }
    } catch (e) {
      print('❌ Error sending voice message: $e');
      LoggerService.debug('Error sending voice message: $e');
      _showErrorSnackBar('Failed to send voice message');
    }
  }


  Future<void> _checkMuaOnlineStatus() async {
    // Check if MUA is online (this would typically be a real-time check)
    // For now, we'll simulate it
    setState(() {
      _isMuaOnline = true; // Simulate MUA being online
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  String _getLocalizedHint(BuildContext context) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final lang = languageProvider.locale.languageCode;

    switch (lang) {
      case 'nl':
        return 'Typ een bericht...';
      case 'de':
        return 'Nachricht eingeben...';
      case 'fr':
        return 'Tapez un message...';
      case 'es':
        return 'Escribe un mensaje...';
      default:
        return 'Type a message...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [const Color(0xFF121212), const Color(0xFF2D1B1B)]
                  : [Colors.white, const Color(0xFFFFF5F5)],
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: isDark ? Colors.white : Colors.black87,
              elevation: 0,
              centerTitle: false,
              title: GestureDetector(
                onTap: () {
                  // Navigate to MUA profile
                  if (widget.muaId != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MuaProfileScreen(
                          muaData: {
                            'id': widget.muaId,
                            'full_name': widget.muaName ?? 'MUA',
                            'profileImage': widget.muaImage,
                            'phoneNumber': '+31 6 12345678',
                            'email':
                                '${widget.muaName?.toLowerCase().replaceAll(' ', '.') ?? 'mua'}@example.com',
                            'location': 'Amsterdam',
                            'rating': 4.8,
                            'totalReviews': 24,
                            'specialties': ['Bridal', 'Natural', 'Glam'],
                            'portfolio': [],
                          },
                        ),
                      ),
                    );
                  }
                },
                child: Text(
                  widget.muaName ?? 'Chat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.3,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                  ),
                ),
              ),
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              actions: [
                // Call Button
                IconButton(
                  icon: Icon(
                    Icons.call_outlined,
                    color: const Color(0xFF34C759),
                    size: 20,
                  ),
                  onPressed: () {
                    // Call MUA
                    final phoneNumber = '+31 6 12345678';
                    final muaName = widget.muaName ?? 'MUA';
                    // Using url_launcher would be ideal, but for now show a dialog
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          backgroundColor:
                              isDark ? const Color(0xFF1C1C20) : Colors.white,
                          title: Text(
                            'Call $muaName',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF34C759).withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.call,
                                  color: Color(0xFF34C759),
                                  size: 40,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Ready to call $muaName?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                phoneNumber,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                // In a real app, this would use url_launcher
                                // launchUrl(Uri.parse('tel:$phoneNumber'));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Calling $phoneNumber...'),
                                    backgroundColor: const Color(0xFF34C759),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.call, color: Colors.white),
                              label: const Text(
                                'Call',
                                style: TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF34C759),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                // Settings Menu with Report/Block options
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.settings,
                    color: isDark ? Colors.white : Colors.black87,
                    size: 22,
                  ),
                  onSelected: (value) {
                    if (value == 'report') {
                      _showReportDialog(context, isDark);
                    } else if (value == 'block') {
                      _showBlockDialog(context, isDark);
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem<String>(
                      value: 'report',
                      child: Row(
                        children: [
                          Icon(
                            Icons.report_outlined,
                            color: isDark ? Colors.white : Colors.black87,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Report',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'block',
                      child: Row(
                        children: [
                          Icon(
                            Icons.block,
                            color: isDark ? Colors.white : Colors.black87,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Block',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: Column(
              children: [
                // Chat Messages
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFF15E66)),
                            ),
                          )
                        : _messages.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 80,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No messages yet',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Start the conversation!',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Consumer<ChatProvider>(
                                builder: (context, chatProvider, child) {
                                  if (chatProvider.isLoading) {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFFF15E66),
                                      ),
                                    );
                                  }

                                  if (chatProvider.messages.isEmpty) {
                                    return Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline,
                                            size: 80,
                                            color: isDark
                                                ? Colors.grey[400]
                                                : Colors.grey[400],
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'No messages yet',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? Colors.grey[300]
                                                  : Colors.grey[600],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Start the conversation!',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: isDark
                                                  ? Colors.grey[400]
                                                  : Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    _scrollToBottom();
                                  });

                                  return ListView.builder(
                                    controller: _scrollController,
                                    padding: const EdgeInsets.all(20),
                                    itemCount: chatProvider.messages.length + (_isRecording ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      // Show voice recorder UI at the end if recording
                                      if (_isRecording && index == chatProvider.messages.length) {
                                        return _buildVoiceRecorderBubble(isDark);
                                      }
                                      
                                      final message =
                                          chatProvider.messages[index];
                                      final isMe =
                                          message.senderId == 'current_user';

                                      return _buildMessageBubble(
                                          Message.fromMap(message.toMap()),
                                          isMe,
                                          isDark,
                                          index);
                                    },
                                  );
                                },
                              ),
                  ),
                ),


                // Quick Actions (Start Booking Process) - Only for MUA
                if (widget.clientId != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                    ),
                    child: GestureDetector(
                      onTap: () => _startBookingProcess(context, isDark),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFF15E66).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: const Color(0xFFF15E66),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Start Booking Process',
                              style: TextStyle(
                                color: const Color(0xFFF15E66),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Message Input
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: _isRecording
                      ? _buildRecordingUI(isDark)
                      : Row(
                          children: [
                            // Photo/Camera Button
                            GestureDetector(
                              onTap: _pickAndSendImage,
                              child: Icon(
                                Icons.camera_alt_outlined,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Message Input Field
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: _messageController,
                                  focusNode: _messageFocusNode,
                                  keyboardType: TextInputType.multiline,
                                  maxLines: null,
                                  textInputAction: TextInputAction.newline,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black87,
                                    fontSize: 16,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: _getLocalizedHint(context),
                                    hintStyle: TextStyle(
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.fromLTRB(
                                      16,
                                      12,
                                      Platform.isAndroid ? 8 : 16,
                                      12,
                                    ),
                                  ),
                                  onSubmitted: (_) => _sendTextMessage(),
                                  onTap: () async {
                                    setState(() {
                                      _isEmojiPickerVisible = false;
                                      if (_isRecording) {
                                        _stopVoiceRecording();
                                      }
                                    });
                                    _messageFocusNode.requestFocus();
                                    await Future.delayed(const Duration(milliseconds: 100));
                                    SystemChannels.textInput.invokeMethod('TextInput.show');
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Emoji Button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isEmojiPickerVisible = !_isEmojiPickerVisible;
                                  _isVoiceRecorderVisible = false;
                                });
                              },
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _isEmojiPickerVisible ? Icons.keyboard : Icons.emoji_emotions_outlined,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                  size: 24,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Voice Recorder Button (shown when no text) OR Send Button (shown when text exists)
                            if (_messageController.text.trim().isEmpty)
                              // Voice Recorder Button
                              GestureDetector(
                                onTapDown: (_) {
                                  if (!_isRecording) {
                                    _startVoiceRecording(isDark);
                                  }
                                },
                                onTapUp: (_) {
                                  if (_isRecording && !_isCancelling) {
                                    _stopVoiceRecording();
                                  }
                                },
                                onTapCancel: () {
                                  if (_isRecording) {
                                    _stopVoiceRecording();
                                  }
                                },
                                child: Icon(
                                  Icons.mic,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                  size: 24,
                                ),
                              )
                            else
                              // Send Button
                              GestureDetector(
                                onTap: _sendTextMessage,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFF15E66),
                                        Color(0xFFE55A5A),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFF15E66).withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),

                // Emoji Picker
                if (_isEmojiPickerVisible)
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                      border: Border(
                        top: BorderSide(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                    ),
                    child: _buildEmojiPicker(isDark),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiPicker(bool isDark) {
    // All emojis in one list for better WhatsApp-like experience
    final allEmojis = [
      '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂', '🙂', '🙃', '😉', '😊', '😇', '🥰', '😍', '🤩', '😘', '😗', '😚', '😙',
      '😋', '😛', '😜', '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐', '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥',
      '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕', '🤢', '🤮', '🤧', '🥵', '🥶', '😶‍🌫️', '😵', '😵‍💫', '🤯', '🤠', '🥳', '🥸',
      '😎', '🤓', '🧐', '😕', '😟', '🙁', '😮', '😯', '😲', '😳', '🥺', '😦', '😧', '😨', '😰', '😥', '😢', '😭', '😱', '😖',
      '😣', '😞', '😓', '😩', '😫', '🥱', '😤', '😡', '😠', '🤬', '😈', '👿', '💀', '☠️', '💩', '🤡', '👹', '👺', '👻', '👽',
      '👋', '🤚', '🖐', '✋', '🖖', '👌', '🤏', '✌️', '🤞', '🤟', '🤘', '🤙', '👈', '👉', '👆', '🖕', '👇', '☝️', '👍', '👎',
      '✊', '👊', '🤛', '🤜', '👏', '🙌', '👐', '🤲', '🤝', '🙏', '✍️', '💪', '🦾', '🦿', '🦵', '🦶', '👂', '🦻', '👃', '🧠',
      '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '🤎', '💔', '❣️', '💕', '💞', '💓', '💗', '💖', '💘', '💝', '💟', '☮️',
      '💐', '🌸', '💮', '🏵️', '🌹', '🥀', '🌺', '🌻', '🌼', '🌷', '🌱', '🌲', '🌳', '🌴', '🌵', '🌶️', '🌾', '🌿', '☘️', '🍀',
      '🎉', '🎊', '🎈', '🎁', '🎀', '🎂', '🍰', '🧁', '🍭', '🍬', '🍫', '🍿', '🍩', '🍪', '🌰', '🥜', '🍯', '🥛', '🍼', '☕',
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
      ),
      child: Column(
        children: [
          // Emoji grid - WhatsApp style with proper grid layout
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemCount: allEmojis.length,
              itemBuilder: (context, index) {
                final emoji = allEmojis[index];
                return GestureDetector(
                  onTap: () {
                    final text = _messageController.text;
                    final selection = _messageController.selection;
                    final newText = text.replaceRange(
                      selection.start,
                      selection.end,
                      emoji,
                    );
                    _messageController.value = TextEditingValue(
                      text: newText,
                      selection: TextSelection.collapsed(
                        offset: selection.start + emoji.length,
                      ),
                    );
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingUI(bool isDark) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _slideOffset += details.delta.dx;
          if (_slideOffset < -100) {
            _isCancelling = true;
          } else {
            _isCancelling = false;
          }
        });
      },
      onHorizontalDragEnd: (details) {
        if (_isCancelling) {
          _stopVoiceRecording(cancelled: true);
        } else {
          setState(() {
            _slideOffset = 0.0;
            _isCancelling = false;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isCancelling ? Colors.red.withOpacity(0.1) : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Blinking red recording icon
            AnimatedOpacity(
              opacity: _isBlinking ? 1.0 : 0.3,
              duration: const Duration(milliseconds: 500),
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Timer
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatDuration(_recordingDuration),
                    style: TextStyle(
                      color: _isCancelling ? Colors.red : (isDark ? Colors.white : Colors.black87),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_slideOffset < -50)
                    Text(
                      'Veeg om te annuleren',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            // Lock icon or cancel indicator
            if (_isCancelling)
              const Icon(
                Icons.close,
                color: Colors.red,
                size: 20,
              )
            else
              Icon(
                Icons.lock_outline,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceRecorderBubble(bool isDark) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF15E66),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Microphone icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              // Timer
              Text(
                _formatDuration(_recordingDuration),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              // Waveform animation (simplified - just dots)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
      Message message, bool isMe, bool isDark, int index) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isMe
                    ? const LinearGradient(
                        colors: [
                          Color(0xFFF15E66),
                          Color(0xFFE55A5A),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isMe
                    ? null
                    : (isDark ? Colors.grey[800] : Colors.grey[100]),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: isMe
                    ? [
                        BoxShadow(
                          color: const Color(0xFFF15E66).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Check if this is a booking request message
                  if (!isMe &&
                      (message.metadata?['isBookingRequest'] == true ||
                          message.message.contains('📅') ||
                          message.message
                              .toLowerCase()
                              .contains('book an appointment') ||
                          message.message
                              .toLowerCase()
                              .contains('booking process'))) ...[
                    // Booking Request Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF15E66).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF15E66).withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: const Color(0xFFF15E66),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Start Booking',
                                style: TextStyle(
                                  color: const Color(0xFFF15E66),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            message.message.contains('📅 **Booking Request**')
                                ? message.message
                                    .replaceAll(
                                        '📅 **Booking Request**\n\n', '')
                                    .replaceAll(
                                        'Please confirm this appointment through the booking process.',
                                        '')
                                : message.message.replaceAll('📅', '').trim(),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                // Navigate to booking screen
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookingScreen(
                                      mua: {
                                        'id': widget.muaId ?? '',
                                        'name': widget.muaName ?? 'MUA',
                                        'services': [
                                          'Bridal Makeup',
                                          'Natural Makeup',
                                          'Glam Makeup',
                                          'Editorial Makeup'
                                        ],
                                        'price': '€120',
                                        'rating': 4.8,
                                        'reviews': 24,
                                        'avatar':
                                            'assets/images/placeholders/mua_placeholder.png',
                                        'specialization': 'Bridal & Glam',
                                        'available_times': [
                                          '09:00',
                                          '10:00',
                                          '11:00',
                                          '12:00',
                                          '13:00',
                                          '14:00',
                                          '15:00',
                                          '16:00',
                                          '17:00',
                                        ],
                                      },
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF15E66),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'Go to Booking',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Regular message
                    Text(
                      message.message,
                      style: TextStyle(
                        color: isMe
                            ? Colors.white
                            : (isDark ? Colors.white : Colors.black87),
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: isMe
                          ? Colors.white70
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms, duration: 300.ms).slideY(
          begin: 0.2,
          end: 0,
          curve: Curves.easeOut,
        );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showReportDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Report MUA',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to report ${widget.muaName ?? 'this MUA'}? This action will be reviewed by our team.',
            style: TextStyle(
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('${widget.muaName ?? 'MUA'} has been reported'),
                    backgroundColor: const Color(0xFFF15E66),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
              ),
              child: const Text(
                'Report',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showBlockDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Block MUA',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to block ${widget.muaName ?? 'this MUA'}? You will no longer receive messages from them.',
            style: TextStyle(
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Go back to chat list
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('${widget.muaName ?? 'MUA'} has been blocked'),
                    backgroundColor: const Color(0xFFF15E66),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
              ),
              child: const Text(
                'Block',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _startBookingProcess(BuildContext context, bool isDark) {
    // Send a booking request message that starts the booking process for the client
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
          title: Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: const Color(0xFFF15E66),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Start Booking Process',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This will send a message to the client to start the booking process. The client will need to complete the booking through the official booking flow.',
                style: TextStyle(
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFF15E66).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: const Color(0xFFF15E66),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No appointment will be created. The client must confirm through the booking process.',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);

                // Send booking request message
                final chatProvider =
                    Provider.of<ChatProvider>(context, listen: false);

                final bookingRequestMessage =
                    '📅 Hi! I\'d love to help you book an appointment with me.\n\n'
                    'Please use the booking process to select:\n'
                    '• Your preferred service\n'
                    '• Date and time that works for you\n'
                    '• Location preference\n\n'
                    'I\'ll confirm your booking once you\'ve completed the process. Looking forward to working with you!';

                await chatProvider.sendMessage(
                  chatId: widget.chatId,
                  content: bookingRequestMessage,
                  messageType: 'text',
                  metadata: {
                    'isBookingRequest': true,
                    'muaId': widget.muaId,
                    'muaName': widget.muaName,
                    'muaImage': widget.muaImage,
                  },
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                        'Booking process started! The client will receive a message to complete their booking.'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Start Booking Process',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Voice Recorder Widget
class _VoiceRecorderWidget extends StatefulWidget {
  final bool isDark;
  final VoidCallback onClose;

  const _VoiceRecorderWidget({
    required this.isDark,
    required this.onClose,
  });

  @override
  State<_VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<_VoiceRecorderWidget> {
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;

  @override
  void dispose() {
    _recordingTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingDuration = Duration.zero;
    });

    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _recordingDuration = Duration(seconds: _recordingDuration.inSeconds + 1);
        });
      }
    });

    // Haptic feedback
    HapticFeedback.mediumImpact();
  }

  void _stopRecording() {
    _recordingTimer?.cancel();
    
    if (_isRecording && _recordingDuration.inSeconds > 0) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Voice message recorded (${_formatDuration(_recordingDuration)})',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    setState(() {
      _isRecording = false;
      _recordingDuration = Duration.zero;
    });

    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDark ? Colors.grey[800] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onLongPressStart: (_) => _startRecording(),
            onLongPressEnd: (_) => _stopRecording(),
            onTap: () {
              if (_isRecording) {
                _stopRecording();
              }
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _isRecording
                    ? const Color(0xFFF15E66)
                    : (widget.isDark ? Colors.grey[700] : Colors.grey[200]),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_none,
                color: _isRecording ? Colors.white : const Color(0xFFF15E66),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isRecording
                      ? 'Recording... ${_formatDuration(_recordingDuration)}'
                      : 'Hold to record voice message',
                  style: TextStyle(
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontSize: 16,
                    fontWeight: _isRecording ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                if (_isRecording)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: widget.isDark ? Colors.grey[600] : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: (_recordingDuration.inSeconds % 60) / 60,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF15E66),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: widget.onClose,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.close,
                color: widget.isDark ? Colors.grey[300] : Colors.grey[700],
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/chat_provider.dart';
import 'package:image_picker/image_picker.dart';

class MuaChatScreen extends StatefulWidget {
  final String? chatId;

  const MuaChatScreen({super.key, this.chatId});

  @override
  State<MuaChatScreen> createState() => _MuaChatScreenState();
}

class _MuaChatScreenState extends State<MuaChatScreen> {
  List<Map<String, String>> chatTemplates =
      []; // {trigger: 'new_booking' or 'end_booking', message: '...'}
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  String _searchQuery = '';
  bool _isVoiceRecorderVisible = false;
  bool _isEmojiPickerVisible = false;
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  Timer? _blinkTimer;
  double _slideOffset = 0.0;
  bool _isCancelling = false;
  bool _isBlinking = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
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
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _messageFocusNode.dispose();
    _recordingTimer?.cancel();
    _blinkTimer?.cancel();
    super.dispose();
  }

  Future<void> _pickAndSendImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        // For now, just show a snackbar
        // In a real app, you would upload the image and send it
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image selected'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to pick image'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
  }

  void _stopVoiceRecording({bool cancelled = false}) {
    _recordingTimer?.cancel();
    _blinkTimer?.cancel();
    
    if (!cancelled && _isRecording && _recordingDuration.inSeconds > 0) {
      // Send voice message
      _sendVoiceMessage();
    } else if (cancelled) {
      // Show cancelled message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recording cancelled'),
            duration: Duration(seconds: 1),
          ),
        );
      }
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voice message sent (${_formatDuration(_recordingDuration)})'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print('❌ Error sending voice message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to send voice message'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  final List<Map<String, dynamic>> chats = [
    {
      'id': 1,
      'name': 'Jessica Chen',
      'lastMessage': 'Can you do my makeup for the wedding?',
      'time': '2 min',
      'unread': 3,
      'avatar': 'JC',
    },
    {
      'id': 2,
      'name': 'Sarah Johnson',
      'lastMessage': 'Thanks for the amazing service!',
      'time': '1 hour',
      'unread': 0,
      'avatar': 'SJ',
    },
    {
      'id': 3,
      'name': 'Emma Wilson',
      'lastMessage': 'When is my appointment?',
      'time': '3 hours',
      'unread': 1,
      'avatar': 'EW',
    },
    {
      'id': 4,
      'name': 'Lisa Anderson',
      'lastMessage': 'I loved the makeup look!',
      'time': 'Yesterday',
      'unread': 0,
      'avatar': 'LA',
    },
    {
      'id': 5,
      'name': 'Michelle Davis',
      'lastMessage': 'Can we reschedule?',
      'time': '2 days ago',
      'unread': 0,
      'avatar': 'MD',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    // If chatId is provided, show individual chat
    if (widget.chatId != null) {
      return _buildIndividualChat(isDark);
    }

    // Otherwise show chat list
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
        shape: isDark
            ? Border(
                bottom: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                  width: 0.5,
                ),
              )
            : Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Messages',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.settings,
              color: isDark ? Colors.white : Colors.black87,
              size: 22,
            ),
            onSelected: (value) {
              if (value == 'template_new') {
                _showTemplateDialog(isDark, 'new_booking');
              } else if (value == 'template_end') {
                _showTemplateDialog(isDark, 'end_booking');
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'template_new',
                child: Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: chatTemplates.length < 2
                          ? const Color(0xFFF15E66)
                          : Colors.grey,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booking',
                            style: TextStyle(
                              color:
                                  chatTemplates.length < 2 ? null : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Template',
                            style: TextStyle(
                              color:
                                  chatTemplates.length < 2 ? null : Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'template_end',
                child: Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: chatTemplates.length < 2
                          ? const Color(0xFFF15E66)
                          : Colors.grey,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Post-Booking',
                            style: TextStyle(
                              color:
                                  chatTemplates.length < 2 ? null : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Template',
                            style: TextStyle(
                              color:
                                  chatTemplates.length < 2 ? null : Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                width: 1,
                ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
              ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search chats...',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                    },
                    child: Icon(
                      Icons.clear,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
          // Chat List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _getFilteredChats().length,
              itemBuilder: (context, index) {
                final chat = _getFilteredChats()[index];
                return _buildChatTile(chat, isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualChat(bool isDark) {
    final selectedChat = chats.firstWhere(
        (c) => c['id'].toString() == widget.chatId,
        orElse: () => chats[0]);
    final List<Map<String, dynamic>> messages = [
      {
        'sender': 'client',
        'text': 'Hi! Can you do my makeup for my wedding?',
        'time': '10:30 AM',
      },
      {
        'sender': 'mua',
        'text':
            'Of course! I\'d love to help with your wedding makeup. When is the big day?',
        'time': '10:32 AM',
      },
      {
        'sender': 'client',
        'text': 'Next month! June 15th. I want something classic and elegant.',
        'time': '10:35 AM',
      },
      {
        'sender': 'mua',
        'text':
            'Perfect! That sounds beautiful. I offer bridal makeup packages. Can we schedule a consultation?',
        'time': '10:37 AM',
      },
      {
        'sender': 'client',
        'text': 'Yes! How much does it cost?',
        'time': '10:40 AM',
      },
      {
        'sender': 'mua',
        'text':
            'My bridal makeup starts at €150. Would you like to book a time?',
        'time': '10:42 AM',
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        shape: isDark
            ? Border(
                bottom: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                  width: 0.5,
                ),
              )
            : Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedChat['name'],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
            Text(
              'Online',
              style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
                ),
              ],
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.call_outlined,
              color: const Color(0xFF34C759),
              size: 20,
            ),
            onPressed: () {
              _showCallDialog(selectedChat['name'], isDark);
            },
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.settings,
              color: isDark ? Colors.white : Colors.black87,
              size: 22,
            ),
            onSelected: (value) {
              if (value == 'schedule') {
                _showScheduleDialog(selectedChat['name'],
                    selectedChat['id'].toString(), isDark);
              } else if (value == 'mute') {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${selectedChat['name']} muted'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              } else if (value == 'block') {
                _showBlockDialog(context, selectedChat['name'], isDark);
              } else if (value == 'report') {
                _showReportDialog(context, selectedChat['name'], isDark);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'schedule',
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: const Color(0xFFF15E66),
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Start Booking Process',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'mute',
                child: Row(
                  children: [
                    Icon(
                      Icons.volume_off,
                      color: isDark ? Colors.white : Colors.black87,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Mute Notifications',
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
                      color: Colors.orange[600],
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Block Client',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'report',
                child: Row(
                  children: [
                    Icon(
                      Icons.flag,
                      color: Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Report',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isClient = message['sender'] == 'client';
                return _buildMessageBubble(message, isClient, isDark);
              },
            ),
          ),
          _buildMessageInput(isDark),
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

  Widget _buildMessageBubble(
      Map<String, dynamic> message, bool isClient, bool isDark) {
    return Align(
      alignment: isClient ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isClient
              ? (isDark ? Colors.grey[800] : Colors.grey[200])
              : const Color(0xFFF15E66),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message['text'],
              style: TextStyle(
                fontSize: 14,
                color: isClient
                    ? (isDark ? Colors.white : Colors.black87)
                    : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message['time'],
              style: TextStyle(
                fontSize: 11,
                color: isClient
                    ? (isDark ? Colors.grey[400] : Colors.grey[600])
                    : Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(bool isDark) {
    return Column(
      children: [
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
                            hintText: 'Type a message...',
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
                        onTap: () {
                          if (_messageController.text.trim().isNotEmpty) {
                            // TODO: Implement send message
                            _messageController.clear();
                          }
                        },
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

        // Voice Recorder (if visible)
        if (_isVoiceRecorderVisible)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: _VoiceRecorderWidget(
              isDark: isDark,
              onClose: () {
                setState(() {
                  _isVoiceRecorderVisible = false;
                });
              },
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

  Widget _buildChatTile(Map<String, dynamic> chat, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MuaChatScreen(chatId: chat['id'].toString()),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFF15E66),
                        const Color(0xFFE55A5A),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      chat['avatar'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Chat info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  chat['name'],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: (chat['unread'] as int) > 0
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                if ((chat['unread'] as int) > 0) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF15E66),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                chat['time'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: (chat['unread'] as int) > 0
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[600]),
                                  fontWeight: (chat['unread'] as int) > 0
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              if ((chat['unread'] as int) > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF15E66),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${chat['unread']}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat['lastMessage'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: (chat['unread'] as int) > 0
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: (chat['unread'] as int) > 0
                                    ? (isDark ? Colors.white : Colors.black87)
                                    : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredChats() {
    List<Map<String, dynamic>> filtered = chats;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((chat) {
        final name = (chat['name'] ?? '').toLowerCase();
        final lastMessage = (chat['lastMessage'] ?? '').toLowerCase();
        return name.contains(_searchQuery) ||
            lastMessage.contains(_searchQuery);
      }).toList();
    }

    return filtered;
  }

  void _showTemplateDialog(bool isDark, String trigger) {
    // Don't allow more templates if already at max
    if (chatTemplates.length >= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 2 templates reached'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final TextEditingController templateController = TextEditingController();
    final triggerLabel = trigger == 'new_booking' ? 'Booking' : 'Post-Booking';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
        title: Text(
          'Add Chat Template',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF15E66).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: const Color(0xFFF15E66).withOpacity(0.3)),
              ),
              child: Text(
                'Trigger: $triggerLabel',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF15E66),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This message will auto-send (${chatTemplates.length}/2)',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: templateController,
              maxLines: 4,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Enter template message...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: const Color(0xFFF15E66).withOpacity(0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFF15E66),
                    width: 2,
                  ),
                ),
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
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final text = templateController.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  chatTemplates.add({
                    'trigger': trigger,
                    'message': text,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$triggerLabel template saved (${chatTemplates.length}/2)',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
            ),
            child: const Text(
              'Save Template',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showBlockDialog(BuildContext context, String clientName, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
        title: Text(
          'Block $clientName?',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'You won\'t receive messages or booking requests from this client anymore.',
          style: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[700],
          ),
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
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$clientName has been blocked'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Block',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context, String clientName, bool isDark) {
    String? selectedReason;
    final TextEditingController detailsController = TextEditingController();
    final reasons = [
      'Inappropriate behavior',
      'Harassment',
      'Spam',
      'Fraudulent activity',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
          title: Text(
            'Report $clientName',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select reason for report:',
                  style: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    value: selectedReason,
                    hint: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Choose reason',
                        style: TextStyle(
                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                    ),
                    items: reasons.map((reason) {
                      return DropdownMenuItem<String>(
                        value: reason,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            reason,
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedReason = value);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Additional details (optional):',
                  style: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: detailsController,
                  maxLines: 3,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Describe the issue...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFF15E66),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
            ElevatedButton(
              onPressed: selectedReason != null
                  ? () {
                      final details = detailsController.text.trim();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Report submitted\nReason: $selectedReason${details.isNotEmpty ? '\nDetails: $details' : ''}',
                          ),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text(
                'Report',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCallDialog(String clientName, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
        title: Text(
          'Call $clientName',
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
              'Ready to call $clientName?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '+31 6 12345678',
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
            onPressed: () async {
              Navigator.pop(context);
              final Uri launchUri = Uri(
                scheme: 'tel',
                path: '+31612345678',
              );
              if (await canLaunchUrl(launchUri)) {
                await launchUrl(launchUri);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not launch call'),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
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
      ),
    );
  }

  void _showScheduleDialog(String clientName, String chatId, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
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
              'This will send a message to $clientName to start the booking process. The client will need to complete the booking through the official booking flow.',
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
              try {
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
                  chatId: chatId,
                  content: bookingRequestMessage,
                  messageType: 'text',
                  metadata: {
                    'isBookingRequest': true,
                    'muaId': chatId, // Using chatId as MUA identifier
                    'muaName':
                        clientName, // This will be the MUA's name in context
                  },
                );

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Booking process started! A message has been sent to $clientName to complete their booking.',
                  ),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 3),
                ),
              );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error sending message: $e'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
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
      ),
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

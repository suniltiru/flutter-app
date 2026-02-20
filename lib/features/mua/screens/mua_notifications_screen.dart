import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/utils/date_formatter.dart';
import 'booking_detail_screen.dart';
import 'mua_business_screen.dart';
import '../../../shared/widgets/notification_settings_screen.dart';

class MuaNotificationsScreen extends StatefulWidget {
  const MuaNotificationsScreen({super.key});

  @override
  State<MuaNotificationsScreen> createState() => _MuaNotificationsScreenState();
}

class _MuaNotificationsScreenState extends State<MuaNotificationsScreen> {
  @override
  void initState() {
    super.initState();

    // Load notifications when screen initializes (only if not already loaded)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // Only load if notifications list is empty to avoid resetting read state
      if (notificationProvider.notifications.isEmpty) {
        notificationProvider.loadNotifications(accountType: authProvider.accountType);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDarkMode
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
        shape: isDarkMode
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
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDarkMode ? Colors.white : const Color(0xFF1A202C),
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDarkMode ? Colors.white : Colors.black87,
            size: 18,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationSettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _buildNotificationsList(),
    );
  }

  Widget _buildNotificationsList() {
    return Consumer<NotificationProvider>(
      builder: (context, notificationProvider, child) {
        if (notificationProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFF15E66),
            ),
          );
        }

        // MUA sees all notification types except messages
        final allNotifications = notificationProvider.notifications
            .where((n) {
              final type = (n['type']?.toString() ?? '').toLowerCase();
              return type != 'message';
            })
            .toList();

        final themeProvider =
            Provider.of<ThemeProvider>(context, listen: false);
        final isDarkMode = themeProvider.isDarkMode(context);

        if (allNotifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 64,
                  color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You\'re all caught up!',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          itemCount: allNotifications.length,
          itemBuilder: (context, index) {
            final notification = allNotifications[index];
            return _buildNotificationCard(notification)
                .animate(delay: Duration(milliseconds: index * 100))
                .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                .slideX(begin: 0.2, duration: 300.ms, curve: Curves.easeOut);
          },
        );
      },
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode(context);

    return GestureDetector(
      onTap: () async {
        // Mark notification as read
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.markAsRead(notification['id']);

        // Navigate based on notification type (MUA perspective)
        final type = (notification['type']?.toString() ?? '').toLowerCase();
        final notificationId = notification['id']?.toString() ?? '';
        final data = notification['data'] as Map<String, dynamic>?;

        if (type == 'booking') {
          // Navigate to MUA booking detail screen
          final bookingData = {
            'id': data?['bookingId']?.toString() ?? notificationId,
            'clientName': data?['clientName']?.toString() ?? 'Client',
            'service': data?['service']?.toString() ?? 'Makeup Service',
            'date': data?['date']?.toString() ?? '',
            'time': data?['time']?.toString() ?? '',
            'status': data?['status']?.toString() ?? 'Pending',
            'urgency': data?['urgency']?.toString() ?? 'Standard',
            'price': data?['price']?.toString() ?? '€0',
            'location': data?['location']?.toString() ?? '',
            'isOnLocation': data?['isOnLocation'] ?? false,
            'timezone': DateFormatter.formatTimezone(data?['timezone']?.toString()),
            'notes': data?['notes']?.toString() ?? '',
          };
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingDetailScreen(
                booking: bookingData,
                chatTemplates: [],
              ),
            ),
          );
        } else if (type == 'review') {
          // Navigate to business screen Reviews tab
          final reviewId = data?['reviewId']?.toString();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MuaBusinessScreen(
                initialTab: 'Reviews',
                highlightedReviewId: reviewId,
              ),
            ),
          );
        } else if (type == 'like') {
          // Navigate to business screen Portfolio tab with highlighted photo
          final photoIndex = data?['photoIndex'] as int?;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MuaBusinessScreen(
                initialTab: 'Portfolio',
                highlightedPhotoIndex: photoIndex,
              ),
            ),
          );
        } else if (type == 'verified') {
          // Navigate to business screen Profile tab
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MuaBusinessScreen(
                initialTab: 'Profile',
              ),
            ),
          );
        } else if (type == 'payment') {
          // Navigate to MUA booking detail screen for confirmed booking
          final bookingData = {
            'id': data?['bookingId']?.toString() ?? notificationId,
            'clientName': data?['clientName']?.toString() ?? 'Client',
            'service': data?['service']?.toString() ?? 'Makeup Service',
            'date': data?['date']?.toString() ?? '',
            'time': data?['time']?.toString() ?? '',
            'status': data?['status']?.toString() ?? 'Confirmed',
            'urgency': 'Standard',
            'price': data?['price']?.toString() ?? '€0',
            'location': data?['location']?.toString() ?? '',
            'isOnLocation': true,
            'timezone': DateFormatter.formatTimezone(data?['timezone']?.toString()),
            'notes': '',
            'depositPaid': true,
          };
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingDetailScreen(
                booking: bookingData,
                chatTemplates: [],
              ),
            ),
          );
        }
        // For other types, just mark as read without navigation
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: (notification['is_read'] == true)
              ? (isDarkMode ? const Color(0xFF2D2D2D) : Colors.white)
              : (isDarkMode
                  ? const Color(0xFF3D3D3D)
                  : const Color(0xFFF8F9FA)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: (notification['is_read'] == true)
                ? (isDarkMode
                    ? const Color(0xFF4D4D4D)
                    : const Color(0xFFE0E0E0))
                : const Color(0xFFF15E66),
            width: (notification['is_read'] == true) ? 1 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icon
              Container(
                width: isTablet ? 50 : 40,
                height: isTablet ? 50 : 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getNotificationColor(
                          notification['type'] ?? 'system',
                          data: notification['data'] as Map<String, dynamic>?)
                      .withOpacity(0.1),
                  border: Border.all(
                    color: _getNotificationColor(
                        notification['type'] ?? 'system',
                        data: notification['data'] as Map<String, dynamic>?),
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getNotificationIcon(notification['type'] ?? 'system'),
                  color: _getNotificationColor(
                      notification['type'] ?? 'system',
                      data: notification['data'] as Map<String, dynamic>?),
                  size: isTablet ? 24 : 20,
                ),
              ),

              const SizedBox(width: 12),

              // Notification Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      notification['title'] ?? 'Notification',
                      style: TextStyle(
                        fontSize: isTablet ? 16 : 14,
                        fontWeight: FontWeight.bold,
                        color:
                            isDarkMode ? Colors.white : const Color(0xFF1A202C),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Message
                    Text(
                      notification['message'] ?? 'No message',
                      style: TextStyle(
                        fontSize: isTablet ? 14 : 12,
                        color: isDarkMode
                            ? Colors.grey[300]
                            : const Color(0xFF666666),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Time and Type
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: isTablet ? 14 : 12,
                          color:
                              isDarkMode ? Colors.grey[400] : Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          notification['time'] ?? 'Just now',
                          style: TextStyle(
                            fontSize: isTablet ? 12 : 10,
                            color: isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getNotificationColor(
                                    notification['type'] ?? 'system',
                                    data: notification['data'] as Map<String, dynamic>?)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getMuaNotificationTypeLabel(
                                notification['type'] ?? 'system',
                                notification['data'] as Map<String, dynamic>?),
                            style: TextStyle(
                              fontSize: isTablet ? 10 : 8,
                              fontWeight: FontWeight.w600,
                              color: _getNotificationColor(
                                  notification['type'] ?? 'system',
                                  data: notification['data'] as Map<String, dynamic>?),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Unread indicator
              if (notification['is_read'] != true)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF15E66),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'booking':
        return Icons.calendar_today;
      case 'review':
        return Icons.rate_review;
      case 'like':
        return Icons.favorite;
      case 'verified':
        return Icons.verified;
      case 'payment':
        return Icons.check_circle;
      case 'system':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type, {Map<String, dynamic>? data}) {
    switch (type.toLowerCase()) {
      case 'booking':
        // Check if it's a cancellation
        final status = data?['status']?.toString() ?? '';
        if (status.toLowerCase() == 'cancelled') {
          return Colors.red; // Red for cancellations
        }
        return Colors.blue; // Blue for booking requests
      case 'review':
        return Colors.amber;
      case 'like':
        return const Color(0xFFE91E63); // Pink for likes
      case 'verified':
        return const Color(0xFF4CAF50); // Green for verified
      case 'payment':
        return const Color(0xFF4CAF50); // Green for payment/deposit paid
      case 'system':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getMuaNotificationTypeLabel(String type, Map<String, dynamic>? data) {
    switch (type.toLowerCase()) {
      case 'booking':
        // Check if it's a cancellation
        final status = data?['status']?.toString() ?? '';
        if (status.toLowerCase() == 'cancelled') {
          return 'CANCELLED';
        }
        return 'BOOKING REQUEST';
      case 'review':
        return 'REVIEW';
      case 'like':
        return 'PORTFOLIO';
      case 'verified':
        return 'VERIFIED';
      case 'payment':
        return 'DEPOSIT PAID';
      case 'system':
        return 'SYSTEM';
      default:
        return type.toUpperCase();
    }
  }
}


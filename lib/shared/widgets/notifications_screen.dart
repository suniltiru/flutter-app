import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/providers/notification_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import 'notification_settings_screen.dart';
import '../../features/client/screens/client_booking_detail_screen.dart';
import '../../features/client/screens/bookings_screen.dart';
import '../../features/client/screens/review_screen.dart';
import '../../features/client/screens/profile_screen.dart';
import '../../features/client/screens/my_reviews_screen.dart';
import '../../features/mua/screens/mua_profile_screen.dart';
import '../../shared/models/booking_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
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

        // Get all notifications except messages and MUA-specific types (like, verified)
        // Clients don't have portfolio photos or account verification
        final allNotifications = notificationProvider.notifications
            .where((n) {
              final type = (n['type']?.toString() ?? '').toLowerCase();
              return type != 'message' && 
                     type != 'like' && 
                     type != 'verified';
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

        // Navigate based on notification type (client perspective)
        final type = (notification['type']?.toString() ?? '').toLowerCase();
        final notificationId = notification['id']?.toString() ?? '';
        final data = notification['data'] as Map<String, dynamic>?;

        _handleClientNotificationNavigation(type, notificationId, data);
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
                  color: _getNotificationColor(notification['type'] ?? 'system')
                      .withOpacity(0.1),
                  border: Border.all(
                    color:
                        _getNotificationColor(notification['type'] ?? 'system'),
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getNotificationIcon(notification['type'] ?? 'system'),
                  color:
                      _getNotificationColor(notification['type'] ?? 'system'),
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
                                    notification['type'] ?? 'system')
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getClientNotificationTypeLabel(
                                notification['type'] ?? 'system'),
                            style: TextStyle(
                              fontSize: isTablet ? 10 : 8,
                              fontWeight: FontWeight.w600,
                              color: _getNotificationColor(
                                  notification['type'] ?? 'system'),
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
      case 'booking_accepted':
        return Icons.check_circle;
      case 'booking_confirmed':
        return Icons.event_available;
      case 'payment':
        return Icons.payment;
      case 'payment_required':
        return Icons.payment;
      case 'review':
        return Icons.rate_review;
      case 'review_reply':
        return Icons.reply;
      case 'reminder':
        return Icons.notifications;
      case 'system':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'booking':
        return Colors.blue;
      case 'booking_accepted':
        return const Color(0xFFFF9F1C); // Orange for accepted
      case 'booking_confirmed':
        return const Color(0xFF4CAF50);
      case 'payment':
        return const Color(0xFF4CAF50);
      case 'payment_required':
        return const Color(0xFFFF6B35);
      case 'review':
        return Colors.amber;
      case 'review_reply':
        return const Color(0xFF2196F3); // Blue for review replies
      case 'reminder':
        return Colors.blue;
      case 'system':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getClientBookingStatusLabel(String status, String? pendingSubstatus) {
    if (status.toLowerCase() == 'confirmed') {
      return 'CONFIRMED';
    } else if (status.toLowerCase() == 'accepted') {
      return 'ACCEPTED';
    } else if (status.toLowerCase() == 'pending') {
      if (pendingSubstatus == 'awaiting_payment') {
        return 'AWAITING PAYMENT';
      } else {
        return 'WAITING FOR MUA';
      }
    } else if (status.toLowerCase() == 'completed') {
      return 'COMPLETED';
    } else if (status.toLowerCase() == 'cancelled') {
      return 'CANCELLED';
    } else if (status.toLowerCase() == 'refused') {
      return 'REFUSED';
    }
    return status.toUpperCase();
  }

  Color _getBookingStatusColor(String status, String? pendingSubstatus) {
    if (status.toLowerCase() == 'confirmed') {
      return const Color(0xFF35C17E);
    } else if (status.toLowerCase() == 'accepted') {
      return const Color(0xFFFF9F1C); // Orange for accepted
    } else if (status.toLowerCase() == 'pending') {
      if (pendingSubstatus == 'awaiting_payment') {
        return const Color(0xFFFF6B35);
      } else {
        return const Color(0xFFFF9F1C);
      }
    } else if (status.toLowerCase() == 'completed') {
      return const Color(0xFF35C17E);
    } else if (status.toLowerCase() == 'cancelled' || status.toLowerCase() == 'refused') {
      return const Color(0xFFEB5757);
    }
    return Colors.grey;
  }

  String _getClientNotificationTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'booking':
        return 'BOOKING';
      case 'booking_accepted':
        return 'ACCEPTED';
      case 'booking_confirmed':
        return 'CONFIRMED';
      case 'payment':
        return 'PAYMENT';
      case 'payment_required':
        return 'PAYMENT';
      case 'review':
        return 'REVIEW';
      case 'review_reply':
        return 'REPLY';
      case 'reminder':
        return 'REMINDER';
      case 'system':
        return 'SYSTEM';
      default:
        return type.toUpperCase();
    }
  }

  void _handleClientNotificationNavigation(String type, String notificationId, Map<String, dynamic>? data) {
    // Current client navigation logic - keep as is
    // All booking-related notifications (booking, payment_required, reminder) navigate to booking detail
    if (type == 'booking' || type == 'payment_required' || type == 'reminder') {
      // Navigate to client booking detail screen
      try {
        final bookingId = data?['bookingId']?.toString() ?? notificationId;
        final muaName = data?['muaName']?.toString() ?? 'MUA';
        final service = data?['service']?.toString() ?? 'Service';
        final price = double.tryParse(data?['price']?.toString().replaceAll('€', '').replaceAll(',', '') ?? '0') ?? 0.0;
        final location = data?['location']?.toString() ?? '';
        final status = data?['status']?.toString() ?? 'pending';
        final pendingSubstatus = data?['pendingSubstatus']?.toString();
        
        // Parse date
        DateTime bookingDate;
        try {
          if (data?['date'] != null) {
            bookingDate = DateTime.parse(data!['date'].toString());
          } else {
            bookingDate = DateTime.now();
          }
        } catch (e) {
          bookingDate = DateTime.now();
        }
        
        // Parse time
        final time = data?['time']?.toString() ?? '10:00';
        final timezone = data?['timezone']?.toString();
        
        // If status is "accepted", change to "pending" with "awaiting_payment" substatus to show awaiting payment screen
        // This is because isAwaitingPayment checks for status == 'pending' && pendingSubstatus == 'awaiting_payment'
        final finalStatus = (status.toLowerCase() == 'accepted') ? 'pending' : status;
        final finalPendingSubstatus = (status.toLowerCase() == 'accepted' && pendingSubstatus == null)
            ? 'awaiting_payment'
            : pendingSubstatus;
        
        final booking = BookingModel(
          id: bookingId,
          muaId: data?['muaId']?.toString() ?? '',
          muaName: muaName,
          userId: data?['userId']?.toString() ?? '',
          service: service,
          date: bookingDate,
          time: time,
          timezone: timezone,
          location: location,
          price: price,
          status: finalStatus,
          pendingSubstatus: finalPendingSubstatus,
          createdAt: DateTime.now(),
        );
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClientBookingDetailScreen(booking: booking),
          ),
        );
      } catch (e) {
        // If parsing fails, navigate to bookings screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookingsScreen(),
          ),
        );
      }
    } else if (type == 'review') {
      // Review reminder: navigate to the specific booking detail screen where "Write review" button is shown
      // This is for completed bookings where the client can write a review
      final bookingId = data?['bookingId']?.toString();
      
      if (bookingId != null) {
        // Try to navigate to the specific booking detail screen
        try {
          final muaName = data?['muaName']?.toString() ?? 'MUA';
          final service = data?['service']?.toString() ?? 'Service';
          final muaId = data?['muaId']?.toString() ?? '';
          
          // For review reminders, the booking should be completed
          final booking = BookingModel(
            id: bookingId,
            muaId: muaId,
            muaName: muaName,
            userId: data?['userId']?.toString() ?? '',
            service: service,
            date: DateTime.now().subtract(const Duration(days: 1)), // Completed booking is in the past
            time: '10:00',
            timezone: 'CET',
            location: data?['location']?.toString() ?? '',
            price: 0.0,
            status: 'completed', // Completed status to show write review button
            pendingSubstatus: null,
            createdAt: DateTime.now(),
          );
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClientBookingDetailScreen(booking: booking),
            ),
          );
        } catch (e) {
          // If parsing fails, navigate to bookings screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BookingsScreen(),
            ),
          );
        }
      } else {
        // No bookingId, navigate to My Reviews screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MyReviewsScreen(),
          ),
        );
      }
    } else if (type == 'review_reply') {
      // Review reply: navigate to My Reviews screen where the MUA reply is visible
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MyReviewsScreen(),
        ),
      );
    } else if (type == 'payment') {
      // Navigate to bookings screen for payment notifications
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const BookingsScreen(),
        ),
      );
    }
    // For other types (like, verified - not relevant for clients), just mark as read
  }
}

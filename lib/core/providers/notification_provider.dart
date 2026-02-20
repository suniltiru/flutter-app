import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_provider.dart';
import '../../shared/utils/date_formatter.dart';

class NotificationProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  Set<String> _readNotificationIds = {}; // Track read notification IDs

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _loadReadNotificationIds() async {
    final prefs = await SharedPreferences.getInstance();
    final readIdsString = prefs.getString('read_notification_ids');
    if (readIdsString != null && readIdsString.isNotEmpty) {
      _readNotificationIds = readIdsString.split(',').toSet();
    }
  }

  Future<void> _saveReadNotificationIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('read_notification_ids', _readNotificationIds.join(','));
  }

  Future<void> loadNotifications({String? accountType}) async {
    setLoading(true);

    // Load previously read notification IDs
    await _loadReadNotificationIds();

    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();
    
    // Check if user is MUA or client
    final isMua = accountType == 'makeup_artist' || accountType == 'mua';
    
    final newNotifications = isMua ? [
      // MUA-specific notifications
      {
        'id': 'mua_1',
        'title': 'New Booking Request',
        'message': 'Jessica Chen requested a Bridal Makeup appointment',
        'type': 'booking',
        'is_read': false,
        'time': '10 minutes ago',
        'created_at': now.subtract(const Duration(minutes: 10)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_1',
          'clientName': 'Jessica Chen',
          'service': 'Bridal Makeup',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 5))),
          'time': '14:00',
          'timezone': 'CET',
          'status': 'Pending',
          'urgency': 'Urgent',
          'price': '€350',
          'location': 'Amsterdam, NL',
          'isOnLocation': true,
          'notes': 'Wedding ceremony at 4 PM',
        },
      },
      {
        'id': 'mua_2',
        'title': 'Portfolio Like',
        'message': 'Someone liked your portfolio photo',
        'type': 'like',
        'is_read': false,
        'time': '1 hour ago',
        'created_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'data': {
          'photoIndex': 2,
        },
      },
      {
        'id': 'mua_3',
        'title': 'New Review',
        'message': 'You received a 5-star review from Emma Wilson',
        'type': 'review',
        'is_read': false,
        'time': '3 hours ago',
        'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'data': {
          'reviewId': 'review_mua_1',
        },
      },
      {
        'id': 'mua_4',
        'title': 'Account Verified',
        'message': 'Your account has been verified!',
        'type': 'verified',
        'is_read': true,
        'time': '1 day ago',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'read_at': now.subtract(const Duration(hours: 20)).toIso8601String(),
      },
      {
        'id': 'mua_5',
        'title': 'New Booking Request',
        'message': 'Michael Smith requested a Natural Look appointment',
        'type': 'booking',
        'is_read': false,
        'time': '5 hours ago',
        'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_2',
          'clientName': 'Michael Smith',
          'service': 'Natural Look',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 7))),
          'time': '09:00',
          'timezone': 'CET',
          'status': 'Pending',
          'urgency': 'Standard',
          'price': '€200',
          'location': 'Rotterdam, NL',
          'isOnLocation': true,
        },
      },
      {
        'id': 'mua_6',
        'title': 'Portfolio Like',
        'message': '3 people liked your portfolio photo',
        'type': 'like',
        'is_read': true,
        'time': '2 days ago',
        'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
        'read_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'data': {
          'photoIndex': 5,
        },
      },
      {
        'id': 'mua_7',
        'title': 'Deposit Paid',
        'message': 'Jessica Chen has paid the deposit. Booking confirmed!',
        'type': 'payment',
        'is_read': false,
        'time': '30 minutes ago',
        'created_at': now.subtract(const Duration(minutes: 30)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_3',
          'clientName': 'Jessica Chen',
          'service': 'Bridal Makeup',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 5))),
          'time': '14:00',
          'timezone': 'CET',
          'status': 'Confirmed',
          'price': '€350',
          'location': 'Amsterdam, NL',
          'depositAmount': '€70',
        },
      },
      {
        'id': 'mua_8',
        'title': 'Booking Cancelled',
        'message': 'Michael Smith cancelled their Natural Look appointment',
        'type': 'booking',
        'is_read': false,
        'time': '2 hours ago',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_4',
          'clientName': 'Michael Smith',
          'service': 'Natural Look',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 7))),
          'time': '09:00',
          'timezone': 'CET',
          'status': 'Cancelled',
          'price': '€200',
          'location': 'Rotterdam, NL',
        },
      },
      {
        'id': 'mua_9',
        'title': 'Deposit Paid',
        'message': 'Emma Wilson has paid the deposit. Booking confirmed!',
        'type': 'payment',
        'is_read': true,
        'time': '1 day ago',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'read_at': now.subtract(const Duration(hours: 20)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_5',
          'clientName': 'Emma Wilson',
          'service': 'Evening Glam',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 10))),
          'time': '18:00',
          'timezone': 'CET',
          'status': 'Confirmed',
          'price': '€250',
          'location': 'Utrecht, NL',
          'depositAmount': '€50',
        },
      },
      {
        'id': 'mua_10',
        'title': 'New Booking Request',
        'message': 'Sophie Anderson requested a Bridal Package appointment',
        'type': 'booking',
        'is_read': false,
        'time': '4 hours ago',
        'created_at': now.subtract(const Duration(hours: 4)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_6',
          'clientName': 'Sophie Anderson',
          'service': 'Bridal Package',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 12))),
          'time': '10:00',
          'timezone': 'CET',
          'status': 'Pending',
          'urgency': 'Standard',
          'price': '€400',
          'location': 'Rotterdam, NL',
          'isOnLocation': true,
        },
      },
      {
        'id': 'mua_11',
        'title': 'Booking Cancelled',
        'message': 'Laura Kim cancelled their Evening Glam appointment',
        'type': 'booking',
        'is_read': true,
        'time': '3 days ago',
        'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
        'read_at': now.subtract(const Duration(days: 2)).toIso8601String(),
        'data': {
          'bookingId': 'booking_mua_7',
          'clientName': 'Laura Kim',
          'service': 'Evening Glam',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 8))),
          'time': '19:00',
          'timezone': 'CET',
          'status': 'Cancelled',
          'price': '€300',
          'location': 'Amsterdam, NL',
        },
      },
      {
        'id': 'mua_12',
        'title': 'New Review',
        'message': 'You received a 4-star review from James Lee',
        'type': 'review',
        'is_read': false,
        'time': '6 hours ago',
        'created_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
        'data': {
          'reviewId': 'review_mua_2',
        },
      },
      {
        'id': 'mua_13',
        'title': 'Portfolio Like',
        'message': '5 people liked your portfolio photo',
        'type': 'like',
        'is_read': false,
        'time': '8 hours ago',
        'created_at': now.subtract(const Duration(hours: 8)).toIso8601String(),
        'data': {
          'photoIndex': 3,
        },
      },
    ] : [
      {
        'id': '1',
        'title': 'Booking Accepted',
        'message': 'Sarah Johnson has accepted your booking request',
        'type': 'booking',
        'is_read': false,
        'time': '2 hours ago',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'data': {
          'bookingId': 'booking_1',
          'muaId': 'mua_1',
          'muaName': 'Sarah Johnson',
          'service': 'Bridal Makeup',
          'date':
              now.add(const Duration(days: 5)).toIso8601String().split('T')[0],
          'time': '14:00',
          'timezone': 'CET',
          'status': 'accepted',
          'pendingSubstatus': null,
          'price': '350',
          'location': 'Amsterdam, NL',
        },
      },
      {
        'id': '2',
        'title': 'Payment Required',
        'message': 'Please pay the 20% deposit to confirm your booking with Maria Garcia',
        'type': 'payment_required',
        'is_read': false,
        'time': '5 hours ago',
        'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'data': {
          'bookingId': 'booking_2',
          'muaId': 'mua_2',
          'muaName': 'Maria Garcia',
          'service': 'Natural Glam',
          'date':
              DateFormatter.formatDate(now.add(const Duration(days: 7))),
          'time': '11:00',
          'timezone': 'CET',
          'status': 'pending',
          'pendingSubstatus': 'awaiting_payment',
          'price': '200',
          'location': 'Rotterdam, NL',
        },
      },
      {
        'id': '3',
        'title': 'Booking Confirmed',
        'message': 'Your booking with Emma Wilson is confirmed',
        'type': 'booking',
        'is_read': true,
        'time': '1 day ago',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'read_at': now.subtract(const Duration(hours: 12)).toIso8601String(),
        'data': {
          'bookingId': 'booking_3',
          'muaId': 'mua_3',
          'muaName': 'Emma Wilson',
          'service': 'Evening Glam',
          'date':
              DateFormatter.formatDate(now.add(const Duration(days: 10))),
          'time': '18:00',
          'timezone': 'CET',
          'status': 'confirmed',
          'pendingSubstatus': null,
          'price': '250',
          'location': 'Utrecht, NL',
        },
      },
      {
        'id': '4',
        'title': 'Appointment Reminder',
        'message': 'Reminder: Your appointment with Sophie Chen is tomorrow at 11:00',
        'type': 'reminder',
        'is_read': false,
        'time': '3 hours ago',
        'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'data': {
          'bookingId': 'booking_4',
          'muaId': 'mua_4',
          'muaName': 'Sophie Chen',
          'service': 'Bridal Makeup',
          'date':
              DateFormatter.formatDate(now.add(const Duration(days: 1))),
          'time': '11:00',
          'timezone': 'CET',
          'status': 'confirmed',
          'pendingSubstatus': null,
          'price': '300',
          'location': 'Amsterdam, NL',
        },
      },
      {
        'id': '5',
        'title': 'Review Reminder',
        'message': 'Don\'t forget to leave a review for your completed booking with Olivia Brown',
        'type': 'review',
        'is_read': true,
        'time': '2 days ago',
        'created_at':
            DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'read_at': DateTime.now()
            .subtract(const Duration(hours: 36))
            .toIso8601String(),
        'data': {
          'bookingId': 'booking_5',
          'muaId': 'mua_5',
          'muaName': 'Olivia Brown',
          'service': 'Natural Glam',
        },
      },
      {
        'id': '8',
        'title': 'Review Reply',
        'message': 'Sarah Johnson replied to your review',
        'type': 'review_reply',
        'is_read': false,
        'time': '1 hour ago',
        'created_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'data': {
          'bookingId': 'booking_1',
          'muaId': 'mua_1',
          'muaName': 'Sarah Johnson',
          'reviewId': 'review_1',
        },
      },
      {
        'id': '6',
        'title': 'Booking Cancelled',
        'message': 'Sarah Johnson has cancelled your booking',
        'type': 'booking',
        'is_read': false,
        'time': '4 hours ago',
        'created_at':
            DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
        'data': {
          'bookingId': 'booking_6',
          'muaId': 'mua_1',
          'muaName': 'Sarah Johnson',
          'service': 'Bridal Makeup',
          'date': DateFormatter.formatDate(now.add(const Duration(days: 8))),
          'time': '14:00',
          'timezone': 'CET',
          'status': 'cancelled',
          'pendingSubstatus': null,
          'price': '350',
          'location': 'Amsterdam, NL',
        },
      },
      {
        'id': '7',
        'title': 'Booking Completed',
        'message': 'Your appointment with Maria Garcia has been completed',
        'type': 'booking',
        'is_read': true,
        'time': '3 days ago',
        'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
        'read_at': now.subtract(const Duration(days: 2)).toIso8601String(),
        'data': {
          'bookingId': 'booking_7',
          'muaId': 'mua_2',
          'muaName': 'Maria Garcia',
          'service': 'Natural Glam',
          'date':
              DateFormatter.formatDate(now.subtract(const Duration(days: 1))),
          'time': '11:00',
          'timezone': 'CET',
          'status': 'completed',
          'pendingSubstatus': null,
          'price': '200',
          'location': 'Rotterdam, NL',
        },
      },
    ];

    // Preserve read state from previously read notifications
    for (final notification in newNotifications) {
      final notificationId = notification['id'] as String;
      if (_readNotificationIds.contains(notificationId)) {
        notification['is_read'] = true;
        if (notification['read_at'] == null) {
          notification['read_at'] = DateTime.now().toIso8601String();
        }
      }
    }

    _notifications = newNotifications;

    _unreadCount =
        _notifications.where((notification) => !notification['is_read']).length;

    setLoading(false);
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = _notifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1) {
      _notifications[index]['is_read'] = true;
      _notifications[index]['read_at'] = DateTime.now().toIso8601String();
      _readNotificationIds.add(notificationId);
      await _saveReadNotificationIds();
      _unreadCount = _notifications.where((n) => !n['is_read']).length;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 500));

    for (final notification in _notifications) {
      final notificationId = notification['id'] as String;
      notification['is_read'] = true;
      notification['read_at'] = DateTime.now().toIso8601String();
      _readNotificationIds.add(notificationId);
    }
    await _saveReadNotificationIds();
    _unreadCount = 0;
    notifyListeners();
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    await loadNotifications();
  }

  List<Map<String, dynamic>> getNotificationsByType(String type) {
    return _notifications
        .where((notification) => notification['type'] == type)
        .toList();
  }

  List<Map<String, dynamic>> getUnreadNotifications() {
    return _notifications
        .where((notification) => !notification['is_read'])
        .toList();
  }

  List<Map<String, dynamic>> getReadNotifications() {
    return _notifications
        .where((notification) => notification['is_read'])
        .toList();
  }

  List<Map<String, dynamic>> getFilteredNotifications(String filter) {
    switch (filter) {
      case 'All':
        return _notifications;
      case 'Unread':
        return getUnreadNotifications();
      case 'Read':
        return getReadNotifications();
      default:
        return _notifications;
    }
  }

  Map<String, int> getNotificationStats() {
    final total = _notifications.length;
    final unread = _unreadCount;
    final read = total - unread;

    final byType = <String, int>{};
    for (final notification in _notifications) {
      final type = notification['type'] as String;
      byType[type] = (byType[type] ?? 0) + 1;
    }

    return {
      'total': total,
      'unread': unread,
      'read': read,
      ...byType,
    };
  }

  void clearNotifications() {
    _notifications = [];
    _unreadCount = 0;
    notifyListeners();
  }
}

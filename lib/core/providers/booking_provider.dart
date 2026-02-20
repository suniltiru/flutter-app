import 'package:flutter/material.dart';

class BookingProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _upcomingBookings = [];
  List<Map<String, dynamic>> _pastBookings = [];
  Map<String, dynamic>? _selectedBooking;
  bool _isLoading = false;
  String _statusFilter = 'all';

  List<Map<String, dynamic>> get bookings => _bookings;
  List<Map<String, dynamic>> get upcomingBookings => _upcomingBookings;
  List<Map<String, dynamic>> get pastBookings => _pastBookings;
  Map<String, dynamic>? get selectedBooking => _selectedBooking;
  bool get isLoading => _isLoading;
  String get statusFilter => _statusFilter;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSelectedBooking(Map<String, dynamic>? booking) {
    _selectedBooking = booking;
    notifyListeners();
  }

  Future<void> loadBookings() async {
    setLoading(true);

    await Future.delayed(const Duration(seconds: 1));

    _bookings = [
      {
        'id': '1',
        'mua_name': 'Sophie Anderson',
        'service': 'Bridal Makeup',
        'booking_date':
            DateTime.now().add(const Duration(days: 5)).toIso8601String(),
        'booking_time': '14:00',
        'status': 'Geaccepteerd',
        'price': 120.0,
        'location': 'Studio',
      },
      {
        'id': '2',
        'mua_name': 'Emma Martinez',
        'service': 'Natural Look',
        'booking_date':
            DateTime.now().add(const Duration(days: 10)).toIso8601String(),
        'booking_time': '10:00',
        'status': 'In behandeling',
        'price': 85.0,
        'location': 'Client Location',
      },
    ];

    final now = DateTime.now();
    _upcomingBookings = _bookings.where((booking) {
      final bookingDate = DateTime.parse(booking['booking_date']);
      return bookingDate.isAfter(now);
    }).toList();

    _pastBookings = _bookings.where((booking) {
      final bookingDate = DateTime.parse(booking['booking_date']);
      return bookingDate.isBefore(now);
    }).toList();

    setLoading(false);
    notifyListeners();
  }

  Future<bool> createBooking({
    required String muaId,
    required String serviceId,
    required DateTime bookingDate,
    required String bookingTime,
    String? notes,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  Future<bool> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  Future<bool> rescheduleBooking({
    required String bookingId,
    required DateTime newDate,
    required String newTime,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  void clearBookings() {
    _bookings = [];
    _upcomingBookings = [];
    _pastBookings = [];
    notifyListeners();
  }
}

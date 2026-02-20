import '../../shared/models/booking_model.dart';

class BookingService {
  static Future<List<BookingModel>> getBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      // Upcoming Bookings
      BookingModel(
        id: '1',
        userId: userId,
        muaId: 'mua1',
        muaName: 'Sarah Williams',
        service: 'Bridal Makeup',
        date: DateTime.now().add(const Duration(days: 5)),
        time: '10:00 AM',
        location: 'Amsterdam, NL',
        price: 150.0,
        status: 'upcoming',
        createdAt: DateTime.now(),
      ),
      BookingModel(
        id: '2',
        userId: userId,
        muaId: 'mua2',
        muaName: 'Emma Johnson',
        service: 'Natural Glam',
        date: DateTime.now().add(const Duration(days: 12)),
        time: '2:00 PM',
        location: 'Rotterdam, NL',
        price: 85.0,
        status: 'upcoming',
        createdAt: DateTime.now(),
      ),

      // Confirmed Bookings
      BookingModel(
        id: '3',
        userId: userId,
        muaId: 'mua3',
        muaName: 'Sophie Anderson',
        service: 'Evening Makeup',
        date: DateTime.now().add(const Duration(days: 3)),
        time: '6:00 PM',
        location: 'Amsterdam, NL',
        price: 90.0,
        status: 'confirmed',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      BookingModel(
        id: '4',
        userId: userId,
        muaId: 'mua4',
        muaName: 'Maria Garcia',
        service: 'Special Events',
        date: DateTime.now().add(const Duration(days: 8)),
        time: '3:00 PM',
        location: 'The Hague, NL',
        price: 110.0,
        status: 'confirmed',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),

      // Pending Bookings
      BookingModel(
        id: '5',
        userId: userId,
        muaId: 'mua5',
        muaName: 'Anna Schmidt',
        service: 'K-Beauty',
        date: DateTime.now().add(const Duration(days: 15)),
        time: '11:00 AM',
        location: 'Eindhoven, NL',
        price: 85.0,
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),

      // Completed Bookings
      BookingModel(
        id: '6',
        userId: userId,
        muaId: 'mua6',
        muaName: 'Lisa Brown',
        service: 'Photoshoot Makeup',
        date: DateTime.now().subtract(const Duration(days: 10)),
        time: '11:00 AM',
        location: 'Utrecht, NL',
        price: 120.0,
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      BookingModel(
        id: '7',
        userId: userId,
        muaId: 'mua7',
        muaName: 'Jennifer Lee',
        service: 'Full Beat',
        date: DateTime.now().subtract(const Duration(days: 25)),
        time: '2:00 PM',
        location: 'Amsterdam, NL',
        price: 90.0,
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),

      // Refused Bookings
      BookingModel(
        id: '8',
        userId: userId,
        muaId: 'mua8',
        muaName: 'Rachel Green',
        service: 'Asian Makeup',
        date: DateTime.now().subtract(const Duration(days: 5)),
        time: '1:00 PM',
        location: 'Rotterdam, NL',
        price: 80.0,
        status: 'refused',
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
      ),

      // Cancelled Bookings
      BookingModel(
        id: '9',
        userId: userId,
        muaId: 'mua9',
        muaName: 'Michelle Chen',
        service: 'Editorial Makeup',
        date: DateTime.now().subtract(const Duration(days: 20)),
        time: '4:00 PM',
        location: 'Amsterdam, NL',
        price: 100.0,
        status: 'cancelled',
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
    ];
  }

  static Future<List<BookingModel>> getUpcomingBookings(String userId) async {
    final bookings = await getBookings(userId);
    return bookings.where((b) => b.status == 'upcoming').toList();
  }

  static Future<bool> hasUpcomingBookings(String userId) async {
    final bookings = await getUpcomingBookings(userId);
    return bookings.isNotEmpty;
  }

  static Future<bool> createBooking(BookingModel booking) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  static Future<bool> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  static Future<BookingModel?> getBookingById(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }

  static Future<List<BookingModel>> getAllBookings(String userId) async {
    return await getBookings(userId);
  }
}

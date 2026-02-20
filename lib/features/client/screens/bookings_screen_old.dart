import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/services/booking_service.dart' as booking_svc;
import '../../../shared/models/booking_model.dart';
import '../../../shared/widgets/notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import 'booking_history_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  String _selectedFilter = 'all'; // 'all', 'pending', 'confirmed'

  // Format time to AM/PM format
  String _formatTime(String time) {
    try {
      // Remove any existing AM/PM from the time string
      String cleanTime = time
          .replaceAll(RegExp(r'\s*(AM|PM)', caseSensitive: false), '')
          .trim();

      final parts = cleanTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];

      if (hour == 0) {
        return minute == '00' ? '12AM' : '12:${minute}AM';
      } else if (hour < 12) {
        return minute == '00' ? '${hour}AM' : '${hour}:${minute}AM';
      } else if (hour == 12) {
        return minute == '00' ? '12PM' : '12:${minute}PM';
      } else {
        return minute == '00' ? '${hour - 12}PM' : '${hour - 12}:${minute}PM';
      }
    } catch (e) {
      return time; // Return original if parsing fails
    }
  }

  // Localization helper
  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'bookings':
        switch (lang) {
          case 'nl':
            return 'Mijn Boekingen';
          case 'de':
            return 'Meine Buchungen';
          case 'fr':
            return 'Mes Réservations';
          case 'es':
            return 'Mis Reservas';
          default:
            return 'My Bookings';
        }
      case 'confirmed_bookings':
        switch (lang) {
          case 'nl':
            return 'Bevestigde Boekingen';
          case 'de':
            return 'Bestätigte Buchungen';
          case 'fr':
            return 'Réservations Confirmées';
          case 'es':
            return 'Reservas Confirmadas';
          default:
            return 'Confirmed Bookings';
        }
      case 'pending_bookings':
        switch (lang) {
          case 'nl':
            return 'Wachtende Boekingen';
          case 'de':
            return 'Ausstehende Buchungen';
          case 'fr':
            return 'Réservations en Attente';
          case 'es':
            return 'Reservas Pendientes';
          default:
            return 'Pending Bookings';
        }
      case 'no_active_bookings':
        switch (lang) {
          case 'nl':
            return 'Geen Actieve Boekingen';
          case 'de':
            return 'Keine Aktiven Buchungen';
          case 'fr':
            return 'Aucune Réservation Active';
          case 'es':
            return 'Sin Reservas Activas';
          default:
            return 'No Active Bookings';
        }
      case 'no_bookings_yet':
        switch (lang) {
          case 'nl':
            return 'Nog Geen Boekingen';
          case 'de':
            return 'Noch Keine Buchungen';
          case 'fr':
            return 'Aucune Réservation';
          case 'es':
            return 'Sin Reservas';
          default:
            return 'No Bookings Yet';
        }
      case 'upcoming_bookings_will_appear':
        switch (lang) {
          case 'nl':
            return 'Je aankomende boekingen verschijnen hier';
          case 'de':
            return 'Deine kommenden Buchungen erscheinen hier';
          case 'fr':
            return 'Tes prochaines réservations apparaîtront ici';
          case 'es':
            return 'Tus próximas reservas aparecerán aquí';
          default:
            return 'Your upcoming bookings will appear here';
        }
      case 'no_confirmed_or_pending':
        switch (lang) {
          case 'nl':
            return 'Je hebt geen bevestigde of wachtende boekingen';
          case 'de':
            return 'Du hast keine bestätigten oder ausstehenden Buchungen';
          case 'fr':
            return 'Tu n\'as aucune réservation confirmée ou en attente';
          case 'es':
            return 'No tienes reservas confirmadas o pendientes';
          default:
            return 'You don\'t have any confirmed or pending bookings';
        }
      case 'view_all_history':
        switch (lang) {
          case 'nl':
            return 'Bekijk Alle Geschiedenis';
          case 'de':
            return 'Alle Geschichte Anzeigen';
          case 'fr':
            return 'Voir Toute l\'Histoire';
          case 'es':
            return 'Ver Todo el Historial';
          default:
            return 'View All History';
        }
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeProvider, LanguageProvider, AuthProvider>(
      builder: (context, themeProvider, languageProvider, authProvider, child) {
        final isDark = themeProvider.isDarkMode(context);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              _getLocalizedText('bookings', languageProvider),
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(
              color: Colors.black87,
            ),
            actions: [
              // Notification Bell
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NotificationsScreen()),
                  );
                },
                child: Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: const Color(0xFF1A202C),
                    size: 24,
                  ),
                ),
              ),
              // Settings Icon
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsScreen()),
                  );
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    color: const Color(0xFF1A202C),
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: FutureBuilder<List<BookingModel>>(
            future: booking_svc.BookingService.getBookings(authProvider.userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading bookings',
                    style: TextStyle(
                      color: Colors.black87,
                    ),
                  ),
                );
              }

              final bookings = snapshot.data ?? [];

              if (bookings.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _getLocalizedText('no_bookings_yet', languageProvider),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getLocalizedText(
                            'upcoming_bookings_will_appear', languageProvider),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Group bookings by status - only show confirmed and pending
              final confirmedBookings =
                  bookings.where((b) => b.status == 'confirmed').toList();
              final pendingBookings =
                  bookings.where((b) => b.status == 'pending').toList();

              // Add fake bookings for testing
              final fakeConfirmedBookings = [
                BookingModel(
                  id: 'fake_confirmed_1',
                  userId: authProvider.userId,
                  muaId: 'mua_1',
                  muaName: 'Sophie Anderson',
                  service: 'Bridal Makeup',
                  date: DateTime.now().add(const Duration(days: 5)),
                  time: '10:00',
                  price: 120,
                  status: 'confirmed',
                  location: 'Amsterdam',
                  createdAt: DateTime.now(),
                ),
                BookingModel(
                  id: 'fake_confirmed_2',
                  userId: authProvider.userId,
                  muaId: 'mua_2',
                  muaName: 'Emma Wilson',
                  service: 'Natural Glam',
                  date: DateTime.now().add(const Duration(days: 8)),
                  time: '14:30',
                  price: 80,
                  status: 'confirmed',
                  location: 'Rotterdam',
                  createdAt: DateTime.now(),
                ),
                BookingModel(
                  id: 'fake_confirmed_3',
                  userId: authProvider.userId,
                  muaId: 'mua_3',
                  muaName: 'Lisa Martinez',
                  service: 'Evening Makeup',
                  date: DateTime.now().add(const Duration(days: 12)),
                  time: '18:00',
                  price: 90,
                  status: 'confirmed',
                  location: 'Utrecht',
                  createdAt: DateTime.now(),
                ),
              ];

              final fakePendingBookings = [
                BookingModel(
                  id: 'fake_pending_1',
                  userId: authProvider.userId,
                  muaId: 'mua_4',
                  muaName: 'Sarah Johnson',
                  service: 'Hair Styling',
                  date: DateTime.now().add(const Duration(days: 3)),
                  time: '11:00',
                  price: 75,
                  status: 'pending',
                  location: 'Den Haag',
                  createdAt: DateTime.now(),
                ),
                BookingModel(
                  id: 'fake_pending_2',
                  userId: authProvider.userId,
                  muaId: 'mua_5',
                  muaName: 'Maria Garcia',
                  service: 'On-Location Services',
                  date: DateTime.now().add(const Duration(days: 7)),
                  time: '16:00',
                  price: 95,
                  status: 'pending',
                  location: 'Eindhoven',
                  createdAt: DateTime.now(),
                ),
                BookingModel(
                  id: 'fake_pending_3',
                  userId: authProvider.userId,
                  muaId: 'mua_6',
                  muaName: 'Anna Thompson',
                  service: 'Ziana',
                  date: DateTime.now().add(const Duration(days: 10)),
                  time: '13:30',
                  price: 110,
                  status: 'pending',
                  location: 'Tilburg',
                  createdAt: DateTime.now(),
                ),
              ];

              // Combine real and fake bookings
              final allConfirmedBookings = [
                ...confirmedBookings,
                ...fakeConfirmedBookings
              ];
              final allPendingBookings = [
                ...pendingBookings,
                ...fakePendingBookings
              ];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (allPendingBookings.isNotEmpty) ...[
                      _buildBookingSection(
                          context,
                          _getLocalizedText(
                              'pending_bookings', languageProvider),
                          allPendingBookings,
                          isDark,
                          true),
                      const SizedBox(height: 24),
                    ],
                    if (allConfirmedBookings.isNotEmpty) ...[
                      _buildBookingSection(
                          context,
                          _getLocalizedText(
                              'confirmed_bookings', languageProvider),
                          allConfirmedBookings,
                          isDark,
                          true),
                      const SizedBox(height: 24),
                    ],

                    if (allConfirmedBookings.isEmpty &&
                        allPendingBookings.isEmpty) ...[
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 64,
                                color: isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _getLocalizedText(
                                    'no_active_bookings', languageProvider),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.grey[300]
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getLocalizedText('no_confirmed_or_pending',
                                    languageProvider),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // View All History Button at bottom
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingHistoryScreen(
                                  userId: authProvider.userId,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF15E66),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.history,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _getLocalizedText(
                                    'view_all_history', languageProvider),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBookingSection(BuildContext context, String title,
      List<BookingModel> bookings, bool isDark, bool isExpandable) {
    return _BookingSection(
      title: title,
      bookings: bookings,
      isDark: isDark,
      isExpandable: isExpandable,
      onBookingTap: (booking) => _showBookingDetails(context, booking, isDark),
    );
  }

  Widget _buildBookingCard(
      BuildContext context, BookingModel booking, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _showBookingDetails(context, booking, isDark);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.muaName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.service,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${booking.date.day}/${booking.date.month}/${booking.date.year} at ${_formatTime(booking.time)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '€${booking.price}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF15E66),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: booking.status == 'confirmed'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        booking.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: booking.status == 'confirmed'
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBookingDetails(
      BuildContext context, BookingModel booking, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[600] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking Details',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailRow('MUA', booking.muaName, isDark),
                  _buildDetailRow('Service', booking.service, isDark),
                  _buildDetailRow('Date', booking.date.toString(), isDark),
                  _buildDetailRow('Time', booking.time, isDark),
                  _buildDetailRow('Price', '€${booking.price}', isDark),
                  _buildDetailRow(
                      'Status', booking.status.toUpperCase(), isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingSection extends StatelessWidget {
  final String title;
  final List<BookingModel> bookings;
  final bool isDark;
  final bool isExpandable;
  final Function(BookingModel) onBookingTap;

  // Format time to AM/PM format
  String _formatTime(String time) {
    try {
      // Remove any existing AM/PM from the time string
      String cleanTime = time
          .replaceAll(RegExp(r'\s*(AM|PM)', caseSensitive: false), '')
          .trim();

      final parts = cleanTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];

      if (hour == 0) {
        return minute == '00' ? '12AM' : '12:${minute}AM';
      } else if (hour < 12) {
        return minute == '00' ? '${hour}AM' : '${hour}:${minute}AM';
      } else if (hour == 12) {
        return minute == '00' ? '12PM' : '12:${minute}PM';
      } else {
        return minute == '00' ? '${hour - 12}PM' : '${hour - 12}:${minute}PM';
      }
    } catch (e) {
      return time; // Return original if parsing fails
    }
  }

  const _BookingSection({
    required this.title,
    required this.bookings,
    required this.isDark,
    required this.isExpandable,
    required this.onBookingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        shape: Border(),
        collapsedShape: Border(),
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${bookings.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        initiallyExpanded: isExpandable,
        children: [
          Container(
            height: bookings.length > 2 ? 300 : null,
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: bookings
                      .map((booking) => _buildBookingCard(context, booking))
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, BookingModel booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            onBookingTap(booking);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.muaName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.service,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${booking.date.day}/${booking.date.month}/${booking.date.year} at ${_formatTime(booking.time)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '€${booking.price}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF15E66),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: booking.status == 'confirmed'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        booking.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: booking.status == 'confirmed'
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

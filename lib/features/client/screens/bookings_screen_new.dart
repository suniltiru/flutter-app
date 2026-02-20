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

  // Format time to compact AM/PM format (e.g., 6AM, 2:30PM)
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
      case 'all_bookings':
        switch (lang) {
          case 'nl':
            return 'Alle Boekingen';
          case 'de':
            return 'Alle Buchungen';
          case 'fr':
            return 'Toutes les Réservations';
          case 'es':
            return 'Todas las Reservas';
          default:
            return 'All Bookings';
        }
      case 'pending_bookings':
        switch (lang) {
          case 'nl':
            return 'Wachtende';
          case 'de':
            return 'Ausstehend';
          case 'fr':
            return 'En Attente';
          case 'es':
            return 'Pendientes';
          default:
            return 'Pending';
        }
      case 'confirmed_bookings':
        switch (lang) {
          case 'nl':
            return 'Bevestigd';
          case 'de':
            return 'Bestätigt';
          case 'fr':
            return 'Confirmé';
          case 'es':
            return 'Confirmado';
          default:
            return 'Confirmed';
        }
      case 'no_bookings':
        switch (lang) {
          case 'nl':
            return 'Geen Boekingen';
          case 'de':
            return 'Keine Buchungen';
          case 'fr':
            return 'Aucune Réservation';
          case 'es':
            return 'Sin Reservas';
          default:
            return 'No Bookings';
        }
      case 'bookings_will_appear':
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
      case 'view_history':
        switch (lang) {
          case 'nl':
            return 'Bekijk Geschiedenis';
          case 'de':
            return 'Geschichte Anzeigen';
          case 'fr':
            return 'Voir l\'Historique';
          case 'es':
            return 'Ver Historial';
          default:
            return 'View History';
        }
      default:
        return key;
    }
  }

  // Group bookings by month and year
  Map<String, List<BookingModel>> _groupBookingsByMonth(
      List<BookingModel> bookings) {
    Map<String, List<BookingModel>> grouped = {};

    for (var booking in bookings) {
      final monthYear = '${booking.date.month}/${booking.date.year}';
      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(booking);
    }

    // Sort bookings within each month by date
    grouped.forEach((key, value) {
      value.sort((a, b) => a.date.compareTo(b.date));
    });

    return grouped;
  }

  // Get month name
  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeProvider, LanguageProvider, AuthProvider>(
      builder: (context, themeProvider, languageProvider, authProvider, child) {
        final isDark = themeProvider.isDarkMode(context);

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
          appBar: AppBar(
            title: Text(
              _getLocalizedText('bookings', languageProvider),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(
              color: isDark ? Colors.white : Colors.black87,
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
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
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
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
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
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }

              final bookings = snapshot.data ?? [];

              // Add fake bookings for testing
              final fakeBookings = [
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
              ];

              final allBookings = [...bookings, ...fakeBookings];

              if (allBookings.isEmpty) {
                return _buildEmptyState(isDark, languageProvider);
              }

              return _buildBookingsContent(
                  allBookings, isDark, languageProvider);
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark, LanguageProvider languageProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100])!,
                borderRadius: BorderRadius.circular(60),
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 60,
                color: isDark ? Colors.grey[400] : Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _getLocalizedText('no_bookings', languageProvider),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getLocalizedText('bookings_will_appear', languageProvider),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsContent(List<BookingModel> bookings, bool isDark,
      LanguageProvider languageProvider) {
    // Filter bookings based on selected filter
    List<BookingModel> filteredBookings = bookings;
    if (_selectedFilter == 'pending') {
      filteredBookings = bookings.where((b) => b.status == 'pending').toList();
    } else if (_selectedFilter == 'confirmed') {
      filteredBookings =
          bookings.where((b) => b.status == 'confirmed').toList();
    }

    // Group by month
    final groupedBookings = _groupBookingsByMonth(filteredBookings);
    final sortedMonths = groupedBookings.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aDate = DateTime(int.parse(aParts[1]), int.parse(aParts[0]));
        final bDate = DateTime(int.parse(bParts[1]), int.parse(bParts[0]));
        return aDate.compareTo(bDate);
      });

    return Column(
      children: [
        // Filter Tabs
        Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildFilterTab('all',
                  _getLocalizedText('all_bookings', languageProvider), isDark),
              _buildFilterTab(
                  'pending',
                  _getLocalizedText('pending_bookings', languageProvider),
                  isDark),
              _buildFilterTab(
                  'confirmed',
                  _getLocalizedText('confirmed_bookings', languageProvider),
                  isDark),
            ],
          ),
        ),

        // Bookings List
        Expanded(
          child: filteredBookings.isEmpty
              ? _buildEmptyState(isDark, languageProvider)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: sortedMonths.length,
                  itemBuilder: (context, index) {
                    final monthKey = sortedMonths[index];
                    final monthBookings = groupedBookings[monthKey]!;
                    final firstBooking = monthBookings.first;
                    final monthName = _getMonthName(firstBooking.date.month);
                    final year = firstBooking.date.year;

                    return _buildMonthSection(
                      '$monthName $year',
                      monthBookings,
                      isDark,
                    );
                  },
                ),
        ),

        // View History Button
        Container(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingHistoryScreen(
                      userId: Provider.of<AuthProvider>(context, listen: false)
                          .userId,
                    ),
                  ),
                );
              },
              icon: Icon(
                Icons.history,
                color: isDark ? Colors.white : const Color(0xFFF15E66),
              ),
              label: Text(
                _getLocalizedText('view_history', languageProvider),
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFFF15E66),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(
                  color: isDark ? Colors.grey[600]! : const Color(0xFFF15E66),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTab(String filter, String label, bool isDark) {
    final isSelected = _selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF1A202C) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? (isDark ? Colors.white : const Color(0xFF1A202C))
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSection(
      String monthYear, List<BookingModel> bookings, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  color: const Color(0xFFF15E66),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  monthYear,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          const SizedBox(height: 12),

          // Bookings List
          ...bookings
              .map((booking) => _buildBookingCard(booking, isDark))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
        ),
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
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _showBookingDetails(booking, isDark);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // MUA Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      booking.muaName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Booking Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.muaName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.service,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            size: 14,
                            color: Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${booking.date.day}/${booking.date.month}/${booking.date.year} at ${_formatTime(booking.time)}',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[500] : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Price and Status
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
                    const SizedBox(height: 8),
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

  void _showBookingDetails(BookingModel booking, bool isDark) {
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
                  _buildDetailRow('Service', booking.service, isDark),
                  _buildDetailRow('Date', booking.date.toString(), isDark),
                  _buildDetailRow('Time', _formatTime(booking.time), isDark),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
        ],
      ),
    );
  }
}

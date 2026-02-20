import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/services/booking_service.dart';
import '../../../shared/models/booking_model.dart';
import '../../../shared/widgets/notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import 'review_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  final String userId;

  const BookingHistoryScreen({
    super.key,
    required this.userId,
  });

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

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
      case 'booking_history':
        switch (lang) {
          case 'nl':
            return 'Boekingsgeschiedenis';
          case 'de':
            return 'Buchungsverlauf';
          case 'fr':
            return 'Historique des réservations';
          case 'es':
            return 'Historial de reservas';
          default:
            return 'Booking History';
        }
      case 'all_history':
        switch (lang) {
          case 'nl':
            return 'Alle Geschiedenis';
          case 'de':
            return 'Alle Geschichte';
          case 'fr':
            return 'Tout l\'Historique';
          case 'es':
            return 'Todo el Historial';
          default:
            return 'All History';
        }
      case 'completed_bookings':
        switch (lang) {
          case 'nl':
            return 'Voltooid';
          case 'de':
            return 'Abgeschlossen';
          case 'fr':
            return 'Terminé';
          case 'es':
            return 'Completado';
          default:
            return 'Completed';
        }
      case 'refused_bookings':
        switch (lang) {
          case 'nl':
            return 'Geweigerd';
          case 'de':
            return 'Abgelehnt';
          case 'fr':
            return 'Refusé';
          case 'es':
            return 'Rechazado';
          default:
            return 'Refused';
        }
      case 'cancelled_bookings':
        switch (lang) {
          case 'nl':
            return 'Geannuleerd';
          case 'de':
            return 'Storniert';
          case 'fr':
            return 'Annulé';
          case 'es':
            return 'Cancelado';
          default:
            return 'Cancelled';
        }
      case 'no_history':
        switch (lang) {
          case 'nl':
            return 'Geen Geschiedenis';
          case 'de':
            return 'Keine Geschichte';
          case 'fr':
            return 'Aucun Historique';
          case 'es':
            return 'Sin Historial';
          default:
            return 'No History';
        }
      case 'history_will_appear':
        switch (lang) {
          case 'nl':
            return 'Je voltooide, geweigerde en geannuleerde boekingen verschijnen hier';
          case 'de':
            return 'Deine abgeschlossenen, abgelehnten und stornierten Buchungen werden hier angezeigt';
          case 'fr':
            return 'Tes réservations terminées, refusées et annulées apparaîtront ici';
          case 'es':
            return 'Tus reservas completadas, rechazadas y canceladas aparecerán aquí';
          default:
            return 'Your completed, refused and cancelled bookings will appear here';
        }
      case 'write_review':
        switch (lang) {
          case 'nl':
            return 'Review';
          case 'de':
            return 'Bewertung';
          case 'fr':
            return 'Avis';
          case 'es':
            return 'Reseña';
          default:
            return 'Review';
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
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        final isDark = themeProvider.isDarkMode(context);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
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
                  title: Text(
                    _getLocalizedText('booking_history', languageProvider),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor:
                      isDark ? const Color(0xFF1A1A1A) : Colors.white,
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
                              builder: (context) =>
                                  const NotificationsScreen()),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2D2D2D)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.notifications_outlined,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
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
                          color: isDark
                              ? const Color(0xFF2D2D2D)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.settings_outlined,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(50),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2D2D2D)
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color:
                              isDark ? const Color(0xFF1A202C) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor:
                            isDark ? Colors.white : const Color(0xFF1A202C),
                        unselectedLabelColor:
                            isDark ? Colors.grey[400] : Colors.grey[600],
                        labelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        tabs: [
                          Tab(
                              text: _getLocalizedText(
                                  'completed_bookings', languageProvider)),
                          Tab(
                              text: _getLocalizedText(
                                  'refused_bookings', languageProvider)),
                          Tab(
                              text: _getLocalizedText(
                                  'cancelled_bookings', languageProvider)),
                        ],
                      ),
                    ),
                  ),
                ),
                body: FutureBuilder<List<BookingModel>>(
                  future: BookingService.getBookings(widget.userId),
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

                    // Add fake past bookings for testing
                    final fakePastBookings = [
                      BookingModel(
                        id: 'fake_past_1',
                        userId: widget.userId,
                        muaId: 'mua_past_1',
                        muaName: 'Jessica Brown',
                        service: 'Bridal Makeup',
                        date: DateTime.now().subtract(const Duration(days: 30)),
                        time: '09:00',
                        price: 120,
                        status: 'completed',
                        location: 'Amsterdam',
                        createdAt:
                            DateTime.now().subtract(const Duration(days: 35)),
                      ),
                      BookingModel(
                        id: 'fake_past_2',
                        userId: widget.userId,
                        muaId: 'mua_past_2',
                        muaName: 'Rachel Green',
                        service: 'Natural Glam',
                        date: DateTime.now().subtract(const Duration(days: 25)),
                        time: '14:30',
                        price: 80,
                        status: 'completed',
                        location: 'Rotterdam',
                        createdAt:
                            DateTime.now().subtract(const Duration(days: 30)),
                      ),
                      BookingModel(
                        id: 'fake_past_3',
                        userId: widget.userId,
                        muaId: 'mua_past_3',
                        muaName: 'Michelle Lee',
                        service: 'Evening Makeup',
                        date: DateTime.now().subtract(const Duration(days: 20)),
                        time: '18:00',
                        price: 90,
                        status: 'completed',
                        location: 'Utrecht',
                        createdAt:
                            DateTime.now().subtract(const Duration(days: 25)),
                      ),
                      BookingModel(
                        id: 'fake_past_4',
                        userId: widget.userId,
                        muaId: 'mua_past_4',
                        muaName: 'Amanda White',
                        service: 'Hair Styling',
                        date: DateTime.now().subtract(const Duration(days: 15)),
                        time: '11:00',
                        price: 75,
                        status: 'completed',
                        location: 'Den Haag',
                        createdAt:
                            DateTime.now().subtract(const Duration(days: 20)),
                      ),
                      BookingModel(
                        id: 'fake_past_5',
                        userId: widget.userId,
                        muaId: 'mua_past_5',
                        muaName: 'Nicole Taylor',
                        service: 'On-Location Services',
                        date: DateTime.now().subtract(const Duration(days: 10)),
                        time: '16:00',
                        price: 95,
                        status: 'completed',
                        location: 'Eindhoven',
                        createdAt:
                            DateTime.now().subtract(const Duration(days: 15)),
                      ),
                    ];

                    final allBookings = [...bookings, ...fakePastBookings];

                    if (allBookings.isEmpty) {
                      return _buildEmptyState(isDark, languageProvider);
                    }

                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _buildHistoryList(
                            allBookings, 'completed', isDark, languageProvider),
                        _buildHistoryList(
                            allBookings, 'refused', isDark, languageProvider),
                        _buildHistoryList(
                            allBookings, 'cancelled', isDark, languageProvider),
                      ],
                    );
                  },
                ),
              ),
            ),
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
                Icons.history_outlined,
                size: 60,
                color: isDark ? Colors.grey[400] : Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _getLocalizedText('no_history', languageProvider),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getLocalizedText('history_will_appear', languageProvider),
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

  Widget _buildHistoryList(List<BookingModel> bookings, String filter,
      bool isDark, LanguageProvider languageProvider) {
    // Filter bookings based on filter
    List<BookingModel> filteredBookings = bookings;
    if (filter == 'completed') {
      filteredBookings =
          bookings.where((b) => b.status == 'completed').toList();
    } else if (filter == 'refused') {
      filteredBookings = bookings.where((b) => b.status == 'refused').toList();
    } else if (filter == 'cancelled') {
      filteredBookings =
          bookings.where((b) => b.status == 'cancelled').toList();
    }

    // Group by month
    final groupedBookings = _groupBookingsByMonth(filteredBookings);
    final sortedMonths = groupedBookings.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aDate = DateTime(int.parse(aParts[1]), int.parse(aParts[0]));
        final bDate = DateTime(int.parse(bParts[1]), int.parse(bParts[0]));
        return bDate
            .compareTo(aDate); // Reverse order for history (newest first)
      });

    if (filteredBookings.isEmpty) {
      return _buildEmptyState(isDark, languageProvider);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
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
          languageProvider,
        );
      },
    );
  }

  Widget _buildMonthSection(String monthYear, List<BookingModel> bookings,
      bool isDark, LanguageProvider languageProvider) {
    return _HistoryMonthSection(
      monthYear: monthYear,
      bookings: bookings,
      isDark: isDark,
      languageProvider: languageProvider,
    );
  }

  Widget _buildBookingCard(
      BookingModel booking, bool isDark, LanguageProvider languageProvider) {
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
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: isDark ? Colors.grey[500] : Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${booking.date.day}/${booking.date.month}/${booking.date.year} at ${_formatTime(booking.time)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[500],
                              ),
                              overflow: TextOverflow.ellipsis,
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
                        color: _getStatusColor(booking.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        booking.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(booking.status),
                        ),
                      ),
                    ),
                    if (booking.status == 'completed') ...[
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4CAF50).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewScreen(
                                    booking: booking,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      _getLocalizedText(
                                          'write_review', languageProvider),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'refused':
        return Colors.red;
      case 'cancelled':
        return Colors.orange;
      default:
        return Colors.grey;
    }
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

class _HistoryMonthSection extends StatefulWidget {
  final String monthYear;
  final List<BookingModel> bookings;
  final bool isDark;
  final LanguageProvider languageProvider;

  const _HistoryMonthSection({
    required this.monthYear,
    required this.bookings,
    required this.isDark,
    required this.languageProvider,
  });

  @override
  State<_HistoryMonthSection> createState() => _HistoryMonthSectionState();
}

class _HistoryMonthSectionState extends State<_HistoryMonthSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month Header - Clickable to expand/collapse
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color:
                    widget.isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isDark ? Colors.grey[700]! : Colors.grey[200]!,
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
                    widget.monthYear,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark
                          ? Colors.white
                          : const Color(0xFF1A202C),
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
                      '${widget.bookings.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Bookings List - Only show when expanded
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            ...widget.bookings
                .map((booking) => _buildBookingCard(
                    booking, widget.isDark, widget.languageProvider))
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildBookingCard(
      BookingModel booking, bool isDark, LanguageProvider languageProvider) {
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
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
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
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: isDark ? Colors.grey[500] : Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${booking.date.day}/${booking.date.month}/${booking.date.year} at ${_formatTime(booking.time)}',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[500] : Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(booking.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(booking.status),
                      ),
                    ),
                  ),
                  if (booking.status == 'completed') ...[
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4CAF50).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReviewScreen(
                                  booking: booking,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _getLocalizedText(
                                        'write_review', languageProvider),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String time) {
    try {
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
      return time;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'refused':
        return Colors.red;
      case 'cancelled':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'write_review':
        switch (lang) {
          case 'nl':
            return 'Review';
          case 'de':
            return 'Bewertung';
          case 'fr':
            return 'Avis';
          case 'es':
            return 'Reseña';
          default:
            return 'Review';
        }
      default:
        return key;
    }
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

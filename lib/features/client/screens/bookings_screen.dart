import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/services/booking_service.dart' as booking_svc;
import '../../../shared/models/booking_model.dart';
import '../../../shared/widgets/notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import 'booking_history_screen.dart';
import 'review_screen.dart';
import 'client_booking_detail_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _selectedTab = 0; // 0 = Komend, 1 = Geschiedenis
  String _selectedUpcomingFilter = 'all'; // 'all', 'pending', 'confirmed'
  String _selectedHistoryFilter =
      'completed'; // 'completed', 'refused', 'cancelled'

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
            return 'Boekingen';
          case 'de':
            return 'Buchungen';
          case 'fr':
            return 'Réservations';
          case 'es':
            return 'Reservas';
          default:
            return 'Bookings';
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
      case 'upcoming':
        switch (lang) {
          case 'nl':
            return 'Komend';
          case 'de':
            return 'Anstehend';
          case 'fr':
            return 'À venir';
          case 'es':
            return 'Próximos';
          default:
            return 'Upcoming';
        }
      case 'history':
        switch (lang) {
          case 'nl':
            return 'Geschiedenis';
          case 'de':
            return 'Verlauf';
          case 'fr':
            return 'Historique';
          case 'es':
            return 'Historial';
          default:
            return 'History';
        }
      case 'all':
        switch (lang) {
          case 'nl':
            return 'Alle';
          case 'de':
            return 'Alle';
          case 'fr':
            return 'Tout';
          case 'es':
            return 'Todo';
          default:
            return 'All';
        }
      case 'pending':
        switch (lang) {
          case 'nl':
            return 'Pending';
          case 'de':
            return 'Ausstehend';
          case 'fr':
            return 'En Attente';
          case 'es':
            return 'Pendiente';
          default:
            return 'Pending';
        }
      case 'confirmed':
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
      case 'completed':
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
      case 'refused':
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
      case 'cancelled':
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

    // Sort bookings within each month by date (most recent first)
    grouped.forEach((key, value) {
      value.sort((a, b) {
        // Sort by date descending (newest first)
        // If dates are the same, sort by createdAt (newest first)
        final dateCompare = b.date.compareTo(a.date);
        if (dateCompare != 0) return dateCompare;
        return b.createdAt.compareTo(a.createdAt);
      });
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

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            appBar: AppBar(
              backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              automaticallyImplyLeading: false,
              shape: Border(
                bottom: BorderSide(
                  color: isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.grey.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
              iconTheme: IconThemeData(
                color: isDark ? Colors.white : const Color(0xFF16151A),
              ),
              title: Text(
                _getLocalizedText('bookings', languageProvider),
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF111015),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.3,
                ),
              ),
              actions: [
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
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1C1C20)
                          : const Color(0xFFEDEDF1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      color: isDark ? Colors.white : const Color(0xFF111015),
                      size: 22,
                    ),
                  ),
                ),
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
                    margin: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1C1C20)
                          : const Color(0xFFEDEDF1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.settings_outlined,
                      color: isDark ? Colors.white : const Color(0xFF111015),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            body: FutureBuilder<List<BookingModel>>(
              future:
                  booking_svc.BookingService.getBookings(authProvider.userId),
              builder: (context, snapshot) {
                final bookings = snapshot.data ?? [];

                final fakeBookings = [
                  BookingModel(
                    id: 'fake_confirmed_1',
                    userId: authProvider.userId,
                    muaId: 'mua_1',
                    muaName: 'Sophie Anderson',
                    service: 'Bridal Makeup',
                    date: DateTime.now().add(const Duration(days: 5)),
                    time: '10:00',
                    timezone: 'CET',
                    price: 120,
                    status: 'confirmed',
                    location:
                        'Kalverstraat 123, 1012 PA Amsterdam, Netherlands',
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
                    timezone: 'CET',
                    price: 80,
                    status: 'confirmed',
                    location: 'Damrak 42, 1012 LK Amsterdam, Netherlands',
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
                    timezone: 'CET',
                    price: 75,
                    status: 'pending',
                    pendingSubstatus: 'waiting_for_mua',
                    location: 'Leidsestraat 15, 1017 PA Amsterdam, Netherlands',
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
                    timezone: 'CET',
                    price: 95,
                    status: 'pending',
                    pendingSubstatus: 'awaiting_payment',
                    location: 'Rokin 78, 1012 KW Amsterdam, Netherlands',
                    createdAt: DateTime.now(),
                  ),
                  BookingModel(
                    id: 'fake_pending_3',
                    userId: authProvider.userId,
                    muaId: 'mua_6',
                    muaName: 'Anna Schmidt',
                    service: 'K-Beauty',
                    date: DateTime.now().add(const Duration(days: 10)),
                    time: '11:00',
                    timezone: 'CET',
                    price: 85,
                    status: 'pending',
                    pendingSubstatus: 'waiting_for_mua',
                    location: 'Prinsengracht 123, 1015 Amsterdam, Netherlands',
                    createdAt: DateTime.now(),
                  ),
                ];

                final allBookings = [...bookings, ...fakeBookings];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Main Tabs: Komend and Geschiedenis (Full-width segmented)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: _buildTabs(isDark, languageProvider),
                    ),
                    // 2. Status Filter Chips (Below main tabs)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: _selectedTab == 0
                          ? _buildUpcomingFilterChips(isDark, languageProvider)
                          : _buildHistoryFilterChips(isDark, languageProvider),
                    ),
                    // 3. Bookings List (Below filter chips)
                    Expanded(
                      child: IndexedStack(
                        index: _selectedTab,
                        children: [
                          _buildBookingsList(allBookings, 'upcoming', isDark,
                              languageProvider),
                          _buildBookingsList(
                              allBookings, 'history', isDark, languageProvider),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark, LanguageProvider languageProvider) {
    return Container(
      key: const ValueKey('empty_state'),
      child: Center(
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
      ),
    );
  }

  Widget _buildUpcomingFilterChips(bool isDark, LanguageProvider languageProvider) {
    final filters = ['all', 'pending', 'confirmed'];
    final labelKeys = ['all', 'pending', 'confirmed'];

    return Row(
      children: List.generate(filters.length, (index) {
        final filter = filters[index];
        final label = _getLocalizedText(labelKeys[index], languageProvider);
        final isSelected = _selectedUpcomingFilter == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedUpcomingFilter = filter;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFF15E66)
                      : (isDark
                          ? const Color(0xFF1C1C20)
                          : const Color(0xFFF5F5F7)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (isDark
                              ? Colors.white.withOpacity(0.7)
                              : const Color(0xFF6A6A72)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHistoryFilterChips(bool isDark, LanguageProvider languageProvider) {
    final filters = ['completed', 'refused', 'cancelled'];
    final labelKeys = ['completed', 'refused', 'cancelled'];

    // Ensure 'completed' is selected by default if filter is empty or invalid
    final currentFilter =
        _selectedHistoryFilter.isEmpty ? 'completed' : _selectedHistoryFilter;

    return Row(
      children: List.generate(filters.length, (index) {
        final filter = filters[index];
        final label = _getLocalizedText(labelKeys[index], languageProvider);
        final isSelected = currentFilter == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedHistoryFilter = filter;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFF15E66)
                      : (isDark
                          ? const Color(0xFF1C1C20)
                          : const Color(0xFFF5F5F7)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (isDark
                              ? Colors.white.withOpacity(0.7)
                              : const Color(0xFF6A6A72)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBookingsList(List<BookingModel> bookings, String filter,
      bool isDark, LanguageProvider languageProvider) {
    // Filter bookings based on filter
    final now = DateTime.now();
    List<BookingModel> filteredBookings = [];

    if (filter == 'upcoming') {
      // Komend: future bookings (pending or confirmed)
      filteredBookings = bookings.where((b) {
        final isFuture = b.date.isAfter(now) ||
            (b.date.year == now.year &&
                b.date.month == now.month &&
                b.date.day == now.day);
        return isFuture && (b.status == 'pending' || b.status == 'confirmed');
      }).toList();

      // Apply status filter
      if (_selectedUpcomingFilter == 'pending') {
        filteredBookings =
            filteredBookings.where((b) => b.status == 'pending').toList();
        // Sort: Awaiting payment first (priority), then Waiting for MUA
        filteredBookings.sort((a, b) {
          if (a.isAwaitingPayment && !b.isAwaitingPayment) return -1;
          if (!a.isAwaitingPayment && b.isAwaitingPayment) return 1;
          return 0;
        });
      } else if (_selectedUpcomingFilter == 'confirmed') {
        filteredBookings =
            filteredBookings.where((b) => b.status == 'confirmed').toList();
      } else if (_selectedUpcomingFilter == 'all') {
        // Sort: Awaiting payment first, then others
        filteredBookings.sort((a, b) {
          if (a.isAwaitingPayment && !b.isAwaitingPayment) return -1;
          if (!a.isAwaitingPayment && b.isAwaitingPayment) return 1;
          return 0;
        });
      }
    } else if (filter == 'history') {
      // Geschiedenis: past bookings (completed, refused, cancelled, or past confirmed)
      filteredBookings = bookings.where((b) {
        final isPast = b.date.isBefore(now) &&
            !(b.date.year == now.year &&
                b.date.month == now.month &&
                b.date.day == now.day);
        return isPast ||
            b.status == 'completed' ||
            b.status == 'refused' ||
            b.status == 'cancelled';
      }).toList();

      // Apply status filter - default to 'completed' if not set
      final historyFilter =
          _selectedHistoryFilter.isEmpty ? 'completed' : _selectedHistoryFilter;

      if (historyFilter == 'completed') {
        filteredBookings =
            filteredBookings.where((b) => b.status == 'completed').toList();
      } else if (historyFilter == 'refused') {
        filteredBookings =
            filteredBookings.where((b) => b.status == 'refused').toList();
      } else if (historyFilter == 'cancelled') {
        filteredBookings =
            filteredBookings.where((b) => b.status == 'cancelled').toList();
      }
    }

    // Group by month
    final groupedBookings = _groupBookingsByMonth(filteredBookings);
    final sortedMonths = groupedBookings.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aDate = DateTime(int.parse(aParts[1]), int.parse(aParts[0]));
        final bDate = DateTime(int.parse(bParts[1]), int.parse(bParts[0]));
        // Sort months in descending order (most recent first)
        return bDate.compareTo(aDate);
      });

    if (filteredBookings.isEmpty) {
      return _buildEmptyState(isDark, languageProvider);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
    );
  }

  Widget _buildTabs(bool isDark, LanguageProvider languageProvider) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Komend Tab
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = 0;
                  _selectedUpcomingFilter = 'all';
                });
              },
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? (isDark ? const Color(0xFF2D2D2D) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedTab == 0
                      ? [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withOpacity(0.3)
                                : Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _getLocalizedText('upcoming', languageProvider),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          _selectedTab == 0 ? FontWeight.w600 : FontWeight.w500,
                      color: _selectedTab == 0
                          ? (isDark ? Colors.white : const Color(0xFF111015))
                          : (isDark
                              ? Colors.white.withOpacity(0.6)
                              : const Color(0xFF6A6A72)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Geschiedenis Tab
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = 1;
                  _selectedHistoryFilter = 'completed';
                });
              },
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? (isDark ? const Color(0xFF2D2D2D) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedTab == 1
                      ? [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withOpacity(0.3)
                                : Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _getLocalizedText('history', languageProvider),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          _selectedTab == 1 ? FontWeight.w600 : FontWeight.w500,
                      color: _selectedTab == 1
                          ? (isDark ? Colors.white : const Color(0xFF111015))
                          : (isDark
                              ? Colors.white.withOpacity(0.6)
                              : const Color(0xFF6A6A72)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSection(
      String monthYear, List<BookingModel> bookings, bool isDark) {
    return _MonthSection(
      monthYear: monthYear,
      bookings: bookings,
      isDark: isDark,
    );
  }

  Widget _buildBookingCard(BookingModel booking, bool isDark) {
    // Determine status color and label based on status and substatus
    Color statusColor;
    String statusLabel;
    Color statusChipColor;
    
    if (booking.status == 'confirmed') {
      statusColor = const Color(0xFF35C17E);
      statusLabel = 'CONFIRMED';
      statusChipColor = const Color(0xFF35C17E);
    } else if (booking.isAwaitingPayment) {
      statusColor = const Color(0xFFFF6B35); // Orange-red for awaiting payment
      statusLabel = 'AWAITING PAYMENT';
      statusChipColor = const Color(0xFFFF6B35);
    } else if (booking.isWaitingForMua) {
      statusColor = const Color(0xFFFF9F1C); // Orange for waiting for MUA
      statusLabel = 'WAITING FOR MUA';
      statusChipColor = const Color(0xFFFF9F1C);
    } else if (booking.status == 'pending') {
      // Default to waiting for MUA if no substatus is set
      statusColor = const Color(0xFFFF9F1C);
      statusLabel = 'WAITING FOR MUA';
      statusChipColor = const Color(0xFFFF9F1C);
    } else {
      statusColor = const Color(0xFFEB5757);
      statusLabel = booking.status.toUpperCase();
      statusChipColor = const Color(0xFFEB5757);
    }

    // Compact date format: "14 Dec"
    final day = booking.date.day.toString().padLeft(2, '0');
    final month = _getMonthName(booking.date.month).substring(0, 3);
    final formattedDate = '$day $month';
    final formattedTime = _formatTime(booking.time);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ClientBookingDetailScreen(booking: booking),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: booking.isAwaitingPayment
                    ? const Color(0xFFFF6B35).withOpacity(0.3)
                    : (isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFE8E8ED)),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Left: Date badge
                Container(
                  width: 50,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        day,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                      Text(
                        month,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Center: MUA info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        booking.muaName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? Colors.white : const Color(0xFF111015),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking.service,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? Colors.white.withOpacity(0.6)
                              : const Color(0xFF6A6A72),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_filled,
                            size: 11,
                            color: Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${formattedTime} · ${booking.timezone ?? 'CET'}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white.withOpacity(0.6)
                                  : const Color(0xFF6A6A72),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      _buildLocationItem(booking.location),
                    ],
                  ),
                ),
                // Right: Price and Status Chip
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '€${booking.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF111015),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Status chip - clean styling with color/outline for urgency
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusChipColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: statusChipColor.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusChipColor,
                          letterSpacing: 0.3,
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

  Widget _buildLocationItem(String location) {
    return GestureDetector(
      onTap: () async {
        // Open Google Maps with the location
        final encodedLocation = Uri.encodeComponent(location);
        final googleMapsUrl = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$encodedLocation',
        );

        if (await canLaunchUrl(googleMapsUrl)) {
          await launchUrl(
            googleMapsUrl,
            mode: LaunchMode.externalApplication,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 16,
            color: Color(0xFFF15E66),
          ),
          const SizedBox(width: 8),
          const Text(
            'Location',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF15E66),
                      decoration: TextDecoration.underline,
                      decorationColor: Color(0xFFF15E66),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDetails(BookingModel booking, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientBookingDetailScreen(booking: booking),
      ),
    );
  }
}

class _MonthSection extends StatefulWidget {
  final String monthYear;
  final List<BookingModel> bookings;
  final bool isDark;

  const _MonthSection({
    required this.monthYear,
    required this.bookings,
    required this.isDark,
  });

  @override
  State<_MonthSection> createState() => _MonthSectionState();
}

class _MonthSectionState extends State<_MonthSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? const Color(0xFF1C1C20).withOpacity(0.5)
                    : Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: widget.isDark
                      ? Colors.white.withOpacity(0.05)
                      : const Color(0xFFE8E8ED).withOpacity(0.5),
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: Color(0xFFF15E66),
                    size: 14,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.monthYear,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.8)
                          : const Color(0xFF4A4755),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFFF15E66).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${widget.bookings.length}',
                      style: TextStyle(
                        color: widget.isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF6A6A72),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: widget.isDark
                        ? Colors.white.withOpacity(0.4)
                        : const Color(0xFF8A8896),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          // Bookings List - Only show when expanded
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            ...widget.bookings
                .map((booking) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _buildBookingCard(booking, widget.isDark),
                    ))
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, bool isDark) {
    // Determine status color and label based on status and substatus
    Color statusColor;
    String statusLabel;
    
    if (booking.status == 'confirmed') {
      statusColor = const Color(0xFF35C17E);
      statusLabel = 'CONFIRMED';
    } else if (booking.status == 'completed') {
      statusColor = const Color(0xFF35C17E);
      statusLabel = 'COMPLETED';
    } else if (booking.isAwaitingPayment) {
      statusColor = const Color(0xFFFF6B35); // Orange-red for awaiting payment
      statusLabel = 'AWAITING PAYMENT';
    } else if (booking.isWaitingForMua) {
      statusColor = const Color(0xFFFF9F1C); // Orange for waiting for MUA
      statusLabel = 'WAITING FOR MUA';
    } else if (booking.status == 'pending') {
      // Default to waiting for MUA if no substatus is set
      statusColor = const Color(0xFFFF9F1C);
      statusLabel = 'WAITING FOR MUA';
    } else {
      statusColor = const Color(0xFFEB5757);
      statusLabel = booking.status.toUpperCase();
    }
    
    final formattedDate =
        '${_monthName(booking.date.month)} ${booking.date.day.toString().padLeft(2, '0')}';
    final formattedTime = _formatTime(booking.time);
    final locationLabel = booking.location;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ClientBookingDetailScreen(booking: booking),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151519) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: booking.isAwaitingPayment
                    ? const Color(0xFFFF6B35).withOpacity(0.3)
                    : (isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFE7E7ED)),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.muaName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF110F19),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.service,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white.withOpacity(0.6)
                                  : const Color(0xFF6A6676),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '€${booking.price.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color:
                                isDark ? Colors.white : const Color(0xFF110F19),
                          ),
                        ),
                        if (booking.status != 'completed' &&
                            booking.status != 'refused' &&
                            booking.status != 'cancelled') ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: statusColor.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                                letterSpacing: 0.2,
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
                    const Icon(
                      Icons.calendar_month,
                      size: 14,
                      color: Color(0xFFF15E66),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF4A4755),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.access_time_filled,
                      size: 14,
                      color: Color(0xFFF15E66),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${formattedTime} · ${booking.timezone ?? 'CET (UTC+1)'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF4A4755),
                      ),
                    ),
                    // Review button for completed bookings
                    if (booking.status == 'completed') ...[
                      const Spacer(),
                      GestureDetector(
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
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF35C17E).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF35C17E).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_outline_rounded,
                                color: Color(0xFF35C17E),
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Review',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF35C17E),
                                ),
                              ),
                            ],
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

  String _monthName(int month) {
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

  void _showBookingDetails(BookingModel booking, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientBookingDetailScreen(booking: booking),
      ),
    );
  }
}

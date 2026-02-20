import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/language_provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'mua_notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import '../../../shared/utils/date_formatter.dart';
import 'mua_chat_screen.dart';
import 'mua_business_screen.dart';
import 'booking_detail_screen.dart';
import 'mua_explore_screen.dart';
import 'premium_upgrade_screen.dart';

class MUADashboardScreen extends StatefulWidget {
  final bool showProfileLiveToast;
  final int? initialTabIndex;
  final String? initialStatusFilter;

  const MUADashboardScreen({
    super.key,
    this.showProfileLiveToast = false,
    this.initialTabIndex,
    this.initialStatusFilter,
  });

  @override
  State<MUADashboardScreen> createState() => _MUADashboardScreenState();
}

class _MUADashboardScreenState extends State<MUADashboardScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  int _selectedBookingTab = 0; // 0: Upcoming, 1: History
  String _selectedStatusFilter = 'all'; // all, pending, accepted, refused, cancelled (use lowercase keys internally)
  List<Map<String, String>> chatTemplates = [];
  String _selectedStatsPeriod = 'This Month';
  Map<String, bool> _blockedDays = {}; // Track blocked days by date string
  Map<String, List<Map<String, dynamic>>> _timeSlots = {}; // Track time slots by date string

  // Stats data based on period
  Map<String, Map<String, dynamic>> _statsData = {
    'This Week': {
      'profileViews': '892',
      'viewsChange': '+18%',
      'bookings': '8',
      'bookingsChange': '+12%',
      'revenue': '€520',
      'revenueChange': '+15%',
      'chartData': [3.0, 4.0, 2.0, 5.0, 3.0, 4.0, 6.0],
    },
    'This Month': {
      'profileViews': '3,080',
      'viewsChange': '+24%',
      'bookings': '32',
      'bookingsChange': '+18%',
      'revenue': '€2,150',
      'revenueChange': '+22%',
      'chartData': [2.0, 3.0, 4.0, 3.0, 5.0, 4.0, 6.0],
    },
    'Last 3 Months': {
      'profileViews': '8,420',
      'viewsChange': '+32%',
      'bookings': '89',
      'bookingsChange': '+28%',
      'revenue': '€5,890',
      'revenueChange': '+35%',
      'chartData': [3.0, 4.0, 5.0, 4.0, 6.0, 5.0, 7.0],
    },
    'This Year': {
      'profileViews': '28,540',
      'viewsChange': '+45%',
      'bookings': '312',
      'bookingsChange': '+40%',
      'revenue': '€21,200',
      'revenueChange': '+52%',
      'chartData': [2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],
    },
  };

  @override
  void initState() {
    super.initState();
    // Set initial tab and filter if provided
    if (widget.initialTabIndex != null) {
      _selectedIndex = widget.initialTabIndex!;
    }
    if (widget.initialStatusFilter != null) {
      _selectedStatusFilter = widget.initialStatusFilter!;
    }
    if (widget.initialTabIndex == 1 && widget.initialStatusFilter == 'pending') {
      _selectedBookingTab = 0; // Set to "Komend" tab for pending requests
    }
    // Show success toast if coming from onboarding
    if (widget.showProfileLiveToast) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showProfileLiveToast();
      });
    }
  }

  void _showProfileLiveToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Builder(
                builder: (context) => Text(
                  _getLocalizedText('profile_live', Provider.of<LanguageProvider>(context)),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showStatsPeriodPicker(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _getLocalizedText('select_period', Provider.of<LanguageProvider>(context)),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            ...[
                  _getLocalizedText('this_week', Provider.of<LanguageProvider>(context)),
                  _getLocalizedText('this_month', Provider.of<LanguageProvider>(context)),
                  _getLocalizedText('last_3_months', Provider.of<LanguageProvider>(context)),
                  _getLocalizedText('this_year', Provider.of<LanguageProvider>(context)),
                ].map((period) {
                  // Map localized period back to English key for _selectedStatsPeriod
                  final periodKey = period == _getLocalizedText('this_week', Provider.of<LanguageProvider>(context)) ? 'This Week' :
                                   period == _getLocalizedText('this_month', Provider.of<LanguageProvider>(context)) ? 'This Month' :
                                   period == _getLocalizedText('last_3_months', Provider.of<LanguageProvider>(context)) ? 'Last 3 Months' :
                                   'This Year';
                  return ListTile(
                      leading: Icon(
                        _selectedStatsPeriod == periodKey
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: _selectedStatsPeriod == periodKey
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.grey[600] : Colors.grey[400]),
                      ),
                      title: Text(
                        period,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: _selectedStatsPeriod == periodKey
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedStatsPeriod = periodKey;
                        });
                        Navigator.pop(context);
                      },
                    );
                }).toList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _bookings {
    final now = DateTime.now();
    return [
      // Komend - Pending (future dates)
      {
        'id': '1',
        'clientName': 'Jessica Chen',
        'service': 'Bridal Makeup',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 5))),
        'time': '11:00',
        'timezone': 'CET',
        'status': 'Pending',
        'urgency': 'Urgent',
        'price': '€350',
        'location': 'Damrak 1, 1012 LG Amsterdam, Netherlands',
        'isOnLocation': true,
      },
      {
        'id': '2',
        'clientName': 'Michael Smith',
        'service': 'Natural Look',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 7))),
        'time': '09:00',
        'timezone': 'CET',
        'status': 'Pending',
        'urgency': 'Semi-urgent',
        'price': '€200',
        'location': 'Coolsingel 40, 3011 AD Rotterdam, Netherlands',
        'isOnLocation': true,
      },
      {
        'id': '3',
        'clientName': 'Laura Kim',
        'service': 'Evening Glam',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 10))),
        'time': '14:00',
        'timezone': 'CET',
        'status': 'Pending',
        'urgency': 'Standard',
        'price': '€450',
        'location': 'Spui 70, 2511 BT Den Haag, Netherlands',
        'isOnLocation': false,
      },
      {
        'id': '12',
        'clientName': 'Anna van der Berg',
        'service': 'Bridal Makeup',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 8))),
        'time': '11:30',
        'timezone': 'CET',
        'status': 'Pending',
        'urgency': 'Standard',
        'price': '€380',
        'location': 'Kalverstraat 123, 1012 PA Amsterdam, Nederland',
        'isOnLocation': false,
        'salonName': 'Beauty Studio Amsterdam',
        'salonAddress': 'Kalverstraat 123, 1012 PA Amsterdam, Nederland',
      },
      {
        'id': '13',
        'clientName': 'Emma de Vries',
        'service': 'Natural Look',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 9))),
        'time': '15:00',
        'timezone': 'CET',
        'status': 'Pending',
        'urgency': 'Standard',
        'price': '€180',
        'location': '',
        'isOnLocation': false,
        'salonName': 'Glamour Studio',
      },
      {
        'id': '14',
        'clientName': 'Sophie Bakker',
        'service': 'Evening Glam',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 11))),
        'time': '16:30',
        'timezone': 'CET',
        'status': 'Accepted',
        'urgency': 'Semi-urgent',
        'price': '€320',
        'location': '',
        'isOnLocation': false,
        'salonName': 'Beauty Lounge',
      },
      {
        'id': '15',
        'clientName': 'Lisa Jansen',
        'service': 'Photoshoot Makeup',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 14))),
        'time': '10:00',
        'timezone': 'CET',
        'status': 'Accepted',
        'urgency': 'Standard',
        'price': '€280',
        'location': '',
        'isOnLocation': false,
        'salonName': 'Makeup Studio Pro',
      },
      {
        'id': '16',
        'clientName': 'Maya van Dijk',
        'service': 'Soft Glam',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 16))),
        'time': '13:30',
        'timezone': 'CET',
        'status': 'Confirmed',
        'urgency': 'Standard',
        'price': '€240',
        'location': '',
        'isOnLocation': false,
        'salonName': 'Elite Beauty',
      },
      // Komend - Accepted (future dates)
      {
        'id': '4',
        'clientName': 'James Lee',
        'service': 'Photoshoot',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 12))),
        'time': '16:00',
        'timezone': 'CET',
        'status': 'Accepted',
        'urgency': 'Semi-urgent',
        'price': '€300',
        'location': 'Oudegracht 123, 3511 AE Utrecht, Netherlands',
        'isOnLocation': true,
      },
      {
        'id': '5',
        'clientName': 'Emma Watson',
        'service': 'Soft Glam',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 15))),
        'time': '13:00',
        'timezone': 'CET',
        'status': 'Accepted',
        'urgency': 'Urgent',
        'price': '€500',
        'location': 'Stratumsedijk 25, 5611 ND Eindhoven, Netherlands',
        'isOnLocation': false,
      },
      {
        'id': '11',
        'clientName': 'Sophie Turner',
        'service': 'Bridal Makeup',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 20))),
        'time': '09:00',
        'timezone': 'CET',
        'status': 'Confirmed',
        'urgency': 'Standard',
        'price': '€650',
        'location': 'Keizersgracht 123, 1015 CJ Amsterdam, Netherlands',
        'isOnLocation': true,
        'depositPaid': true,
      },
      {
        'id': '10',
        'clientName': 'Sarah Johnson',
        'service': 'Bridal Makeup',
        'date': DateFormatter.formatDate(now.add(const Duration(days: 18))),
        'time': '10:00',
        'timezone': 'CET',
        'status': 'Confirmed',
        'urgency': 'Standard',
        'price': '€600',
        'location': 'Leidsestraat 90, 1017 PD Amsterdam, Netherlands',
        'isOnLocation': true,
      },
      // Geschiedenis - Completed (past dates)
      {
        'id': '6',
        'clientName': 'Ryan Torres',
        'service': 'Event Makeup',
        'date': now
            .subtract(const Duration(days: 5))
            .toIso8601String()
            .split('T')[0],
        'time': '15:30',
        'timezone': 'CET',
        'status': 'Completed',
        'urgency': 'Standard',
        'price': '€250',
        'location': 'Kalverstraat 92, 1012 PH Amsterdam, Netherlands',
        'isOnLocation': true,
      },
      {
        'id': '7',
        'clientName': 'Sophie Anderson',
        'service': 'Bridal Package',
        'date': now
            .subtract(const Duration(days: 12))
            .toIso8601String()
            .split('T')[0],
        'time': '10:00',
        'timezone': 'CET',
        'status': 'Completed',
        'urgency': 'Standard',
        'price': '€400',
        'location': 'Lijnbaan 75, 3012 EB Rotterdam, Netherlands',
        'isOnLocation': true,
      },
      // Geschiedenis - Refused (past dates)
      {
        'id': '8',
        'clientName': 'Maria Garcia',
        'service': 'Full Beat',
        'date': now
            .subtract(const Duration(days: 20))
            .toIso8601String()
            .split('T')[0],
        'time': '12:00',
        'timezone': 'CET',
        'status': 'Refused',
        'urgency': 'Standard',
        'price': '€180',
        'location': 'Grote Marktstraat 15, 2511 BJ Den Haag, Netherlands',
        'isOnLocation': false,
      },
      // Geschiedenis - Cancelled (past dates)
      {
        'id': '9',
        'clientName': 'Lisa Brown',
        'service': 'Natural Glam',
        'date': now
            .subtract(const Duration(days: 30))
            .toIso8601String()
            .split('T')[0],
        'time': '14:00',
        'timezone': 'CET',
        'status': 'Cancelled',
        'urgency': 'Standard',
        'price': '€220',
        'location': 'Vredenburg 40, 3511 BD Utrecht, Netherlands',
        'isOnLocation': true,
      },
    ];
  }

  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'home':
        switch (lang) {
          case 'nl':
            return 'Home';
          case 'de':
            return 'Startseite';
          case 'fr':
            return 'Accueil';
          case 'es':
            return 'Inicio';
          default:
            return 'Home';
        }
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
      case 'agenda':
        switch (lang) {
          case 'nl':
            return 'Agenda';
          case 'de':
            return 'Terminkalender';
          case 'fr':
            return 'Agenda';
          case 'es':
            return 'Agenda';
          default:
            return 'Agenda';
        }
      case 'statistics':
        switch (lang) {
          case 'nl':
            return 'Statistieken';
          case 'de':
            return 'Statistiken';
          case 'fr':
            return 'Statistiques';
          case 'es':
            return 'Estadísticas';
          default:
            return 'Statistics';
        }
      case 'business':
        switch (lang) {
          case 'nl':
            return 'Bedrijf';
          case 'de':
            return 'Unternehmen';
          case 'fr':
            return 'Entreprise';
          case 'es':
            return 'Empresa';
          default:
            return 'Company';
        }
      case 'ready_for_today':
        switch (lang) {
          case 'nl':
            return 'Klaar voor vandaag?';
          case 'de':
            return 'Bereit für heute?';
          case 'fr':
            return 'Prêt pour aujourd\'hui?';
          case 'es':
            return '¿Listo para hoy?';
          default:
            return 'Ready for today?';
        }
      case 'hi':
        switch (lang) {
          case 'nl':
            return 'Hoi';
          case 'de':
            return 'Hallo';
          case 'fr':
            return 'Salut';
          case 'es':
            return 'Hola';
          default:
            return 'Hi';
        }
      case 'today':
        switch (lang) {
          case 'nl':
            return 'Vandaag';
          case 'de':
            return 'Heute';
          case 'fr':
            return 'Aujourd\'hui';
          case 'es':
            return 'Hoy';
          default:
            return 'Today';
        }
      case 'you_have':
        switch (lang) {
          case 'nl':
            return 'Je hebt';
          case 'de':
            return 'Sie haben';
          case 'fr':
            return 'Vous avez';
          case 'es':
            return 'Tienes';
          default:
            return 'You have';
        }
      case 'new_requests':
        switch (lang) {
          case 'nl':
            return 'nieuwe aanvragen';
          case 'de':
            return 'neue Anfragen';
          case 'fr':
            return 'nouvelles demandes';
          case 'es':
            return 'nuevas solicitudes';
          default:
            return 'new requests';
        }
      case 'go_to_bookings':
        switch (lang) {
          case 'nl':
            return 'Ga naar Boekingen';
          case 'de':
            return 'Zu Buchungen';
          case 'fr':
            return 'Aller aux réservations';
          case 'es':
            return 'Ir a reservas';
          default:
            return 'Go to Bookings';
        }
      case 'your_schedule':
        switch (lang) {
          case 'nl':
            return 'Je Agenda';
          case 'de':
            return 'Ihr Terminkalender';
          case 'fr':
            return 'Votre agenda';
          case 'es':
            return 'Tu agenda';
          default:
            return 'Your Schedule';
        }
      case 'no_appointments_today':
        switch (lang) {
          case 'nl':
            return 'Geen afspraken vandaag';
          case 'de':
            return 'Keine Termine heute';
          case 'fr':
            return 'Aucun rendez-vous aujourd\'hui';
          case 'es':
            return 'No hay citas hoy';
          default:
            return 'No appointments today';
        }
      case 'schedule_is_clear':
        switch (lang) {
          case 'nl':
            return 'Je agenda is leeg';
          case 'de':
            return 'Ihr Terminkalender ist leer';
          case 'fr':
            return 'Votre agenda est vide';
          case 'es':
            return 'Tu agenda está vacía';
          default:
            return 'Your schedule is clear';
        }
      case 'open_agenda':
        switch (lang) {
          case 'nl':
            return 'Open Agenda';
          case 'de':
            return 'Agenda öffnen';
          case 'fr':
            return 'Ouvrir l\'agenda';
          case 'es':
            return 'Abrir agenda';
          default:
            return 'Open Agenda';
        }
      case 'income_this_week':
        switch (lang) {
          case 'nl':
            return 'Inkomsten Deze Week';
          case 'de':
            return 'Einkommen Diese Woche';
          case 'fr':
            return 'Revenus Cette Semaine';
          case 'es':
            return 'Ingresos Esta Semana';
          default:
            return 'Income This Week';
        }
      case 'two':
        switch (lang) {
          case 'nl':
            return 'twee';
          case 'de':
            return 'zwei';
          case 'fr':
            return 'deux';
          case 'es':
            return 'dos';
          default:
            return 'two';
        }
      case 'select_period':
        switch (lang) {
          case 'nl':
            return 'Selecteer Periode';
          case 'de':
            return 'Zeitraum auswählen';
          case 'fr':
            return 'Sélectionner la période';
          case 'es':
            return 'Seleccionar período';
          default:
            return 'Select Period';
        }
      case 'this_week':
        switch (lang) {
          case 'nl':
            return 'Deze Week';
          case 'de':
            return 'Diese Woche';
          case 'fr':
            return 'Cette Semaine';
          case 'es':
            return 'Esta Semana';
          default:
            return 'This Week';
        }
      case 'this_month':
        switch (lang) {
          case 'nl':
            return 'Deze Maand';
          case 'de':
            return 'Diesen Monat';
          case 'fr':
            return 'Ce Mois';
          case 'es':
            return 'Este Mes';
          default:
            return 'This Month';
        }
      case 'last_3_months':
        switch (lang) {
          case 'nl':
            return 'Laatste 3 Maanden';
          case 'de':
            return 'Letzte 3 Monate';
          case 'fr':
            return '3 Derniers Mois';
          case 'es':
            return 'Últimos 3 Meses';
          default:
            return 'Last 3 Months';
        }
      case 'this_year':
        switch (lang) {
          case 'nl':
            return 'Dit Jaar';
          case 'de':
            return 'Dieses Jahr';
          case 'fr':
            return 'Cette Année';
          case 'es':
            return 'Este Año';
          default:
            return 'This Year';
        }
      case 'total_earnings':
        switch (lang) {
          case 'nl':
            return 'Totale Inkomsten';
          case 'de':
            return 'Gesamteinnahmen';
          case 'fr':
            return 'Revenus Totaux';
          case 'es':
            return 'Ingresos Totales';
          default:
            return 'Total Earnings';
        }
      case 'accepted_bookings':
        switch (lang) {
          case 'nl':
            return 'geaccepteerde boekingen';
          case 'de':
            return 'angenommene Buchungen';
          case 'fr':
            return 'réservations acceptées';
          case 'es':
            return 'reservas aceptadas';
          default:
            return 'accepted bookings';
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
      case 'total':
        switch (lang) {
          case 'nl':
            return 'Totaal';
          case 'de':
            return 'Gesamt';
          case 'fr':
            return 'Total';
          case 'es':
            return 'Total';
          default:
            return 'Total';
        }
      case 'avg_rating':
        switch (lang) {
          case 'nl':
            return 'Gem. Beoordeling';
          case 'de':
            return 'Durchschn. Bewertung';
          case 'fr':
            return 'Note Moyenne';
          case 'es':
            return 'Calificación Promedio';
          default:
            return 'Avg Rating';
        }
      case 'conversion':
        switch (lang) {
          case 'nl':
            return 'Conversie';
          case 'de':
            return 'Konversion';
          case 'fr':
            return 'Conversion';
          case 'es':
            return 'Conversión';
          default:
            return 'Conversion';
        }
      case 'revenue_trend':
        switch (lang) {
          case 'nl':
            return 'Inkomsten Trend';
          case 'de':
            return 'Umsatztrend';
          case 'fr':
            return 'Tendance des Revenus';
          case 'es':
            return 'Tendencia de Ingresos';
          default:
            return 'Revenue Trend';
        }
      case 'profile_live':
        switch (lang) {
          case 'nl':
            return 'Je profiel is live! 🎉';
          case 'de':
            return 'Ihr Profil ist live! 🎉';
          case 'fr':
            return 'Votre profil est en ligne! 🎉';
          case 'es':
            return '¡Tu perfil está en vivo! 🎉';
          default:
            return 'Your profile is live! 🎉';
        }
      case 'reschedule':
        switch (lang) {
          case 'nl':
            return 'Verplaatsen';
          case 'de':
            return 'Verschieben';
          case 'fr':
            return 'Reporter';
          case 'es':
            return 'Reprogramar';
          default:
            return 'Reschedule';
        }
      case 'reschedule_booking':
        switch (lang) {
          case 'nl':
            return 'Boeking Verplaatsen';
          case 'de':
            return 'Buchung Verschieben';
          case 'fr':
            return 'Reporter la Réservation';
          case 'es':
            return 'Reprogramar Reserva';
          default:
            return 'Reschedule Booking';
        }
      case 'business_hours':
        switch (lang) {
          case 'nl':
            return 'Openingstijden';
          case 'de':
            return 'Geschäftszeiten';
          case 'fr':
            return 'Heures d\'Ouverture';
          case 'es':
            return 'Horario Comercial';
          default:
            return 'Business Hours';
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
            return 'En attente';
          case 'es':
            return 'Pendiente';
          default:
            return 'Pending';
        }
      case 'accepted':
        switch (lang) {
          case 'nl':
            return 'Geaccepteerd';
          case 'de':
            return 'Angenommen';
          case 'fr':
            return 'Accepté';
          case 'es':
            return 'Aceptado';
          default:
            return 'Accepted';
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
      case 'no_bookings_found':
        switch (lang) {
          case 'nl':
            return 'Geen boekingen gevonden';
          case 'de':
            return 'Keine Buchungen gefunden';
          case 'fr':
            return 'Aucune réservation trouvée';
          case 'es':
            return 'No se encontraron reservas';
          default:
            return 'No bookings found';
        }
      case 'bookings_will_appear':
        switch (lang) {
          case 'nl':
            return 'Je boekingen verschijnen hier';
          case 'de':
            return 'Deine Buchungen erscheinen hier';
          case 'fr':
            return 'Tes réservations apparaîtront ici';
          case 'es':
            return 'Tus reservas aparecerán aquí';
          default:
            return 'Your bookings will appear here';
        }
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121212) : Colors.white,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Modern Header
              _buildModernHeader(context, authProvider, isDark),

              // Main Content
              Expanded(
                child: _buildBody(isDark),
              ),

              // Bottom Navigation
              _buildBottomNav(isDark),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildModernHeader(
      BuildContext context, AuthProvider authProvider, bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final titles = [
      _getLocalizedText('home', languageProvider),
      _getLocalizedText('bookings', languageProvider),
      _getLocalizedText('agenda', languageProvider),
      _getLocalizedText('statistics', languageProvider),
      _getLocalizedText('business', languageProvider),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey.withOpacity(0.2),
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // App Icon with "M" - Clickable (only show on Home)
              if (_selectedIndex == 0)
                GestureDetector(
                  onTap: () {
                    // Navigate to home tab if not already there
                    if (_selectedIndex != 0) {
                      setState(() {
                        _selectedIndex = 0;
                      });
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF15E66),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'M',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

              if (_selectedIndex == 0) const SizedBox(width: 12),

              // Title with subtitle for Home tab
              Expanded(
                child: _selectedIndex == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            authProvider.userName.isNotEmpty
                                ? '${_getLocalizedText('hi', Provider.of<LanguageProvider>(context))}, ${authProvider.userName}!'
                                : '${_getLocalizedText('hi', Provider.of<LanguageProvider>(context))}!',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getLocalizedText('ready_for_today', Provider.of<LanguageProvider>(context)),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.normal,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      )
                    : Text(
                        titles[_selectedIndex],
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.3,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
              ),

              // Chat Icon with badge
              GestureDetector(
                onTap: () {
                  // Navigate to MUA chat screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MuaChatScreen(),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.chat_outlined,
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
                        size: 20,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 6,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF15E66),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '3',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Notification Bell with badge
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MuaNotificationsScreen(),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.notifications_outlined,
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
                        size: 19,
                      ),
                    ),
                    Positioned(
                      top: 3,
                      right: 5,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF15E66),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '2',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Settings Icon
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          // Divider line
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 0.5,
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey.withOpacity(0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeSection(isDark);
      case 1:
        return _buildBookingsSection(isDark);
      case 2:
        return _buildAgendaSection(isDark);
      case 3:
        return _buildStatisticsSection(isDark);
      case 4:
        return const MuaBusinessScreen();
      default:
        return _buildHomeSection(isDark);
    }
  }

  Widget _buildHomeSection(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Today Section - New Requests
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _getLocalizedText('today', languageProvider),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // New Requests Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(16),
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
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: Color(0xFFF15E66),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getLocalizedText('you_have', languageProvider)} ${_getLocalizedText('two', languageProvider)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.grey[300] : Colors.grey[700],
                          ),
                        ),
                        Text(
                          _getLocalizedText('new_requests', languageProvider),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedIndex = 1;
                        _selectedBookingTab = 0; // Set to "Komend" tab
                        _selectedStatusFilter = 'pending'; // Set to pending filter
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _getLocalizedText('go_to_bookings', languageProvider),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Your Schedule Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _getLocalizedText('your_schedule', languageProvider),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Schedule Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(16),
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
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getLocalizedText('no_appointments_today', languageProvider),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getLocalizedText('schedule_is_clear', languageProvider),
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedIndex = 2);
                    },
                    child: Text(
                      _getLocalizedText('open_agenda', languageProvider),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Income This Week Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _getLocalizedText('income_this_week', languageProvider),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Income Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(16),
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
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.trending_up,
                      color: Color(0xFF34C759),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '€1,250',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'from 5 bookings',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedIndex = 3);
                    },
                    child: const Text(
                      'View Stats',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Explore the MUA Community Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MuaExploreScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(16),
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
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF15E66).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.palette_outlined,
                        color: Color(0xFFF15E66),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore the MUA Community',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : Colors.black87,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Trending looks • Top rated • Most booked',
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCommunityStatItem({
    required String emoji,
    required String label,
    required bool isDark,
  }) {
    return Column(
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildTrendingThumbnail({
    required String imagePath,
    required bool isDark,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFF15E66).withOpacity(0.3),
                    const Color(0xFFE55A5A).withOpacity(0.3),
                  ],
                ),
              ),
              child: const Icon(
                Icons.image_outlined,
                size: 20,
                color: Color(0xFFF15E66),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C20) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: const Color(0xFFF15E66),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Main Dropdown: Komend and Geschiedenis
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: _buildBookingDropdown(isDark),
        ),
        // 2. Status Filter Chips (Below dropdown)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: _selectedBookingTab == 0
              ? _buildUpcomingFilterChips(isDark)
              : _buildHistoryFilterChips(isDark),
        ),
        // 3. Bookings List (Below filter chips)
        Expanded(
          child: _buildBookingsList(isDark),
        ),
      ],
    );
  }

  Widget _buildBookingDropdown(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final options = [
      _getLocalizedText('upcoming', languageProvider),
      _getLocalizedText('history', languageProvider),
    ];
    final selectedOption = options[_selectedBookingTab];

    return Container(
      height: 58, // Reduced height for lighter feel
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : const Color(0xFFFAFAFA), // Dark background in dark mode
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.black.withOpacity(0.3), // Dark border in dark mode
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedOption,
          isExpanded: true,
          icon: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(Icons.keyboard_arrow_down,
                color: isDark ? Colors.grey[300] : const Color(0xFF2A2A2A), // Light icon in dark mode
                size: 20),
          ),
          style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF2A2A2A), // White text in dark mode
              fontSize: 16,
              fontWeight: FontWeight.w500),
          dropdownColor: isDark ? const Color(0xFF1C1C20) : Colors.white, // Dark dropdown in dark mode
          items: options.map((String option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87, // White text in dark mode
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              final index = options.indexOf(newValue);
              setState(() {
                _selectedBookingTab = index;
                // Set filter to completed when switching to History tab
                _selectedStatusFilter = index == 1 ? 'completed' : 'all';
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildUpcomingFilterChips(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final filters = ['all', 'pending', 'accepted'];
    final labelKeys = ['all', 'pending', 'accepted'];

    return Row(
      children: List.generate(filters.length, (index) {
        final filter = filters[index];
        final label = _getLocalizedText(labelKeys[index], languageProvider);
        final isSelected = _selectedStatusFilter.toLowerCase() == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedStatusFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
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

  Widget _buildHistoryFilterChips(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final filters = ['completed', 'refused', 'cancelled'];
    final labelKeys = ['completed', 'refused', 'cancelled'];

    return Row(
      children: List.generate(filters.length, (index) {
        final filter = filters[index];
        final label = _getLocalizedText(labelKeys[index], languageProvider);
        final isSelected = _selectedStatusFilter.toLowerCase() == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedStatusFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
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

  List<Map<String, dynamic>> _getFilteredBookings() {
    // Filter by tab (Komend vs Geschiedenis)
    final now = DateTime.now();
    final tabFiltered = _bookings.where((booking) {
      final bookingDate = DateFormatter.parseDate(booking['date']) ?? DateTime.now();
      if (_selectedBookingTab == 0) {
        // Komend: future dates
        return bookingDate.isAfter(now) || bookingDate.isAtSameMomentAs(now);
      } else {
        // Geschiedenis: past dates
        return bookingDate.isBefore(now);
      }
    }).toList();

    // Filter by status
    final statusFilter = _selectedStatusFilter.toLowerCase();
    if (statusFilter == 'all') {
      // Show all bookings
      return tabFiltered;
    }

    return tabFiltered.where((booking) {
      // Map status names
      final status = (booking['status'] as String).toLowerCase();
      if (statusFilter == 'pending') {
        return status == 'pending';
      } else if (statusFilter == 'accepted') {
        // Show both accepted and confirmed bookings in Accepted tab
        return status == 'accepted' || status == 'confirmed';
      } else if (statusFilter == 'refused') {
        return status == 'refused';
      } else if (statusFilter == 'cancelled') {
        return status == 'cancelled';
      } else if (statusFilter == 'completed') {
        return status == 'completed';
      }
      return false;
    }).toList();
  }

  Widget _buildBookingsList(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final filteredBookings = _getFilteredBookings();

    if (filteredBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _getLocalizedText('no_bookings_found', languageProvider),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      );
    }

    // Group bookings by month
    final Map<String, List<Map<String, dynamic>>> groupedBookings = {};
    for (var booking in filteredBookings) {
      final date = DateFormatter.parseDate(booking['date']) ?? DateTime.now();
      final monthKey = '${date.month}/${date.year}';
      if (!groupedBookings.containsKey(monthKey)) {
        groupedBookings[monthKey] = [];
      }
      groupedBookings[monthKey]!.add(booking);
    }

    // Sort months (most recent first)
    final sortedMonths = groupedBookings.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aDate = DateTime(int.parse(aParts[1]), int.parse(aParts[0]));
        final bDate = DateTime(int.parse(bParts[1]), int.parse(bParts[0]));
        return bDate.compareTo(aDate);
      });

    if (filteredBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 60,
              color: isDark ? Colors.grey[400] : Colors.grey[500],
            ),
            const SizedBox(height: 24),
            Text(
              _getLocalizedText('no_bookings_found', Provider.of<LanguageProvider>(context)),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getLocalizedText('bookings_will_appear', Provider.of<LanguageProvider>(context)),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      itemCount: sortedMonths.length,
      itemBuilder: (context, index) {
        final monthKey = sortedMonths[index];
        final monthBookings = groupedBookings[monthKey]!;
        final firstBooking = monthBookings.first;
        final date = DateFormatter.parseDate(firstBooking['date']) ?? DateTime.now();
        final monthName = _getMonthNameForBooking(date.month);
        final year = date.year;

        // Sort bookings within month (most recent first)
        monthBookings.sort((a, b) {
          final dateA = DateFormatter.parseDate(a['date']) ?? DateTime.now();
          final dateB = DateFormatter.parseDate(b['date']) ?? DateTime.now();
          return dateB.compareTo(dateA);
        });

        return _buildMonthSection('$monthName $year', monthBookings, isDark);
      },
    );
  }

  String _getMonthNameForBooking(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maart',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Augustus',
      'September',
      'Oktober',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  Widget _buildMonthSection(
      String monthYear, List<Map<String, dynamic>> bookings, bool isDark) {
    return _MonthSection(
      monthYear: monthYear,
      bookings: bookings,
      isDark: isDark,
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCategory(
      String title,
      List<Map<String, dynamic>> bookings,
      Color color,
      IconData icon,
      bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: TextStyle(
                  color: const Color(0xFFF15E66),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...bookings.map((booking) => _buildPremiumBookingCard(booking, isDark)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPremiumBookingCard(Map<String, dynamic> booking, bool isDark) {
    final status = booking['status'] as String;
    final dateStr = booking['date'];
    final date = DateFormatter.parseDate(dateStr) ?? DateTime.now();
    
    // Check if deposit is paid - if so, treat accepted as confirmed
    final isDepositPaid = booking['depositPaid'] == true;
    final effectiveStatus = isDepositPaid && status.toLowerCase() == 'accepted' 
        ? 'confirmed' 
        : status.toLowerCase();

    // Status color for date badge
    Color statusColor;
    if (effectiveStatus == 'confirmed') {
      statusColor = const Color(0xFF5DADE2); // Blue color for confirmed
    } else if (status == 'Accepted') {
      statusColor = const Color(0xFF35C17E);
    } else if (status == 'Confirmed') {
      statusColor = const Color(0xFF5DADE2); // Blue color for confirmed
    } else if (status == 'Pending') {
      statusColor = const Color(0xFFFF9F1C);
    } else {
      statusColor = const Color(0xFFEB5757);
    }

    // Compact date format: "14 Dec"
    final day = date.day.toString().padLeft(2, '0');
    final monthNames = [
      'Jan',
      'Feb',
      'Mrt',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Okt',
      'Nov',
      'Dec'
    ];
    final month = monthNames[date.month - 1];
    final formattedDate = '$day $month';
    final formattedTime = _formatTimeForBooking(booking['time']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showBookingDetails(booking, isDark),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: effectiveStatus == 'confirmed'
                    ? const Color(0xFF5DADE2).withOpacity(0.4)
                    : (isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFE8E8ED)),
                width: effectiveStatus == 'confirmed' ? 1.5 : 1,
              ),
              boxShadow: effectiveStatus == 'confirmed'
                  ? [
                      BoxShadow(
                        color: const Color(0xFF5DADE2).withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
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
                // Center: Client info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              booking['clientName'] ?? 'Unknown',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : const Color(0xFF111015),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking['service'] ?? 'Service',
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
                            formattedTime,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white.withOpacity(0.6)
                                  : const Color(0xFF6A6A72),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.location_on_outlined,
                            size: 11,
                            color: isDark
                                ? Colors.white.withOpacity(0.5)
                                : const Color(0xFF9A9AA0),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              booking['location'] ?? 'Location',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.white.withOpacity(0.6)
                                    : const Color(0xFF6A6A72),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Show deposit status for accepted bookings (awaiting payment)
                      // Only show if status is accepted AND deposit is NOT paid
                      if (status.toLowerCase() == 'accepted' && !isDepositPaid) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 12,
                                color: Colors.orange[700],
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Awaiting payment',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Right: Price and chevron
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      booking['price'] ?? '€0',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF111015),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: isDark
                          ? Colors.white.withOpacity(0.3)
                          : const Color(0xFF9A9AA0),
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

  String _formatTimeForBooking(String time) {
    try {
      final parts = time.split(':');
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

  void _showBookingDetails(Map<String, dynamic> booking, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingDetailScreen(
          booking: booking,
          chatTemplates: chatTemplates,
        ),
      ),
    );
    return;
  }

  void _showBookingDetailsOld(Map<String, dynamic> booking, bool isDark) {
    final clientName = booking['clientName'] as String? ?? '';
    final clientInitial =
        clientName.isNotEmpty ? clientName[0].toUpperCase() : '?';
    final service = booking['service'] as String? ?? 'Service';
    final status = booking['status'] as String? ?? 'Booked';
    final price = booking['price'] as String? ?? '€0.00';
    final location = booking['location'] as String? ?? 'N/A';
    final phoneNumber = '+31 6 12345678';
    final clientEmail = 'client@example.com';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.95,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header with Client Info
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFF15E66),
                              Color(0xFFE55A5A),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF15E66).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            clientInitial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clientName.isNotEmpty
                                  ? clientName
                                  : 'Unknown Client',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1A202C),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              service,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF15E66).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFF15E66),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFF15E66),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Booking Information
                    _buildDetailSection(
                      title: 'Booking Information',
                      isDark: isDark,
                      items: [
                        _buildDetailItemWithValue(
                          icon: Icons.calendar_today,
                          label: 'Date',
                          value: booking['date'] as String? ?? 'N/A',
                          isDark: isDark,
                        ),
                        _buildDetailItemWithValue(
                          icon: Icons.access_time,
                          label: 'Time',
                          value: booking['time'] as String? ?? 'N/A',
                          isDark: isDark,
                        ),
                        _buildDetailItemWithValue(
                          icon: Icons.schedule,
                          label: 'Duration',
                          value: '30 minutes',
                          isDark: isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Service Details with Price
                    _buildDetailSection(
                      title: 'Service Details',
                      isDark: isDark,
                      items: [
                        _buildDetailItemWithValue(
                          icon: Icons.face,
                          label: 'Service',
                          value: service,
                          isDark: isDark,
                        ),
                        _buildDetailItemWithValue(
                          icon: Icons.location_on,
                          label: 'Location',
                          value: location,
                          isDark: isDark,
                        ),
                        _buildDetailItemWithValue(
                          icon: Icons.euro,
                          label: 'Price',
                          value: price,
                          isDark: isDark,
                          isHighlight: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Contact Information - Compact Layout
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: _buildCompactContactButton(
                              icon: Icons.chat_bubble_outline,
                              label: 'Chat',
                              backgroundColor: const Color(0xFF4A90E2),
                              isDark: isDark,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Opening chat with $clientName...'),
                                    backgroundColor: const Color(0xFF4A90E2),
                                    behavior: SnackBarBehavior.floating,
                                    duration:
                                        const Duration(milliseconds: 1200),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildCompactContactButton(
                              icon: Icons.phone,
                              label: 'Call',
                              backgroundColor: const Color(0xFF34C759),
                              isDark: isDark,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Calling $clientName on $phoneNumber...'),
                                    backgroundColor: const Color(0xFF34C759),
                                    behavior: SnackBarBehavior.floating,
                                    duration:
                                        const Duration(milliseconds: 1200),
                                  ),
                                );
                              },
                            ),
                          ),
                          if (location != 'N/A') ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildCompactContactButton(
                                icon: Icons.location_on_outlined,
                                label: 'Map',
                                backgroundColor: const Color(0xFFFF9500),
                                isDark: isDark,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('Opening maps for $location...'),
                                      backgroundColor: const Color(0xFFFF9500),
                                      behavior: SnackBarBehavior.floating,
                                      duration:
                                          const Duration(milliseconds: 1200),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons - Direct to buttons without extra spacing
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF15E66),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showRescheduleFlow(isDark, clientName);
                      },
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        _getLocalizedText('reschedule', Provider.of<LanguageProvider>(context)),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF15E66),
                        side: const BorderSide(
                          color: Color(0xFFF15E66),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRescheduleFlow(bool isDark, String clientName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          _getLocalizedText('reschedule_booking', Provider.of<LanguageProvider>(context)),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are rescheduling for $clientName',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Select New Date',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 20,
                    color: const Color(0xFFF15E66),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Pick a date',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select New Time',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 20,
                    color: const Color(0xFFF15E66),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Pick a time',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Booking rescheduled for $clientName'),
                  backgroundColor: const Color(0xFFF15E66),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItemWithValue({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isHighlight ? const Color(0xFFF15E66) : Colors.grey,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
                color: isHighlight
                    ? const Color(0xFFF15E66)
                    : (isDark ? Colors.white : Colors.black87),
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableContactItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[800] : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: const Color(0xFFF15E66),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 60,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFF15E66),
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: const Color(0xFFF15E66),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF15E66),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF15E66).withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: Colors.white,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactContactButton({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.2),
              blurRadius: 3,
              offset: const Offset(0, 1),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required List<Widget> items,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
    required bool isPrimary,
  }) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        gradient: isPrimary
            ? const LinearGradient(
                colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color:
            isPrimary ? null : (isDark ? Colors.grey[700] : Colors.grey[200]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isPrimary
                    ? Colors.white
                    : (isDark ? Colors.white : const Color(0xFF1A202C)),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isPrimary
                      ? Colors.white
                      : (isDark ? Colors.white : const Color(0xFF1A202C)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgendaSection(bool isDark) {
    final formattedDate =
        '${_selectedDay.day.toString().padLeft(2, '0')}-${_selectedDay.month.toString().padLeft(2, '0')}-${_selectedDay.year}';

    // Initialize slots for this date if not exists
    if (!_timeSlots.containsKey(formattedDate)) {
      _timeSlots[formattedDate] = [
        {
          'time': '12:00 PM-12:45 PM',
          'status': 'Available',
          'statusColor': const Color(0xFF00A651),
          'color': Colors.grey,
          'clientName': '',
          'service': '',
          'location': '',
          'price': '',
          'date': formattedDate,
        },
        {
          'time': '12:45 PM-1:15PM',
          'status': 'Booked',
          'statusColor': const Color(0xFF5DADE2),
          'color': const Color(0xFF5DADE2),
          'clientName': 'Jessica Chen',
          'service': 'Full Face Makeup',
          'location': 'Studio Amsterdam',
          'price': '€65.00',
          'date': formattedDate,
        },
        {
          'time': '1:15 PM-2:02PM',
          'status': 'Blocked',
          'statusColor': Colors.red,
          'color': Colors.red,
          'clientName': '',
          'service': '',
          'location': '',
          'price': '',
          'date': formattedDate,
        },
        {
          'time': '2:02 PM-3:00 PM',
          'status': 'Booked',
          'statusColor': const Color(0xFF5DADE2),
          'color': const Color(0xFF5DADE2),
          'clientName': 'Michael Smith',
          'service': 'Eyebrow Design & Tint',
          'location': 'Studio Amsterdam',
          'price': '€45.00',
          'date': formattedDate,
        },
        {
          'time': '3:00 PM-3:45 PM',
          'status': 'Blocked',
          'statusColor': Colors.red,
          'color': Colors.red,
          'clientName': '',
          'service': '',
          'location': '',
          'price': '',
          'date': formattedDate,
        },
        {
          'time': '3:45 PM-4:15 PM',
          'status': 'Available',
          'statusColor': const Color(0xFF00A651),
          'color': Colors.grey,
          'clientName': '',
          'service': '',
          'location': '',
          'price': '',
          'date': formattedDate,
        },
      ];
    }

    final slots = _timeSlots[formattedDate]!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time range selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDay = DateTime.now();
                      _focusedDay = DateTime.now();
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFF15E66).withOpacity(0.15),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.today_rounded,
                          size: 12,
                          color: Color(0xFFF15E66),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Today',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.language,
                        size: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'GMT-5',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Mini calendar header - Scrollable
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Date',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _showDatePicker(isDark);
                        },
                        child: Text(
                          'Calendar →',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: List.generate(30, (index) {
                      final date = DateTime.now().add(Duration(days: index));
                      final isSelected = isSameDay(_selectedDay, date);
                      final dayNames = [
                        'Sun',
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat'
                      ];

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDay = date;
                            });
                          },
                          child: Container(
                            width: 50,
                            height: 65,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFF15E66)
                                  : (isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayNames[date.weekday % 7],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[600]),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white
                                            : Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          // Business Hours
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              'Business Hours: 9:00 AM - 5:00 PM',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ),

          // Status legend with Block this day
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _buildStatusBadge('Booked', const Color(0xFF5DADE2)),
                    const SizedBox(width: 12),
                    _buildStatusBadge('Blocked', Colors.red),
                  ],
                ),
                _blockedDays[formattedDate] == true
                    ? TextButton(
                        onPressed: () =>
                            _showUnblockDayConfirmation(formattedDate, isDark),
                        child: Text(
                          'Unblock this day',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFF15E66),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor:
                              const Color(0xFFF15E66).withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      )
                    : TextButton(
                        onPressed: () =>
                            _showBlockDayConfirmation(formattedDate, isDark),
                        child: Text(
                          'Block this day',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
              ],
            ),
          ),

          // Timeline view (Outlook style) - Booked, Blocked and Available
          Column(
            children: [
              _buildTimelineSlot(
                time: '9AM',
                slotEvents: [
                  {
                    'time': '9:00 AM-12:00 PM',
                    'status': 'Available',
                    'color': Colors.grey,
                  }
                ],
                isDark: isDark,
              ),
              _buildTimelineSlot(
                time: '1PM',
                slotEvents: [
                  {
                    'time': '12:45 PM-1:15PM',
                    'status': 'Booked',
                    'color': const Color(0xFF5DADE2),
                    'clientName': 'Jessica Chen',
                    'service': 'Full Face Makeup',
                    'location': 'Studio Amsterdam',
                    'price': '€65.00',
                    'date':
                        '${_selectedDay.day.toString().padLeft(2, '0')}-${_selectedDay.month.toString().padLeft(2, '0')}-${_selectedDay.year}',
                  }
                ],
                isDark: isDark,
              ),
              _buildTimelineSlot(
                time: '2PM',
                slotEvents: [
                  {
                    'time': '1:15 PM-2:02PM',
                    'status': 'Blocked',
                    'color': Colors.red,
                  },
                  {
                    'time': '2:02 PM-3:00 PM',
                    'status': 'Booked',
                    'color': const Color(0xFF5DADE2),
                    'clientName': 'Michael Smith',
                    'service': 'Eyebrow Design & Tint',
                    'location': 'Studio Amsterdam',
                    'price': '€45.00',
                    'date':
                        '${_selectedDay.day.toString().padLeft(2, '0')}-${_selectedDay.month.toString().padLeft(2, '0')}-${_selectedDay.year}',
                  }
                ],
                isDark: isDark,
              ),
              _buildTimelineSlot(
                time: '3PM',
                slotEvents: [
                  {
                    'time': '3:00 PM-3:45 PM',
                    'status': 'Blocked',
                    'color': Colors.red,
                  }
                ],
                isDark: isDark,
              ),
              _buildTimelineSlot(
                time: '4PM',
                slotEvents: [
                  {
                    'time': '4:00 PM-6:00 PM',
                    'status': 'Available',
                    'color': Colors.grey,
                  }
                ],
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineSlot({
    required String time,
    required List<Map<String, dynamic>> slotEvents,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 20, right: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 45,
            child: Text(
              time,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: slotEvents.asMap().entries.map((entry) {
                final slot = entry.value;
                final clientName = slot['clientName'] as String? ?? '';
                final isBooked = clientName.isNotEmpty;
                final status = slot['status'] as String;
                final color = slot['color'] as Color;

                if (status == 'Booked') {
                  // Booked slots: transparent blue background with client name
                  final service = slot['service'] as String? ?? '';
                  return GestureDetector(
                    onTap: () => _showBookingDetails(slot, isDark),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        border: Border.all(
                          color: color.withOpacity(0.4),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  slot['time'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  status,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (clientName.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.person,
                                  size: 14,
                                  color: color,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    clientName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (service.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              service,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'View details',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: color.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 10,
                                color: color.withOpacity(0.7),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (status == 'Blocked') {
                  // Blocked slots: red transparent background
                  return GestureDetector(
                    onTap: () => _showBlockedSlotActions(slot, isDark),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        border: Border.all(
                          color: color.withOpacity(0.4),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            slot['time'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  // Available slots: light grey background, clickable to edit
                  return GestureDetector(
                    onTap: () => _showAvailableSlotActions(slot, isDark),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.grey[800]!.withOpacity(0.5)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        slot['time'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.grey[200] : Colors.grey[800],
                        ),
                      ),
                    ),
                  );
                }
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(
      String clientName, String service, String time, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFF15E66).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_today,
              color: Color(0xFFF15E66),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clientName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  service,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF15E66),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.chat_bubble_outline,
                    size: 16, color: Color(0xFFF15E66)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(bool isDark) {
    // Calculate stats from bookings
    final totalBookings = _bookings.length;
    final acceptedBookings =
        _bookings.where((b) => b['status'] == 'Accepted').length;
    final pendingBookings =
        _bookings.where((b) => b['status'] == 'Pending').length;
    final completedBookings =
        _bookings.where((b) => b['status'] == 'Completed').length;
    final totalRevenue = acceptedBookings * 120;
    final weeklyRevenue = (acceptedBookings ~/ 2) * 120;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Period Selector Dropdown
          _buildStatsPeriodDropdown(isDark),
          const SizedBox(height: 20),

          // Earnings Summary Card
          _buildStatsSummaryCard(
            title: 'Total Earnings',
            amount: '€$totalRevenue',
            subtitle: '$acceptedBookings accepted bookings',
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // Key Metrics (Compact Row)
          Row(
            children: [
              Expanded(
                child: _buildStatsCompactMetric(
                  _getLocalizedText('this_week', Provider.of<LanguageProvider>(context)),
                  '€$weeklyRevenue',
                  const Color(0xFF5DADE2),
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatsCompactMetric(
                  _getLocalizedText('completed', Provider.of<LanguageProvider>(context)),
                  '$completedBookings',
                  const Color(0xFF34C759),
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick Stats - Horizontal Scrollable with Equal Spacing
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              children: [
                Expanded(
                  child: _buildCompactStatItem(
                    label: _getLocalizedText('total', Provider.of<LanguageProvider>(context)),
                    value: '$totalBookings',
                    icon: Icons.calendar_today,
                    color: const Color(0xFFF15E66),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCompactStatItem(
                    label: _getLocalizedText('avg_rating', Provider.of<LanguageProvider>(context)),
                    value: '4.8',
                    icon: Icons.star,
                    color: const Color(0xFFFF9500),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCompactStatItem(
                    label: _getLocalizedText('conversion', Provider.of<LanguageProvider>(context)),
                    value: '12%',
                    icon: Icons.trending_up,
                    color: const Color(0xFF34C759),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Monthly Revenue Chart
          _buildStatsMonthlyRevenueChart(isDark),
          const SizedBox(height: 24),

          // Profile Views Chart
          _buildProfileViewsChart(isDark),
          const SizedBox(height: 24),

          // Booking Status Breakdown
          _buildStatsBookingBreakdown(
            accepted: acceptedBookings,
            pending: pendingBookings,
            completed: completedBookings,
            isDark: isDark,
          ),
          const SizedBox(height: 24),

          // Premium Unlock Card
          _buildPremiumUnlockCard(isDark),
        ],
      ),
    );
  }

  Widget _buildStatsSummaryCard({
    required String title,
    required String amount,
    required String subtitle,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF15E66).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.trending_up,
                size: 32,
                color: Colors.white.withOpacity(0.25),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCompactMetric(
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsMonthlyRevenueChart(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getLocalizedText('revenue_trend', Provider.of<LanguageProvider>(context)),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.trending_up,
                      color: Color(0xFF34C759), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    _statsData[_selectedStatsPeriod]!['revenueChange'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF34C759),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 500,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: (isDark ? Colors.white : Colors.black)
                        .withOpacity(0.08),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value != value.roundToDouble()) {
                          return const SizedBox.shrink();
                        }
                        final idx = value.toInt();
                        List<String> labels;
                        if (_selectedStatsPeriod == 'This Week') {
                          labels = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                        } else if (_selectedStatsPeriod == 'This Month') {
                          labels = ['1', '5', '10', '15', '20', '25', '30'];
                        } else if (_selectedStatsPeriod == 'Last 3 Months') {
                          labels = ['Oct', 'Nov', 'Dec', '', '', '', ''];
                        } else {
                          labels = [
                            'Jan',
                            'Mar',
                            'May',
                            'Jul',
                            'Sep',
                            'Nov',
                            'Dec'
                          ];
                        }
                        if (idx >= 0 &&
                            idx < labels.length &&
                            labels[idx].isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              labels[idx],
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) =>
                        isDark ? const Color(0xFF2C2C30) : Colors.white,
                    tooltipRoundedRadius: 8,
                    tooltipPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        String label;
                        if (_selectedStatsPeriod == 'This Week') {
                          const days = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                          label = days[spot.x.toInt()];
                        } else if (_selectedStatsPeriod == 'This Month') {
                          final day =
                              [1, 5, 10, 15, 20, 25, 30][spot.x.toInt()];
                          label = 'Day $day';
                        } else if (_selectedStatsPeriod == 'Last 3 Months') {
                          const months = ['Oct', 'Nov', 'Dec'];
                          label =
                              spot.x.toInt() < 3 ? months[spot.x.toInt()] : '';
                        } else {
                          const months = [
                            'Jan',
                            'Mar',
                            'May',
                            'Jul',
                            'Sep',
                            'Nov',
                            'Dec'
                          ];
                          label = months[spot.x.toInt()];
                        }
                        return LineTooltipItem(
                          '$label\n€${spot.y.toInt()}',
                          TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                  handleBuiltInTouches: true,
                  getTouchedSpotIndicator: (barData, spotIndexes) {
                    return spotIndexes.map((index) {
                      return TouchedSpotIndicatorData(
                        FlLine(color: const Color(0xFFF15E66), strokeWidth: 2),
                        FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                            radius: 6,
                            color: const Color(0xFFF15E66),
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 200),
                      FlSpot(1, 350),
                      FlSpot(2, 280),
                      FlSpot(3, 450),
                      FlSpot(4, 380),
                      FlSpot(5, 520),
                      FlSpot(6, 600),
                    ],
                    isCurved: true,
                    color: const Color(0xFFF15E66),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFF15E66).withOpacity(0.12),
                    ),
                  ),
                ],
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBookingBreakdown({
    required int accepted,
    required int pending,
    required int completed,
    required bool isDark,
  }) {
    final total = accepted + pending + completed;
    final completedPercentage =
        total > 0 ? (completed / total * 100).toStringAsFixed(0) : '0';
    final cancelledPercentage =
        total > 0 ? (pending / total * 100).toStringAsFixed(0) : '0';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Status',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          _buildStatsStatusRow(
            'Completed',
            '$completed',
            '$completedPercentage%',
            const Color(0xFF5DADE2),
            completedPercentage.isEmpty ? 0 : double.parse(completedPercentage),
            isDark,
          ),
          const SizedBox(height: 16),
          _buildStatsStatusRow(
            'Cancelled',
            '$pending',
            '$cancelledPercentage%',
            const Color(0xFFEF4444),
            cancelledPercentage.isEmpty ? 0 : double.parse(cancelledPercentage),
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsStatusRow(
    String label,
    String count,
    String percentage,
    Color color,
    double percentageValue,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  percentage,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentageValue / 100,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsPeriodDropdown(bool isDark) {
    String selectedPeriod = 'This Month';
    final periods = ['This Month', 'Last Month', 'This Year', 'Past Year'];

    return Container(
      height: 58, // Reduced height for lighter feel
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : const Color(0xFFFAFAFA), // Dark background in dark mode
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.black.withOpacity(0.3), // Dark border in dark mode
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: StatefulBuilder(
          builder: (context, setState) => DropdownButton<String>(
            value: selectedPeriod,
            isExpanded: true,
            icon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(Icons.keyboard_arrow_down,
                  color: isDark ? Colors.grey[300] : const Color(0xFF2A2A2A), // Light icon in dark mode
                  size: 20),
            ),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF2A2A2A), // White text in dark mode
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            dropdownColor: isDark ? const Color(0xFF1C1C20) : Colors.white, // Dark dropdown in dark mode
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  selectedPeriod = newValue;
                });
              }
            },
            items: periods.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87, // White text in dark mode
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingsFilterDropdown(bool isDark) {
    final statusLabels = ['Requested', 'Active', 'Completed', 'Cancelled'];
    String selectedStatus = statusLabels[_selectedBookingTab];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFF15E66).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedStatus,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: const Color(0xFFF15E66),
          ),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          dropdownColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
          onChanged: (String? newValue) {
            if (newValue != null) {
              final index = statusLabels.indexOf(newValue);
              setState(() {
                _selectedBookingTab = index;
              });
            }
          },
          items: statusLabels.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatsPeriodSelector(bool isDark) {
    final periods = ['This Month', 'Past Month', 'This Year', 'Past Year'];
    String selectedPeriod = 'This Month';
    return Container(
      height: 62, // Same height as Komend dropdown
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : const Color(0xFFFAFAFA), // Dark background in dark mode
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.black.withOpacity(0.3), // Dark border in dark mode
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          isExpanded: true,
          icon: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(Icons.keyboard_arrow_down,
                color: isDark ? Colors.grey[300] : const Color(0xFF2A2A2A), // Light icon in dark mode
                size: 20),
          ),
          style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF2A2A2A), // White text in dark mode
              fontSize: 16,
              fontWeight: FontWeight.w500),
          dropdownColor: isDark ? const Color(0xFF1C1C20) : Colors.white, // Dark dropdown in dark mode
          onChanged: (String? newValue) {},
          items: periods.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87, // White text in dark mode
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatsKeyMetricsGrid(bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildStatsMetricCard(
          label: 'Pending',
          value: '5',
          icon: Icons.hourglass_empty,
          color: const Color(0xFF4A90E2),
          isDark: isDark,
        ),
        _buildStatsMetricCard(
          label: 'Rebooked',
          value: '6',
          icon: Icons.refresh,
          color: const Color(0xFFFF9500),
          isDark: isDark,
        ),
        _buildStatsMetricCard(
          label: 'Accepted',
          value: '12',
          icon: Icons.check_circle_outline,
          color: const Color(0xFF34C759),
          isDark: isDark,
        ),
        _buildStatsMetricCard(
          label: 'Cancelled',
          value: '2',
          icon: Icons.cancel_outlined,
          color: const Color(0xFFF15E66),
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildStatsMetricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Icon(
                Icons.more_vert,
                color: isDark ? Colors.grey[500] : Colors.grey[400],
                size: 20,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsProfileViewsChart(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Views',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _statsData[_selectedStatsPeriod]!['profileViews'],
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.trending_up, color: Color(0xFF34C759), size: 20),
              Text(
                _statsData[_selectedStatsPeriod]!['viewsChange'],
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF34C759),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 170,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value != value.roundToDouble()) {
                          return const SizedBox.shrink();
                        }
                        final idx = value.toInt();
                        List<String> labels;
                        if (_selectedStatsPeriod == 'This Week') {
                          labels = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                        } else if (_selectedStatsPeriod == 'This Month') {
                          labels = ['1', '5', '10', '15', '20', '25', '30'];
                        } else if (_selectedStatsPeriod == 'Last 3 Months') {
                          labels = ['Oct', 'Nov', 'Dec', '', '', '', ''];
                        } else {
                          labels = [
                            'Jan',
                            'Mar',
                            'May',
                            'Jul',
                            'Sep',
                            'Nov',
                            'Dec'
                          ];
                        }
                        if (idx >= 0 &&
                            idx < labels.length &&
                            labels[idx].isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              labels[idx],
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) =>
                        isDark ? const Color(0xFF2C2C30) : Colors.white,
                    tooltipRoundedRadius: 8,
                    tooltipPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        String label;
                        final views = [420, 380, 520, 450, 490, 410, 580];
                        if (_selectedStatsPeriod == 'This Week') {
                          const days = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                          label = days[spot.x.toInt()];
                        } else if (_selectedStatsPeriod == 'This Month') {
                          final day =
                              [1, 5, 10, 15, 20, 25, 30][spot.x.toInt()];
                          label = 'Day $day';
                        } else if (_selectedStatsPeriod == 'Last 3 Months') {
                          const months = ['Oct', 'Nov', 'Dec'];
                          label =
                              spot.x.toInt() < 3 ? months[spot.x.toInt()] : '';
                        } else {
                          const months = [
                            'Jan',
                            'Mar',
                            'May',
                            'Jul',
                            'Sep',
                            'Nov',
                            'Dec'
                          ];
                          label = months[spot.x.toInt()];
                        }
                        return LineTooltipItem(
                          '$label\n${views[spot.x.toInt()]} views',
                          TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                  handleBuiltInTouches: true,
                  getTouchedSpotIndicator: (barData, spotIndexes) {
                    return spotIndexes.map((index) {
                      return TouchedSpotIndicatorData(
                        FlLine(color: const Color(0xFFF15E66), strokeWidth: 2),
                        FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                            radius: 6,
                            color: const Color(0xFFF15E66),
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3),
                      FlSpot(1, 2),
                      FlSpot(2, 5),
                      FlSpot(3, 3),
                      FlSpot(4, 4),
                      FlSpot(5, 3),
                      FlSpot(6, 5),
                    ],
                    isCurved: true,
                    color: const Color(0xFFF15E66),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsMonthlyBookingTrends(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Booking Trends',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '120',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.trending_up, color: Color(0xFF34C759), size: 20),
              Text(
                '+5%',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF34C759),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                'Last 5 months',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[500] : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 15),
                      FlSpot(1, 30),
                      FlSpot(2, 45),
                      FlSpot(3, 60),
                      FlSpot(4, 80),
                      FlSpot(5, 100),
                      FlSpot(6, 120),
                    ],
                    isCurved: true,
                    color: const Color(0xFFF15E66),
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsClientSourcePieChart(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Client Source',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    color: const Color(0xFF9C27B0),
                    value: 42,
                    title: '42%',
                    radius: 50,
                    titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFFF15E66),
                    value: 35,
                    title: '35%',
                    radius: 50,
                    titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFF34C759),
                    value: 23,
                    title: '23%',
                    radius: 50,
                    titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
                centerSpaceRadius: 60,
                sectionsSpace: 2,
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildStatsLegendItem('Direct', const Color(0xFF9C27B0), isDark),
              _buildStatsLegendItem(
                  'Instagram', const Color(0xFFF15E66), isDark),
              _buildStatsLegendItem(
                  'Referral', const Color(0xFF34C759), isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsLegendItem(String text, Color color, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsPremiumUpgradeCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF15E66).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.star,
            color: Colors.white.withOpacity(0.9),
            size: 36,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlock Premium Features',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Get advanced analytics and priority support.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFF15E66),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text(
              'Upgrade',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 32,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
      String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(bool isDark) {
    final authProvider = Provider.of<AuthProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFFF15E66), const Color(0xFFE55A5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF15E66).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person,
                      size: 36, color: Color(0xFFF15E66)),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authProvider.userName.isNotEmpty
                            ? authProvider.userName
                            : 'MUA Professional',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authProvider.userEmail,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? Colors.grey[300]
                              : Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Profile Options
          _buildProfileOption('Edit Profile', Icons.edit_outlined, isDark),
          _buildProfileOption(
              'Services & Pricing', Icons.palette_outlined, isDark),
          _buildProfileOption(
              'Portfolio Gallery', Icons.photo_library_outlined, isDark),
          _buildProfileOption(
              _getLocalizedText('business_hours', Provider.of<LanguageProvider>(context)), Icons.schedule_outlined, isDark),
          _buildProfileOption(
              'Account Settings', Icons.settings_outlined, isDark),
          const SizedBox(height: 24),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                await authProvider.logout();
                if (mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/welcome', (route) => false);
                }
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sign Out',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEF4444),
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(String title, IconData icon, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF15E66).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFFF15E66), size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1A202C),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: isDark ? Colors.grey[400] : Colors.grey[500],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(bool isDark) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    label: _getLocalizedText('home', languageProvider),
                    index: 0,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: Icons.calendar_month_outlined,
                    selectedIcon: Icons.calendar_month,
                    label: _getLocalizedText('bookings', languageProvider),
                    index: 1,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: Icons.event_note_outlined,
                    selectedIcon: Icons.event_note,
                    label: _getLocalizedText('agenda', languageProvider),
                    index: 2,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: Icons.analytics_outlined,
                    selectedIcon: Icons.analytics,
                    label: _getLocalizedText('statistics', languageProvider),
                    index: 3,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: Icons.business_outlined,
                    selectedIcon: Icons.business,
                    label: _getLocalizedText('business', languageProvider),
                    index: 4,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Fill bottom safe area with white color
        Container(
          height: MediaQuery.of(context).padding.bottom,
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Container with Background
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  isSelected ? selectedIcon : icon,
                  size: 24,
                  color: isSelected
                      ? const Color(0xFFF15E66)
                      : isDark
                          ? Colors.grey[300]
                          : Colors.grey[700],
                ),
              ),
            ),
            const SizedBox(height: 2),
            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : isDark
                        ? Colors.grey[300]
                        : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker(bool isDark) {
    showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFF15E66),
            ),
          ),
          child: child!,
        );
      },
    ).then((selectedDate) {
      if (selectedDate != null) {
        setState(() {
          _selectedDay = selectedDate;
        });
      }
    });
  }

  void _showBlockDayConfirmation(String formattedDate, bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Block This Day',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          'New bookings for this day will be blocked. Existing appointments will remain unchanged.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            height: 1.5,
          ),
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
            onPressed: () {
              setState(() {
                _blockedDays[formattedDate] = true;
              });
              Navigator.pop(context);
              _showBlockDayFeedback(true, isDark);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Block Day',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showUnblockDayConfirmation(String formattedDate, bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Unblock This Day',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          'This day will be available for new bookings again.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            height: 1.5,
          ),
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
            onPressed: () {
              setState(() {
                _blockedDays[formattedDate] = false;
              });
              Navigator.pop(context);
              _showBlockDayFeedback(false, isDark);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Unblock Day',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showBlockDayFeedback(bool isBlocked, bool isDark) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isBlocked ? Icons.block : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isBlocked
                    ? 'Day blocked. New bookings are now disabled.'
                    : 'Day unblocked. New bookings are now enabled.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor:
            isBlocked ? const Color(0xFFF15E66) : const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showAvailableSlotActions(Map<String, dynamic> slot, bool isDark) {
    // Directly show the block time dialog
    _showBlockTimeDialog(slot, isDark);
  }

  void _showBlockedSlotActions(Map<String, dynamic> slot, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Blocked Time Slot',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  slot['time'] as String? ?? 'N/A',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(Icons.edit, color: Color(0xFFF15E66)),
                  title: const Text('Edit Time'),
                  subtitle: const Text('Change start and end time'),
                  onTap: () {
                    Navigator.pop(context);
                    _showEditTimeSlotDialog(slot, isDark);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: const Text('Make Available'),
                  subtitle: const Text('Unblock this time slot'),
                  onTap: () {
                    // Update slot status to Available
                    final formattedDate = slot['date'] as String? ?? '';
                    final slotTime = slot['time'] as String? ?? '';
                    
                    if (_timeSlots.containsKey(formattedDate)) {
                      final slots = _timeSlots[formattedDate]!;
                      final index = slots.indexWhere((s) => s['time'] == slotTime);
                      if (index != -1) {
                        setState(() {
                          slots[index]['status'] = 'Available';
                          slots[index]['statusColor'] = const Color(0xFF00A651);
                          slots[index]['color'] = Colors.grey;
                        });
                      }
                    }
                    
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Time slot made available'),
                        backgroundColor: const Color(0xFFF15E66),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditTimeSlotDialog(Map<String, dynamic> slot, bool isDark) {
    final currentTime = slot['time'] as String? ?? '9:00 AM-10:00 AM';
    final timeParts = currentTime.split('-');
    final startTimeStr = timeParts.isNotEmpty ? timeParts[0].trim() : '9:00 AM';
    final endTimeStr = timeParts.length > 1 ? timeParts[1].trim() : '10:00 AM';
    
    TimeOfDay? startTime = _parseTimeString(startTimeStr);
    TimeOfDay? endTime = _parseTimeString(endTimeStr);
    
    if (startTime == null) startTime = const TimeOfDay(hour: 9, minute: 0);
    if (endTime == null) endTime = const TimeOfDay(hour: 10, minute: 0);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Edit Time Slot',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start Time',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: Text(
                    _formatTimeOfDay(startTime!),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(Icons.access_time, color: Color(0xFFF15E66)),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: const Color(0xFFF15E66),
                              onPrimary: Colors.white,
                              onSurface: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setDialogState(() {
                        startTime = picked;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'End Time',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: Text(
                    _formatTimeOfDay(endTime!),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(Icons.access_time, color: Color(0xFFF15E66)),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: endTime ?? const TimeOfDay(hour: 10, minute: 0),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: const Color(0xFFF15E66),
                              onPrimary: Colors.white,
                              onSurface: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setDialogState(() {
                        endTime = picked;
                      });
                    }
                  },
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
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                final newTime = '${_formatTimeOfDay(startTime!)}-${_formatTimeOfDay(endTime!)}';
                final formattedDate = slot['date'] as String? ?? '';
                final oldTime = slot['time'] as String? ?? '';
                
                // Update slot time
                if (_timeSlots.containsKey(formattedDate)) {
                  final slots = _timeSlots[formattedDate]!;
                  final index = slots.indexWhere((s) => s['time'] == oldTime);
                  if (index != -1) {
                    setState(() {
                      slots[index]['time'] = newTime;
                    });
                  }
                }
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Time slot updated to $newTime'),
                    backgroundColor: const Color(0xFFF15E66),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockTimeSlotDialog(Map<String, dynamic> slot, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Block Time Slot',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to block this time slot?\n\n${slot['time'] as String? ?? 'N/A'}',
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            fontSize: 14,
          ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              // Update slot status to Blocked
              final formattedDate = slot['date'] as String? ?? '';
              final slotTime = slot['time'] as String? ?? '';
              
              if (_timeSlots.containsKey(formattedDate)) {
                final slots = _timeSlots[formattedDate]!;
                final index = slots.indexWhere((s) => s['time'] == slotTime);
                if (index != -1) {
                  setState(() {
                    slots[index]['status'] = 'Blocked';
                    slots[index]['statusColor'] = Colors.red;
                    slots[index]['color'] = Colors.red;
                  });
                }
              }
              
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Time slot blocked'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showBlockTimeDialog(Map<String, dynamic> slot, bool isDark) {
    // Parse slot time to get initial values
    final slotTime = slot['time'] as String? ?? '';
    TimeOfDay? startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay? endTime = const TimeOfDay(hour: 10, minute: 0);
    
    if (slotTime.isNotEmpty) {
      final parts = slotTime.split('-');
      if (parts.length == 2) {
        final parsedStart = _parseTimeString(parts[0].trim());
        final parsedEnd = _parseTimeString(parts[1].trim());
        if (parsedStart != null) startTime = parsedStart;
        if (parsedEnd != null) endTime = parsedEnd;
      }
    }
    
    final TextEditingController startTimeController = TextEditingController(text: _formatTimeOfDay(startTime));
    final TextEditingController endTimeController = TextEditingController(text: _formatTimeOfDay(endTime));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Block Time Slot',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select a time range to block',
                style: TextStyle(
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Start',
                          style: TextStyle(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTimeInputField(
                          context,
                          isDark,
                          startTimeController,
                          (TimeOfDay newTime) {
                            setDialogState(() {
                              startTime = newTime;
                            });
                          },
                          slot['time'] as String?,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'End',
                          style: TextStyle(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTimeInputField(
                          context,
                          isDark,
                          endTimeController,
                          (TimeOfDay newTime) {
                            setDialogState(() {
                              endTime = newTime;
                            });
                          },
                          slot['time'] as String?,
                        ),
                      ],
                    ),
                  ),
                ],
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
                  fontSize: 14,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: startTime != null && endTime != null
                    ? Colors.red
                    : (isDark ? Colors.grey[800] : Colors.grey[400]),
                foregroundColor: startTime != null && endTime != null
                    ? Colors.white
                    : (isDark ? Colors.grey[600] : Colors.grey[600]),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: startTime != null && endTime != null
                  ? () {
                      final newTime = '${_formatTimeOfDay(startTime!)}-${_formatTimeOfDay(endTime!)}';
                      final formattedDate = slot['date'] as String? ?? '';
                      final existingSlotTime = slot['time'] as String? ?? '';
                      
                      if (_timeSlots.containsKey(formattedDate)) {
                        final slots = _timeSlots[formattedDate]!;
                        final existingIndex = slots.indexWhere((s) => s['time'] == existingSlotTime);
                        
                        if (existingIndex != -1) {
                          // Update existing slot
                          setState(() {
                            slots[existingIndex]['time'] = newTime;
                            slots[existingIndex]['status'] = 'Blocked';
                            slots[existingIndex]['statusColor'] = Colors.red;
                            slots[existingIndex]['color'] = Colors.red;
                            // Sort slots by start time
                            slots.sort((a, b) {
                              final aTime = a['time'] as String;
                              final bTime = b['time'] as String;
                              final aStart = aTime.split('-')[0].trim();
                              final bStart = bTime.split('-')[0].trim();
                              final aTimeOfDay = _parseTimeString(aStart);
                              final bTimeOfDay = _parseTimeString(bStart);
                              if (aTimeOfDay == null || bTimeOfDay == null) return 0;
                              final aMinutes = aTimeOfDay.hour * 60 + aTimeOfDay.minute;
                              final bMinutes = bTimeOfDay.hour * 60 + bTimeOfDay.minute;
                              return aMinutes.compareTo(bMinutes);
                            });
                          });
                        } else {
                          // Create new blocked slot
                          final newSlot = {
                            'time': newTime,
                            'status': 'Blocked',
                            'statusColor': Colors.red,
                            'color': Colors.red,
                            'clientName': '',
                            'service': '',
                            'location': '',
                            'price': '',
                            'date': formattedDate,
                          };
                          
                          setState(() {
                            slots.add(newSlot);
                            // Sort slots by start time
                            slots.sort((a, b) {
                              final aTime = a['time'] as String;
                              final bTime = b['time'] as String;
                              final aStart = aTime.split('-')[0].trim();
                              final bStart = bTime.split('-')[0].trim();
                              final aTimeOfDay = _parseTimeString(aStart);
                              final bTimeOfDay = _parseTimeString(bStart);
                              if (aTimeOfDay == null || bTimeOfDay == null) return 0;
                              final aMinutes = aTimeOfDay.hour * 60 + aTimeOfDay.minute;
                              final bMinutes = bTimeOfDay.hour * 60 + bTimeOfDay.minute;
                              return aMinutes.compareTo(bMinutes);
                            });
                          });
                        }
                      }
                      
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Time slot blocked: $newTime'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }
                  : null,
              child: const Text('Block'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeInputField(
    BuildContext context,
    bool isDark,
    TextEditingController controller,
    Function(TimeOfDay) onChanged,
    String? slotTimeRange,
  ) {
    // Parse slot time range to get available time window
    TimeOfDay? slotStartTime;
    TimeOfDay? slotEndTime;
    
    if (slotTimeRange != null && slotTimeRange.isNotEmpty) {
      final parts = slotTimeRange.split('-');
      if (parts.length == 2) {
        slotStartTime = _parseTimeString(parts[0].trim());
        slotEndTime = _parseTimeString(parts[1].trim());
      }
    }
    
    // Default to business hours (9 AM - 5 PM) if no slot time
    if (slotStartTime == null) slotStartTime = const TimeOfDay(hour: 9, minute: 0);
    if (slotEndTime == null) slotEndTime = const TimeOfDay(hour: 17, minute: 0);

    return TextField(
      controller: controller,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        filled: true,
        fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
        hintText: _formatTimeOfDay(slotStartTime),
        hintStyle: TextStyle(
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 2,
          ),
        ),
      ),
      onChanged: (String value) {
        final parsed = _parseTimeString(value);
        if (parsed != null) {
          // Validate that time is within available range
          final timeMinutes = parsed.hour * 60 + parsed.minute;
          final startMinutes = slotStartTime!.hour * 60 + slotStartTime.minute;
          final endMinutes = slotEndTime!.hour * 60 + slotEndTime.minute;
          
          if (timeMinutes >= startMinutes && timeMinutes <= endMinutes) {
            onChanged(parsed);
          }
        }
      },
    );
  }

  TimeOfDay? _parseTimeString(String timeStr) {
    try {
      final parts = timeStr.replaceAll('AM', '').replaceAll('PM', '').trim().split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0].trim());
        int minute = int.parse(parts[1].trim().split(' ').first);
        final isPM = timeStr.toUpperCase().contains('PM');
        if (isPM && hour != 12) hour += 12;
        if (!isPM && hour == 12) hour = 0;
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour == 0 ? 12 : (time.hour > 12 ? time.hour - 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void _showEditSlotDialog(Map<String, dynamic> slot, bool isDark) {
    String selectedStatus = slot['status'] as String;
    final clientName = slot['clientName'] as String? ?? '';
    final service = slot['service'] as String? ?? '';
    final price = slot['price'] as String? ?? '';
    final location = slot['location'] as String? ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          contentPadding: const EdgeInsets.all(24),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Time Slot',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (clientName.isNotEmpty)
                Text(
                  clientName,
                  style: TextStyle(
                    color: const Color(0xFFF15E66),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Booking Details Section
                _buildDetailSection(
                  title: 'Booking Details',
                  isDark: isDark,
                  items: [
                    _buildEditDetailItem(
                        'Time', slot['time'] as String? ?? 'N/A', isDark),
                    _buildEditDetailItem(
                        'Date', slot['date'] as String? ?? 'N/A', isDark),
                    if (clientName.isNotEmpty)
                      _buildEditDetailItem('Client', clientName, isDark),
                  ],
                ),
                const SizedBox(height: 16),
                // Service Details Section
                if (clientName.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailSection(
                        title: 'Service Information',
                        isDark: isDark,
                        items: [
                          _buildEditDetailItem('Service',
                              service.isNotEmpty ? service : 'N/A', isDark),
                          _buildEditDetailItem('Location',
                              location.isNotEmpty ? location : 'N/A', isDark),
                          _buildEditDetailItem('Price',
                              price.isNotEmpty ? price : 'N/A', isDark),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                // Status Section
                Text(
                  'Status',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: selectedStatus,
                    isExpanded: true,
                    underline: const SizedBox(),
                    dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                    items: ['Available', 'Blocked']
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value ?? 'Available';
                      });
                    },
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
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Booking updated to $selectedStatus'),
                    backgroundColor: const Color(0xFFF15E66),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection({
    required String title,
    required bool isDark,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildEditDetailItem(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileViewsChart(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon, title and trending number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF5DADE2).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.visibility,
                          color: Color(0xFF5DADE2),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Views',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: const Color(0xFF34C759),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statsData[_selectedStatsPeriod]!['profileViews'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statsData[_selectedStatsPeriod]!['viewsChange'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF34C759),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Chart visualization with grid and labels
          SizedBox(
            height: 160,
            child: Stack(
              children: [
                CustomPaint(
                  painter: LineChartPainter(
                    isDark: isDark,
                  ),
                  size: Size.infinite,
                ),
                // X-axis labels only (no Y-axis)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '1',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '5',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '10',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '15',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '20',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '25',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
                        ),
                      ),
                      Text(
                        '30',
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.grey[600] : Colors.grey[500],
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
    );
  }

  Widget _buildPremiumUnlockCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: Color(0xFFF15E66),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // Title and description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unlock Detailed Analytics',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Get insights into peak booking times, revenue trends, and advanced client behavior patterns.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PremiumUpgradeScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Upgrade to Premium',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final bool isDark;

  LineChartPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final lineColor = const Color(0xFF7C5AE8);
    final fillColor = const Color(0xFF7C5AE8);
    final gridColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
    final textColor = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = fillColor.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;

    // Data points
    final dataPoints = [
      100,
      500,
      800,
      1200,
      1500,
      1800,
      2100,
      2400,
      2700,
      3080
    ];
    final maxValue = 3200.0;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * (1 - (i / 4));
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Draw data line and fill
    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < dataPoints.length; i++) {
      final x = (size.width / (dataPoints.length - 1)) * i;
      final y = size.height * (1 - (dataPoints[i] / maxValue));
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Fill area under line
    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    canvas.drawPath(path, linePaint);

    // Draw points
    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
      // Draw white circle inside
      canvas.drawCircle(
        point,
        2,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(LineChartPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _MonthSection extends StatefulWidget {
  final String monthYear;
  final List<Map<String, dynamic>> bookings;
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
            ...widget.bookings.map((booking) {
              // Find the parent context to access _buildPremiumBookingCard
              return Builder(
                builder: (context) {
                  // Build card exactly like client version
                  final status = booking['status'] as String;
                  final dateStr = booking['date'];
                  final date = DateFormatter.parseDate(dateStr) ?? DateTime.now();
                  
                  // Check if deposit is paid - if so, treat accepted as confirmed
                  final isDepositPaid = booking['depositPaid'] == true;
                  final effectiveStatus = isDepositPaid && status.toLowerCase() == 'accepted' 
                      ? 'confirmed' 
                      : status.toLowerCase();

                  Color statusColor;
                  if (effectiveStatus == 'confirmed') {
                    statusColor = const Color(0xFF5DADE2); // Blue color for confirmed
                  } else if (status == 'Accepted') {
                    statusColor = const Color(0xFF35C17E);
                  } else if (status == 'Confirmed') {
                    statusColor = const Color(0xFF5DADE2); // Blue color for confirmed
                  } else if (status == 'Pending') {
                    statusColor = const Color(0xFFFF9F1C);
                  } else {
                    statusColor = const Color(0xFFEB5757);
                  }

                  final monthNames = [
                    'Januari',
                    'Februari',
                    'Maart',
                    'April',
                    'Mei',
                    'Juni',
                    'Juli',
                    'Augustus',
                    'September',
                    'Oktober',
                    'November',
                    'December'
                  ];
                  final formattedDate =
                      '${monthNames[date.month - 1]} ${date.day.toString().padLeft(2, '0')}';
                  final formattedTime =
                      _formatTimeForBookingInSection(booking['time']);
                  final statusLabel = status[0].toUpperCase() +
                      status.substring(1).toLowerCase();
                  final locationLabel = booking['location'] ?? 'Location';

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingDetailScreen(
                                  booking: booking,
                                  chatTemplates: [],
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: widget.isDark
                                  ? const Color(0xFF151519)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: widget.isDark
                                    ? Colors.white.withOpacity(0.06)
                                    : const Color(0xFFE7E7ED),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            booking['clientName'] ?? 'Unknown',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: widget.isDark
                                                  ? Colors.white
                                                  : const Color(0xFF110F19),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            booking['service'] ?? 'Service',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: widget.isDark
                                                  ? Colors.white
                                                      .withOpacity(0.6)
                                                  : const Color(0xFF6A6676),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          booking['price'] ?? '€0',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: widget.isDark
                                                ? Colors.white
                                                : const Color(0xFF110F19),
                                          ),
                                        ),
                                        // Status badge for Komend (not for completed/refused/cancelled)
                                        if (status != 'Completed' &&
                                            status != 'Refused' &&
                                            status != 'Cancelled') ...[
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  statusColor.withOpacity(0.12),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              statusLabel,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: statusColor,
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
                                      size: 13,
                                      color: Color(0xFFF15E66),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      formattedDate,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: widget.isDark
                                            ? Colors.white.withOpacity(0.7)
                                            : const Color(0xFF4A4755),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const Icon(
                                      Icons.access_time_filled,
                                      size: 13,
                                      color: Color(0xFFF15E66),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      formattedTime,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: widget.isDark
                                            ? Colors.white.withOpacity(0.7)
                                            : const Color(0xFF4A4755),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ],
        ],
      ),
    );
  }

  String _formatTimeForBookingInSection(String time) {
    try {
      final parts = time.split(':');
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
}

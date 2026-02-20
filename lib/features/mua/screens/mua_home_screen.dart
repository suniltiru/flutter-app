import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import 'mua_dashboard_screen.dart';
import 'mua_notifications_screen.dart';
import '../../../shared/widgets/settings_screen.dart';

class MUAHomeScreen extends StatefulWidget {
  const MUAHomeScreen({super.key});

  @override
  State<MUAHomeScreen> createState() => _MUAHomeScreenState();
}

class _MUAHomeScreenState extends State<MUAHomeScreen> {
  // Reuse localization from dashboard screen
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
      case 'welcome_mua':
        switch (lang) {
          case 'nl':
            return 'Welkom, MUA!';
          case 'de':
            return 'Willkommen, MUA!';
          case 'fr':
            return 'Bienvenue, MUA!';
          case 'es':
            return '¡Bienvenido, MUA!';
          default:
            return 'Welcome, MUA!';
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
      case 'from_bookings':
        switch (lang) {
          case 'nl':
            return 'van 5 boekingen';
          case 'de':
            return 'von 5 Buchungen';
          case 'fr':
            return 'de 5 réservations';
          case 'es':
            return 'de 5 reservas';
          default:
            return 'from 5 bookings';
        }
      case 'view_statistics':
        switch (lang) {
          case 'nl':
            return 'Bekijk Statistieken';
          case 'de':
            return 'Statistiken Anzeigen';
          case 'fr':
            return 'Voir les Statistiques';
          case 'es':
            return 'Ver Estadísticas';
          default:
            return 'View Statistics';
        }
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFFFF5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with notifications and settings
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getLocalizedText('home', languageProvider),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getLocalizedText('welcome_mua', languageProvider),
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MuaNotificationsScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey[800]
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.notifications_outlined,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1A202C),
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey[800]
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.settings_outlined,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1A202C),
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today Section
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
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          color: const Color(0xFFF15E66),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_getLocalizedText('you_have', languageProvider)} ${_getLocalizedText('two', languageProvider)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.grey[300] : Colors.grey[700],
                              ),
                            ),
                            Text(
                              _getLocalizedText('new_requests', languageProvider),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MUADashboardScreen(
                                initialTabIndex: 1, // Go to bookings section
                                initialStatusFilter: 'pending', // Show pending requests
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF15E66),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _getLocalizedText('go_to_bookings', languageProvider),
                          style: const TextStyle(
                            fontSize: 12,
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
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getLocalizedText('no_appointments_today', languageProvider),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getLocalizedText('schedule_is_clear', languageProvider),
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
                          // Navigate to agenda
                        },
                        child: Text(
                          _getLocalizedText('open_agenda', languageProvider),
                          style: const TextStyle(
                            fontSize: 12,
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
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.trending_up,
                          color: const Color(0xFFF15E66),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '€1,250',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getLocalizedText('from_bookings', languageProvider),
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
                          // Navigate to statistics
                        },
                        child: Text(
                          _getLocalizedText('view_statistics', languageProvider),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}


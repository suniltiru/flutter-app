import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/mua_provider.dart';
import '../../../shared/widgets/ai_assistant_modal.dart';
import '../../../shared/models/booking_model.dart';
import '../../../core/services/booking_service.dart';
import '../widgets/booking_search_modal.dart';
import 'find_mua_screen.dart' as find_mua;
import 'search_screen.dart' as search;
import 'featured_muas_screen.dart';
import 'client_booking_overview_screen.dart';
import 'client_booking_detail_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import '../../../shared/widgets/notifications_screen.dart';
import '../../mua/screens/mua_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _heroController;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _heroController.forward();

    // Load recent MUAs when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final muaProvider = Provider.of<MuaProvider>(context, listen: false);
      muaProvider.searchMuas();
    });
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date, LanguageProvider languageProvider) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    final lang = languageProvider.locale.languageCode;

    if (difference == 0) {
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
    } else if (difference == 1) {
      switch (lang) {
        case 'nl':
          return 'Morgen';
        case 'de':
          return 'Morgen';
        case 'fr':
          return 'Demain';
        case 'es':
          return 'Mañana';
        default:
          return 'Tomorrow';
      }
    } else if (difference < 7) {
      switch (lang) {
        case 'nl':
          return 'Over $difference dagen';
        case 'de':
          return 'In $difference Tagen';
        case 'fr':
          return 'Dans $difference jours';
        case 'es':
          return 'En $difference días';
        default:
          return 'In $difference days';
      }
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _startAIAssistant() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AIAssistantModal(),
      ),
    );
  }

  void _navigateToSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const search.SearchScreen(),
      ),
    );
  }

  void _navigateToNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NotificationsScreen(),
      ),
    );
  }

  void _navigateToSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MuaProfileScreen(muaData: {}),
      ),
    );
  }

  // Localization helper
  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'welcome_ready':
        switch (lang) {
          case 'nl':
            return 'Klaar voor je volgende afspraak?';
          case 'de':
            return 'Bereit für deinen nächsten Termin?';
          case 'fr':
            return 'Prêt pour votre prochain rendez-vous ?';
          case 'es':
            return '¿Listo para tu próxima cita?';
          default:
            return 'Ready for your next appointment?';
        }
      case 'quick_actions':
        switch (lang) {
          case 'nl':
            return 'Snelle Acties';
          case 'de':
            return 'Schnellaktionen';
          case 'fr':
            return 'Actions Rapides';
          case 'es':
            return 'Acciones Rápidas';
          default:
            return 'Quick Actions';
        }
      case 'ai_assistant':
        switch (lang) {
          case 'nl':
            return 'AI Assistent';
          case 'de':
            return 'KI-Assistent';
          case 'fr':
            return 'Assistant IA';
          case 'es':
            return 'Asistente IA';
          default:
            return 'AI Assistant';
        }
      case 'ai_assistant_subtitle':
        switch (lang) {
          case 'nl':
            return 'Chat met AI';
          case 'de':
            return 'Mit KI chatten';
          case 'fr':
            return 'Chatter avec l\'IA';
          case 'es':
            return 'Chatear con IA';
          default:
            return 'Chat with AI';
        }
      case 'book_now':
        switch (lang) {
          case 'nl':
            return 'Boek Nu';
          case 'de':
            return 'Jetzt Buchen';
          case 'fr':
            return 'Réserver Maintenant';
          case 'es':
            return 'Reservar Ahora';
          default:
            return 'Book Now';
        }
      case 'book_now_subtitle':
        switch (lang) {
          case 'nl':
            return 'Plan afspraak in';
          case 'de':
            return 'Termin planen';
          case 'fr':
            return 'Planifier un rendez-vous';
          case 'es':
            return 'Programar cita';
          default:
            return 'Schedule appointment';
        }
      case 'upcoming_appointments':
        switch (lang) {
          case 'nl':
            return 'Aankomende Afspraken';
          case 'de':
            return 'Kommende Termine';
          case 'fr':
            return 'Rendez-vous à Venir';
          case 'es':
            return 'Citas Próximas';
          default:
            return 'Upcoming Appointments';
        }
      case 'view_all':
        switch (lang) {
          case 'nl':
            return 'Bekijk Alles';
          case 'de':
            return 'Alle Anzeigen';
          case 'fr':
            return 'Voir Tout';
          case 'es':
            return 'Ver Todo';
          default:
            return 'View All';
        }
      case 'featured_muas':
        switch (lang) {
          case 'nl':
            return 'Aanbevolen MUA\'s';
          case 'de':
            return 'Empfohlene MUAs';
          case 'fr':
            return 'MUAs Recommandés';
          case 'es':
            return 'MUAs Recomendados';
          default:
            return 'Recommended MUAs';
        }
      case 'become_first_mua':
        switch (lang) {
          case 'nl':
            return 'Word de Eerste MUA';
          case 'de':
            return 'Werden Sie der Erste MUA';
          case 'fr':
            return 'Devenez le Premier MUA';
          case 'es':
            return 'Conviértete en el Primer MUA';
          default:
            return 'Become the First MUA';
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
      case 'no_muas_yet':
        switch (lang) {
          case 'nl':
            return 'Nog Geen MUA\'s';
          case 'de':
            return 'Noch Keine MUAs';
          case 'fr':
            return 'Pas Encore de MUAs';
          case 'es':
            return 'Aún No Hay MUAs';
          default:
            return 'No MUAs Yet';
        }
      case 'be_first_to_join':
        switch (lang) {
          case 'nl':
            return 'Word de eerste die zich aanmeldt als make-up artiest en begin met het verbinden met klanten.';
          case 'de':
            return 'Werden Sie der Erste, der sich als Make-up-Künstler anmeldet und beginnen Sie, sich mit Kunden zu verbinden.';
          case 'fr':
            return 'Soyez le premier à vous inscrire en tant qu\'artiste maquilleur et commencez à vous connecter avec les clients.';
          case 'es':
            return 'Sé el primero en unirte como artista de maquillaje y comienza a conectarte con clientes.';
          default:
            return 'Be the first to join as a makeup artist and start connecting with clients.';
        }
      case 'favorites':
        switch (lang) {
          case 'nl':
            return 'Favorieten';
          case 'de':
            return 'Favoriten';
          case 'fr':
            return 'Favoris';
          case 'es':
            return 'Favoritos';
          default:
            return 'Favorites';
        }
      case 'reviews':
        switch (lang) {
          case 'nl':
            return 'Reviews';
          case 'de':
            return 'Bewertungen';
          case 'fr':
            return 'Avis';
          case 'es':
            return 'Reseñas';
          default:
            return 'Reviews';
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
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
                  : [Colors.white, Colors.white],
            ),
          ),
          child: Column(
            children: [
              // Status bar spacer
              SizedBox(height: MediaQuery.of(context).padding.top),
              // Modern Header
              _buildModernHeader(
                  context, authProvider, languageProvider, isDark),

              // Main Content
              Expanded(
                child: _buildMainContent(
                    context, authProvider, languageProvider, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernHeader(BuildContext context, AuthProvider authProvider,
      LanguageProvider languageProvider, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [const Color(0xFF121212), const Color(0xFF2D1B1B)]
              : [Colors.white, Colors.white],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 8),
              // Bottom row with Avatar and Welcome Text
              Row(
                children: [
                  // Profile Avatar
                  Container(
                    width: 50,
                    height: 50,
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
                    child: const Center(
                      child: Text(
                        'M',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Welcome Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                            height: 8), // More spacing to move name down
                        Text(
                          '${_getLocalizedText('hi', languageProvider)}, ${authProvider.userName.isNotEmpty ? authProvider.userName : 'Mia Kenny'}!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getLocalizedText('welcome_ready', languageProvider),
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Top right: Notification and settings icons
          Positioned(
            top: 0,
            right: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                    margin: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[800] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: isDark ? Colors.grey[300] : Colors.grey[700],
                            size: 24,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF15E66),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                '3',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.settings_outlined,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, AuthProvider authProvider,
      LanguageProvider languageProvider, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Actions Section
          Text(
            _getLocalizedText('quick_actions', languageProvider),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),

          const SizedBox(height: 16),

          // Quick Actions Grid
          Row(
            children: [
              // AI Assistant Card
              Expanded(
                child: _buildActionCard(
                  icon: Icons.smart_toy,
                  title: _getLocalizedText('ai_assistant', languageProvider),
                  subtitle: _getLocalizedText(
                      'ai_assistant_subtitle', languageProvider),
                  color: const Color(0xFF4CAF50),
                  isDark: isDark,
                  onTap: _startAIAssistant,
                ),
              ),
              const SizedBox(width: 12),
              // Book Now Card
              Expanded(
                child: _buildActionCard(
                  icon: Icons.calendar_today,
                  title: _getLocalizedText('book_now', languageProvider),
                  subtitle:
                      _getLocalizedText('book_now_subtitle', languageProvider),
                  color: const Color(0xFFF15E66),
                  isDark: isDark,
                  onTap: () {
                    showBookingSearchModal(context);
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Upcoming Appointments
          FutureBuilder<List<BookingModel>>(
            future: BookingService.getUpcomingBookings(authProvider.userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final upcomingAppointments = snapshot.data ?? [];

              if (upcomingAppointments.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _getLocalizedText(
                              'upcoming_appointments', languageProvider),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ClientBookingOverviewScreen(),
                            ),
                          );
                        },
                        child: Text(
                          _getLocalizedText('view_all', languageProvider),
                          style: const TextStyle(
                            color: Color(0xFFF15E66),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Upcoming Appointment Cards
                  ...upcomingAppointments
                      .map((appointment) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ClientBookingDetailScreen(
                                            booking: appointment),
                                  ),
                                );
                              },
                              child: _buildUpcomingAppointmentCard(
                                muaName: appointment.muaName,
                                service: appointment.service,
                                date: _formatDate(appointment.date, languageProvider),
                                time: appointment.time,
                                location: appointment.location,
                                isDark: isDark,
                              ),
                            ),
                          ))
                      .toList(),

                  const SizedBox(height: 24),
                ],
              );
            },
          ),

          // Featured MUAs Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getLocalizedText('featured_muas', languageProvider),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FeaturedMuasScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    _getLocalizedText('view_all', languageProvider),
                    style: TextStyle(
                      color: const Color(0xFFF15E66),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Recent MUAs Section
          Consumer<MuaProvider>(
            builder: (context, muaProvider, child) {
              if (muaProvider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
                    ),
                  ),
                );
              }

              if (muaProvider.muas.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF2D2D2D), const Color(0xFF1A1A1A)]
                          : [const Color(0xFFF8F9FA), const Color(0xFFE9ECEF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF404040)
                          : const Color(0xFFE0E0E0),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.face_retouching_natural,
                        size: 48,
                        color: const Color(0xFFF15E66),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _getLocalizedText('no_muas_yet', languageProvider),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getLocalizedText('be_first_to_join', languageProvider),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[300] : Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/mua-onboarding');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF15E66),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(_getLocalizedText(
                            'become_first_mua', languageProvider)),
                      ),
                    ],
                  ),
                );
              }

              // Show first 6 MUAs in a vertical list
              final displayedMuas = muaProvider.muas.length > 6
                  ? muaProvider.muas.take(6).toList()
                  : muaProvider.muas;

              return Column(
                children: displayedMuas.asMap().entries.map((entry) {
                  final index = entry.key;
                  final mua = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildFeaturedMUACardList(
                      name: mua['full_name'] ?? 'Unknown MUA',
                      specialty:
                          mua['shortBio'] ?? 'Professional makeup artist',
                      rating: (mua['rating'] ?? 0.0).toDouble(),
                      reviews: mua['review_count'] ?? 0,
                      location: mua['location'] ?? 'Location not set',
                      profileImage: mua['profileImage'],
                      portfolio: mua['portfolio'] != null
                          ? List<String>.from(mua['portfolio'])
                          : null,
                      isDark: isDark,
                      isNew: index < 2,
                      isPopular: index < 3,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                MuaProfileScreen(muaData: mua),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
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
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 120, // Make it square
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

  Widget _buildHorizontalActionCard({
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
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
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[500],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingAppointmentCard({
    required String muaName,
    required String service,
    required String date,
    required String time,
    required String location,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFF15E66).withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  muaName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  service,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      size: 12,
                      color: Color(0xFFF15E66),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.access_time_filled,
                      size: 12,
                      color: Color(0xFFF15E66),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFFF15E66).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFFF15E66),
              size: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMUACard({
    required String name,
    required String specialty,
    required double rating,
    required int reviews,
    required String location,
    String? profileImage,
    required bool isDark,
    bool isNew = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            // Avatar
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  profileImage ?? 'assets/images/placeholders/avatar1.jpg',
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      child: Icon(
                        Icons.face_retouching_natural,
                        color: const Color(0xFFF15E66),
                        size: 45,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            // MUA Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      if (isNew)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF15E66),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    specialty,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[300] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 14,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '($reviews reviews)',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedMUACard({
    required String name,
    required String specialty,
    required double rating,
    required int reviews,
    required String location,
    required String price,
    required bool isDark,
    bool isNew = false,
    bool isPopular = false,
    bool isAvailable = false,
  }) {
    // Create MUA data for navigation
    final muaData = {
      'name': name,
      'specialty': specialty,
      'specialties': specialty.split(' & '),
      'rating': rating,
      'reviews': reviews,
      'location': location,
      'price': price,
      'bio':
          'Professional makeup artist with 5+ years of experience in $specialty. Specializing in natural and glamorous looks.',
      'phone': '+31 6 12345678',
      'email': '${name.toLowerCase().replaceAll(' ', '.')}@muamatch.com',
      'isNew': isNew,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
    };

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MuaProfileScreen(muaData: muaData),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Profile Image Placeholder
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF15E66).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      name.split(' ').map((e) => e[0]).join(),
                      style: const TextStyle(
                        color: Color(0xFFF15E66),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isNew == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'NEW',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (isPopular == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF9800),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'POPULAR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (isAvailable == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2196F3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'AVAILABLE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        specialty,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFFD700),
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toString(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '($reviews reviews)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF15E66),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                        const SizedBox(width: 2),
                        Text(
                          location,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showBookingSearchModal(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF15E66),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Book Now',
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
    );
  }

  Widget _buildFeaturedMUACardList({
    required String name,
    required String specialty,
    required double rating,
    required int reviews,
    required String location,
    String? profileImage,
    List<String>? portfolio,
    required bool isDark,
    required bool isNew,
    required bool isPopular,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF15E66).withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isDark
                ? const Color(0xFF404040)
                : const Color(0xFFF15E66).withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Portfolio Image
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                child: portfolio != null && portfolio.isNotEmpty
                    ? Image.asset(
                        portfolio[0],
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFFF15E66).withOpacity(0.2),
                                  const Color(0xFFF15E66).withOpacity(0.05),
                                ],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                name
                                    .split(' ')
                                    .map((e) => e[0])
                                    .join()
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFFF15E66),
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFFF15E66).withOpacity(0.2),
                              const Color(0xFFF15E66).withOpacity(0.05),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            name
                                .split(' ')
                                .map((e) => e[0])
                                .join()
                                .toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFFF15E66),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            // MUA Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isNew)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.auto_awesome,
                                        color: Colors.white, size: 12),
                                    SizedBox(width: 4),
                                    Text(
                                      'NEW',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (isPopular && !isNew)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.local_fire_department,
                                        color: Colors.white, size: 12),
                                    SizedBox(width: 4),
                                    Text(
                                      'HOT',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          specialty,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '($reviews)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 12,
                              color: const Color(0xFFF15E66),
                            ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                location.split(',').first,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[500],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedMUACardCarousel({
    required String name,
    required String specialty,
    required double rating,
    required int reviews,
    required String location,
    String? profileImage,
    List<String>? portfolio,
    required bool isDark,
    required bool isNew,
    required bool isPopular,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF2D2D2D), const Color(0xFF1E1E1E)]
                : [Colors.white, const Color(0xFFFFF5F5)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF15E66).withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isDark
                ? const Color(0xFF404040)
                : const Color(0xFFF15E66).withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: portfolio != null && portfolio.isNotEmpty
                      ? ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24)),
                          child: PageView.builder(
                            itemCount: portfolio.length,
                            itemBuilder: (context, index) {
                              return Image.asset(
                                portfolio[index],
                                width: double.infinity,
                                height: 140,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          const Color(0xFFF15E66)
                                              .withOpacity(0.2),
                                          const Color(0xFFF15E66)
                                              .withOpacity(0.05),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        name
                                            .split(' ')
                                            .map((e) => e[0])
                                            .join()
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFFF15E66),
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFFF15E66).withOpacity(0.2),
                                const Color(0xFFF15E66).withOpacity(0.05),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              name
                                  .split(' ')
                                  .map((e) => e[0])
                                  .join()
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFF15E66),
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      if (isNew)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4CAF50).withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.auto_awesome,
                                  color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text(
                                'NEW',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (isNew && isPopular) const SizedBox(width: 6),
                      if (isPopular)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF9800).withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.local_fire_department,
                                  color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text(
                                'HOT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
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
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    specialty,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Color(0xFFFFD700), size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  rating.toString(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '($reviews)',
                            style: TextStyle(
                              fontSize: 13,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: const Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            location.split(',').first,
                            style: TextStyle(
                              fontSize: 13,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

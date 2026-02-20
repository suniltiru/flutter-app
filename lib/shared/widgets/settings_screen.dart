import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/version_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/client/screens/support_screen.dart';
import '../../features/mua/screens/payments_billing_screen.dart';
import '../../features/mua/screens/promotions_visibility_screen.dart';
import 'privacy_policy_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// Fallback localizations for unsupported languages with multi-language support
class _FallbackLocalizations implements AppLocalizations {
  final String languageCode;

  _FallbackLocalizations([this.languageCode = 'en']);

  String _translate(String key) {
    final translations = {
      'settings': {
        'en': 'Settings',
        'nl': 'Instellingen',
        'de': 'Einstellungen',
        'fr': 'Paramètres',
        'es': 'Configuración'
      },
      'preferences': {
        'en': 'Preferences',
        'nl': 'Voorkeuren',
        'de': 'Einstellungen',
        'fr': 'Préférences',
        'es': 'Preferencias'
      },
      'notifications': {
        'en': 'Notifications',
        'nl': 'Notificaties',
        'de': 'Benachrichtigungen',
        'fr': 'Notifications',
        'es': 'Notificaciones'
      },
      'location': {
        'en': 'Location',
        'nl': 'Locatie',
        'de': 'Standort',
        'fr': 'Localisation',
        'es': 'Ubicación'
      },
      'biometricLogin': {
        'en': 'Biometric Login',
        'nl': 'Biometrische Aanmelding',
        'de': 'Biometrische Anmeldung',
        'fr': 'Connexion Biométrique',
        'es': 'Inicio Biométrico'
      },
      'useFingerprintOrFaceId': {
        'en': 'Use fingerprint or Face ID',
        'nl': 'Gebruik vingerafdruk of Face ID',
        'de': 'Fingerabdruck oder Face ID verwenden',
        'fr': 'Utiliser l\'empreinte digitale ou Face ID',
        'es': 'Usar huella digital o Face ID'
      },
      'searchSettings': {
        'en': 'Search Settings',
        'nl': 'Zoekinstellingen',
        'de': 'Sucheinstellungen',
        'fr': 'Paramètres de Recherche',
        'es': 'Configuración de Búsqueda'
      },
      'searchRadius': {
        'en': 'Search Radius',
        'nl': 'Zoekradius',
        'de': 'Suchradius',
        'fr': 'Rayon de Recherche',
        'es': 'Radio de Búsqueda'
      },
      'maxPrice': {
        'en': 'Maximum Price',
        'nl': 'Maximum Prijs',
        'de': 'Höchstpreis',
        'fr': 'Prix Maximum',
        'es': 'Precio Máximo'
      },
      'account': {
        'en': 'Account',
        'nl': 'Account',
        'de': 'Konto',
        'fr': 'Compte',
        'es': 'Cuenta'
      },
      'selectLanguage': {
        'en': 'Select Language',
        'nl': 'Selecteer Taal',
        'de': 'Sprache Auswählen',
        'fr': 'Sélectionner la Langue',
        'es': 'Seleccionar Idioma'
      },
    };

    return translations[key]?[languageCode] ?? translations[key]?['en'] ?? key;
  }

  @override
  String get settings => _translate('settings');

  @override
  String get preferences => _translate('preferences');

  @override
  String get notifications => _translate('notifications');

  @override
  String get location => _translate('location');

  @override
  String get biometricLogin => _translate('biometricLogin');

  @override
  String get useFingerprintOrFaceId => _translate('useFingerprintOrFaceId');

  @override
  String get searchSettings => _translate('searchSettings');

  @override
  String get searchRadius => _translate('searchRadius');

  @override
  String get maxPrice => _translate('maxPrice');

  @override
  String get account => _translate('account');

  @override
  String get selectLanguage => _translate('selectLanguage');

  // Add other required AppLocalizations methods with English defaults
  @override
  dynamic noSuchMethod(Invocation invocation) => 'Untranslated';
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _biometricEnabled = false;
  String _selectedDistance = '25 km';
  double _maxPrice = 150.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VersionProvider>().initializeVersion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    // Safe l10n with fallback
    final l10n = AppLocalizations.of(context);
    // Create a safe wrapper that returns translated text based on current language
    final safeL10n =
        l10n ?? _FallbackLocalizations(languageProvider.locale.languageCode);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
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
        title: Text(
          safeL10n.settings,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preferences Section
            Text(
              safeL10n.preferences,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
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
                children: [
                  _buildSettingsTile(
                    icon: Icons.notifications_outlined,
                    title: safeL10n.notifications,
                    subtitle: 'Get notified about bookings and updates',
                    trailing: Switch(
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                      activeColor: const Color(0xFFF15E66),
                    ),
                    isDark: isDark,
                  ),
                  _buildDivider(isDark),
                  _buildSettingsTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Switch between light and dark theme',
                    trailing: Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Switch(
                          value: themeProvider.isDarkMode(context),
                          onChanged: (value) {
                            themeProvider.setThemeMode(
                                value ? ThemeMode.dark : ThemeMode.light);
                          },
                          activeColor: const Color(0xFFF15E66),
                        );
                      },
                    ),
                    isDark: isDark,
                  ),
                  _buildDivider(isDark),
                  _buildSettingsTile(
                    icon: Icons.location_on_outlined,
                    title: safeL10n.location,
                    subtitle: 'Allow location access for better service',
                    trailing: Switch(
                      value: _locationEnabled,
                      onChanged: (value) {
                        setState(() {
                          _locationEnabled = value;
                        });
                      },
                      activeColor: const Color(0xFFF15E66),
                    ),
                    isDark: isDark,
                  ),
                  _buildDivider(isDark),
                  _buildSettingsTile(
                    icon: Icons.language_outlined,
                    title: 'Language',
                    subtitle: languageProvider.currentLanguageName,
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onTap: () => _showLanguagePicker(isDark, languageProvider),
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // MUA Business Section - Only show for MUAs
            if (authProvider.accountType == 'mua') ...[
              Text(
                'Business',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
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
                  children: [
                    _buildSettingsTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Payments & Billing',
                      subtitle: 'Manage payout methods and view earnings',
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PaymentsBillingScreen(),
                          ),
                        );
                      },
                      isDark: isDark,
                    ),
                    _buildDivider(isDark),
                    _buildSettingsTile(
                      icon: Icons.trending_up_outlined,
                      title: 'Promotions & Visibility',
                      subtitle: 'Boost your profile and get more bookings',
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const PromotionsVisibilityScreen(),
                          ),
                        );
                      },
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Account Section
            Text(
              safeL10n.account,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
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
                children: [
                  _buildSettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'Read our privacy policy',
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const PrivacyPolicyScreen(),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            var tween = Tween(begin: begin, end: end).chain(
                              CurveTween(curve: curve),
                            );

                            return SlideTransition(
                              position: animation.drive(tween),
                              child: child,
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 300),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildDivider(isDark),
                  _buildSettingsTile(
                    icon: Icons.help_outline_outlined,
                    title: 'Help & Support',
                    subtitle: 'Get help or contact support',
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SupportScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildDivider(isDark),
                  Consumer<VersionProvider>(
                    builder: (context, versionProvider, child) {
                      return _buildSettingsTile(
                        icon: Icons.info_outline,
                        title: 'About',
                        subtitle:
                            'Version ${versionProvider.currentVersion} (${versionProvider.buildNumber})',
                        trailing: versionProvider.isUpdateAvailable
                            ? Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF15E66),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.new_releases,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              )
                            : null,
                        onTap: versionProvider.isUpdateAvailable
                            ? () => _showUpdateDialog(isDark, versionProvider)
                            : null,
                        isDark: isDark,
                      );
                    },
                  ),
                  _buildDivider(isDark),
                  _buildSettingsTile(
                    icon: Icons.logout_outlined,
                    title: 'Sign Out',
                    subtitle: 'Sign out of your account',
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onTap: () => _showSignOutDialog(isDark),
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // Delete Account - Subtiel onderaan
            const SizedBox(height: 24),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: TextButton(
                  onPressed: () => _showDeleteAccountDialog(isDark),
                  child: Text(
                    'Delete Account',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[500] : Colors.grey[600],
                      decoration: TextDecoration.underline,
                      decorationColor:
                          isDark ? Colors.grey[500] : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    required bool isDark,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: textColor ?? (isDark ? Colors.grey[300] : Colors.grey[700]),
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? (isDark ? Colors.white : Colors.black87),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? Colors.grey[800] : Colors.grey[200],
      indent: 56,
    );
  }

  void _showLanguagePicker(bool isDark, LanguageProvider languageProvider) {
    final l10n = AppLocalizations.of(context);
    final safeL10n =
        l10n ?? _FallbackLocalizations(languageProvider.locale.languageCode);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                safeL10n.selectLanguage,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            ...[
              {'name': 'English', 'locale': const Locale('en', '')},
              {'name': 'Nederlands', 'locale': const Locale('nl', '')},
              {'name': 'Deutsch', 'locale': const Locale('de', '')},
              {'name': 'Français', 'locale': const Locale('fr', '')},
              {'name': 'Español', 'locale': const Locale('es', '')},
            ].map(
              (language) => ListTile(
                title: Text(
                  language['name'] as String,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                trailing: languageProvider.locale.languageCode ==
                        (language['locale'] as Locale).languageCode
                    ? Icon(Icons.check, color: const Color(0xFFF15E66))
                    : null,
                onTap: () {
                  languageProvider.setLanguage(language['locale'] as Locale);
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDistancePicker(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Select Search Radius',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            ...['10 km', '25 km', '50 km', '100 km'].map(
              (distance) => ListTile(
                title: Text(
                  distance,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                trailing: _selectedDistance == distance
                    ? Icon(Icons.check, color: const Color(0xFFF15E66))
                    : null,
                onTap: () {
                  setState(() {
                    _selectedDistance = distance;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showPricePicker(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Max Price',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '€${_maxPrice.toInt()}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFF15E66),
              ),
            ),
            Slider(
              value: _maxPrice,
              min: 50,
              max: 300,
              divisions: 25,
              activeColor: const Color(0xFFF15E66),
              onChanged: (value) {
                setState(() {
                  _maxPrice = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Done',
              style: TextStyle(
                color: const Color(0xFFF15E66),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignOut() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();

      if (mounted) {
        // Navigate to welcome screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSignOutDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Sign Out',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[600],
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
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _handleSignOut();
            },
            child: Text(
              'Sign Out',
              style: TextStyle(
                color: Colors.red[400],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Delete Account',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to permanently delete your account?',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This action cannot be undone. All your data, bookings, and profile information will be permanently removed.',
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[500],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_outlined,
                    color: Colors.red[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Warning: This will permanently delete all your account data.',
                      style: TextStyle(
                        color: Colors.red[600],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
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
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showFinalDeleteConfirmation(isDark);
            },
            child: Text(
              'Continue',
              style: TextStyle(
                color: Colors.red[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFinalDeleteConfirmation(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.red[600],
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Final Confirmation',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type "DELETE" to confirm account deletion:',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[400]!),
              ),
              child: TextField(
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: 'Type DELETE here',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  // You can add validation logic here
                },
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
          TextButton(
            onPressed: () {
              // Handle account deletion
              Navigator.pop(context);
              Navigator.pop(context); // Go back to settings
              Navigator.pop(context); // Go back to home
              // Add account deletion logic here
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Account deleted successfully'),
                  backgroundColor: Colors.red[600],
                ),
              );
            },
            child: Text(
              'Delete Account',
              style: TextStyle(
                color: Colors.red[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUpdateDialog(bool isDark, VersionProvider versionProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Row(
          children: [
            Icon(
              Icons.new_releases,
              color: const Color(0xFFF15E66),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Update Available',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version ${versionProvider.latestVersion} is available!',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            if (versionProvider.releaseNotes != null) ...[
              Text(
                'Release Notes:',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  versionProvider.releaseNotes!,
                  style: TextStyle(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              versionProvider.markUpdateAsSeen();
              Navigator.pop(context);
            },
            child: Text(
              'Later',
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Temporarily disabled for iOS without CocoaPods
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Download feature temporarily disabled'),
                  backgroundColor: Colors.orange[600],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
              foregroundColor: Colors.white,
            ),
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }
}

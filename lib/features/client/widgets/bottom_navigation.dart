import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  // Localization helper for bottom navigation
  String _getLocalizedText(String key, BuildContext context) {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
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
      case 'explore':
        switch (lang) {
          case 'nl':
            return 'Ontdekken';
          case 'de':
            return 'Entdecken';
          case 'fr':
            return 'Explorer';
          case 'es':
            return 'Explorar';
          default:
            return 'Explore';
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
      case 'chat':
        switch (lang) {
          case 'nl':
            return 'Chat';
          case 'de':
            return 'Chat';
          case 'fr':
            return 'Chat';
          case 'es':
            return 'Chat';
          default:
            return 'Chat';
        }
      case 'profile':
        switch (lang) {
          case 'nl':
            return 'Profiel';
          case 'de':
            return 'Profil';
          case 'fr':
            return 'Profil';
          case 'es':
            return 'Perfil';
          default:
            return 'Profile';
        }
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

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
                    icon: 'home',
                    label: _getLocalizedText('home', context),
                    index: 0,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: 'fav',
                    label: _getLocalizedText('explore', context),
                    index: 1,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: 'agenda',
                    label: _getLocalizedText('bookings', context),
                    index: 2,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: 'chat',
                    label: _getLocalizedText('chat', context),
                    index: 3,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    icon: 'profile',
                    label: _getLocalizedText('profile', context),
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
    required String icon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Container without Background
            Container(
              width: 40,
              height: 40,
              child: Center(
                child: SvgPicture.asset(
                  isSelected
                      ? 'assets/nav-icons/$icon-selected.svg'
                      : 'assets/nav-icons/$icon.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    isSelected
                        ? const Color(0xFFF15E66)
                        : isDark
                            ? Colors.grey[300]!
                            : Colors.grey[700]!,
                    BlendMode.srcIn,
                  ),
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
}

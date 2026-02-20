import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../mua/screens/mua_dashboard_screen.dart';
import '../../mua/screens/mua_onboarding_wizard_screen.dart';
import '../../client/screens/main_screen.dart';
import '../../client/screens/client_onboarding_screen.dart';

class AccountTypeSelectionScreen extends StatelessWidget {
  const AccountTypeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFFF0F0).withOpacity(0.4),
                    const Color(0xFFFFF8F8).withOpacity(0.2),
                    Colors.white,
                  ],
                  stops: const [0.0, 0.3, 0.6],
                ),
          color: isDark ? const Color(0xFF121212) : Colors.white,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // MUA Match Logo - moved slightly up
                  SvgPicture.asset(
                    isDark
                        ? 'assets/images/mm-logo-dark.svg'
                        : 'assets/images/mm-logo.svg',
                    width: 112,
                    height: 112,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 36),

                  // Welcome text - title only, no emoji
                  Text(
                    'Welcome to MUA Match!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 9),

                  // Subtitle - premium and minimal
                  Text(
                    'Choose your role on MUA Match',
                    style: TextStyle(
                      fontSize: 16,
                      color:
                          isDark ? Colors.grey[400] : const Color(0xFF5A5766),
                      height: 1.3,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Subtile divider line
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 20),
                    height: 1,
                    color: isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.black.withOpacity(0.04),
                  ),

                  // Client button - neutral warm grey
                  _buildAccountTypeButton(
                    context: context,
                    isDark: isDark,
                    icon: Icons.person_outline,
                    title: 'Client',
                    description: 'Find and book makeup artists',
                    isNeutral: true,
                    onTap: () async {
                      await authProvider.updateUserType('client');
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ClientOnboardingScreen()),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 7),

                  // MUA button - brand red
                  _buildAccountTypeButton(
                    context: context,
                    isDark: isDark,
                    icon: Icons.brush_outlined,
                    title: 'Makeup Artist',
                    description: 'Showcase your work and get bookings',
                    isNeutral: false,
                    onTap: () async {
                      await authProvider.updateUserType('mua');
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const MUAOnboardingWizardScreen(),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountTypeButton({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required String title,
    required String description,
    required bool isNeutral,
    required VoidCallback onTap,
  }) {
    // Determine icon background color based on tile type
    final Color iconBackgroundColor = isNeutral
        ? (isDark
            ? const Color(0xFF3A3A3A)
            : const Color(0xFFE8E0F0)) // Less pastel, more lila tint for client
        : const Color(0xFFF15E66);

    final Color iconColor = isNeutral
        ? (isDark
            ? Colors.grey[400]!
            : const Color(0xFF241A2E)) // 10-15% darker icon for client
        : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : const Color(0xFFF0F0F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
                spreadRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon container - solid color, no glow for neutral, minimal glow for red
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isNeutral
                      ? null
                      : [
                          BoxShadow(
                            color: iconBackgroundColor.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                            spreadRadius: 0,
                          ),
                        ],
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 18),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            isDark ? Colors.grey[400] : const Color(0xFF6A6676),
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Arrow - smaller, thinner, lighter
              Icon(
                Icons.arrow_forward_ios,
                color: isDark ? Colors.grey[600] : const Color(0xFFC0C0C0),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

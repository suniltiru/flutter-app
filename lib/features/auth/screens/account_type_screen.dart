import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../client/screens/main_screen.dart';
import '../../mua/screens/mua_dashboard_screen.dart';

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  String? _selectedAccountType;

  Future<void> _handleContinue() async {
    if (_selectedAccountType != null) {
      setState(() {});

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Update user account type
      await authProvider.updateUserType(_selectedAccountType!);

      if (mounted) {
        if (_selectedAccountType == 'makeup_artist') {
          // Navigate directly to MUA dashboard screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MUADashboardScreen()),
          );
        } else {
          // Navigate directly to client home screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        }
      }

      setState(() {});
    }
  }

  Widget _buildAccountOption({
    required String title,
    required String subtitle,
    required String icon,
    required String value,
    required bool isSelected,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedAccountType = value;
          });
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFF15E66).withOpacity(0.15),
                      const Color(0xFFE55A5A).withOpacity(0.1),
                    ],
                  )
                : null,
            color: !isSelected
                ? (isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.7))
                : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFF15E66)
                  : isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey[300]!,
              width: isSelected ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFFF15E66).withOpacity(0.25)
                    : Colors.black.withOpacity(0.06),
                blurRadius: isSelected ? 15 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon with colorful background
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [
                            const Color(0xFFF15E66).withOpacity(0.15),
                            const Color(0xFFE55A5A).withOpacity(0.15),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFF15E66).withOpacity(0.3)
                        : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFFF15E66).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: value == 'makeup_artist'
                      ? Icon(
                          Icons.brush_rounded,
                          size: 36,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFFF15E66),
                        )
                      : Icon(
                          Icons.person_rounded,
                          size: 36,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFFF15E66),
                        ),
                ),
              ),
              const SizedBox(width: 20),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Selection indicator
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFF15E66)
                        : Colors.grey[400]!,
                    width: 2,
                  ),
                  color: isSelected
                      ? const Color(0xFFF15E66).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: isSelected
                    ? Container(
                        margin: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF15E66),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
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
        child: SafeArea(
        child: Column(
          children: [
            // Content area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // Progress indicator
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF15E66),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey[700]
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 200.ms).slideX(),

                      const SizedBox(height: 40),

                      // Header
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF15E66).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFF15E66).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Account Type',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFF15E66),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Choose Your Role',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Select how you\'ll be using MUA Match',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 300.ms)
                          .slideY(),

                      const SizedBox(height: 40),

                      // Account options
                      // Makeup Artist Option
                      _buildAccountOption(
                        title: 'Makeup Artist',
                        subtitle:
                            'I provide makeup services and want to connect with clients',
                        icon: 'assets/onboarding/boarding1.svg',
                        value: 'makeup_artist',
                        isSelected: _selectedAccountType == 'makeup_artist',
                        isDark: isDark,
                      )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 300.ms)
                          .slideX(begin: -0.1, end: 0),

                      const SizedBox(height: 20),

                      // Client Option
                      _buildAccountOption(
                        title: 'Client',
                        subtitle:
                            'I\'m looking for professional makeup services',
                        icon: 'assets/onboarding/boarding2.svg',
                        value: 'client',
                        isSelected: _selectedAccountType == 'client',
                        isDark: isDark,
                      )
                          .animate()
                          .fadeIn(delay: 300.ms, duration: 300.ms)
                          .slideX(begin: 0.1, end: 0),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            // Continue button at bottom (same style as other screens)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _selectedAccountType != null && !authProvider.isLoading
                          ? _handleContinue
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        isDark ? Colors.grey[800] : Colors.grey[300],
                    disabledForegroundColor:
                        isDark ? Colors.grey[600] : Colors.grey[500],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: authProvider.isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

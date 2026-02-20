import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentStep = 0;
  bool _dontShowAgain = false;
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Find Your Perfect Makeup Artist',
      'description':
          'Browse through verified makeup artists, view their portfolios, read reviews, and book appointments that fit your schedule. Find the perfect match for your special occasion!',
      'icon': 'assets/onboarding/boarding1.svg',
    },
    {
      'title': 'Book Appointments Easily',
      'description':
          'Choose your preferred date and time, see real-time availability, and book instantly. Receive instant confirmations and manage all your appointments in one place. Simple, fast, and reliable!',
      'icon': 'assets/onboarding/boarding2.svg',
    },
    {
      'title': 'Stay Connected',
      'description':
          'Chat directly with your makeup artist to discuss details, ask questions, or make special requests. Get instant responses and ensure everything is perfect for your appointment. Communication made easy!',
      'icon': 'assets/onboarding/boarding3.svg',
    },
  ];

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.setOnboardingCompleted(_dontShowAgain);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const WelcomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    }
  }

  Widget _buildStepContent(Map<String, dynamic> step) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        top: 60,
        left: 24,
        right: 24,
        bottom: 20,
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),

          // Welcome Header
          Column(
            children: [
              SvgPicture.asset(
                isDark
                    ? 'assets/images/mm-logo-dark.svg'
                    : 'assets/images/mm-logo.svg',
                width: isTablet ? 100 : 80,
                height: isTablet ? 100 : 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to',
                style: TextStyle(
                  fontSize: isTablet ? 20 : 18,
                  color: isDark
                      ? Colors.grey[300]
                      : const Color(0xFF666666),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'MUA MATCH',
                style: TextStyle(
                  fontSize: isTablet ? 36 : 32,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? Colors.white
                      : const Color(0xFF1A1A1A),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Illustration
          Container(
            width: isTablet ? 350 : 250,
            height: isTablet ? 250 : 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SvgPicture.asset(
                step['icon'],
                width: isTablet ? 350 : 250,
                height: isTablet ? 250 : 180,
                fit: BoxFit.cover,
                placeholderBuilder: (context) => Container(
                  width: isTablet ? 350 : 250,
                  height: isTablet ? 250 : 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFF15E66),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Main Title
          Text(
            step['title'],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 28 : 24,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? Colors.white
                  : const Color(0xFF1A1A1A),
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 12),

          // Description
          Text(
            step['description'],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 17 : 15,
              color: isDark
                  ? Colors.grey[300]
                  : const Color(0xFF666666),
              height: 1.6,
              fontWeight: FontWeight.normal,
            ),
          ),

        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1A1A1A),
                    const Color(0xFF2D1B1B),
                    const Color(0xFF1A1A1A)
                  ]
                : [
                    const Color(0xFFFFFFFF),
                    const Color(0xFFFFF8F8),
                    const Color(0xFFFFF0F0),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top row with "Don't show again" on the last step
              if (_currentStep == _steps.length - 1)
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 4,
                    left: 24,
                    right: 24,
                    bottom: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _dontShowAgain = !_dontShowAgain;
                          });
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _dontShowAgain
                                    ? const Color(0xFFF15E66)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _dontShowAgain
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? (Colors.grey[600] ?? Colors.grey)
                                          : const Color(0xFFCCCCCC)),
                                  width: 2,
                                ),
                              ),
                              child: _dontShowAgain
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Don\'t show again',
                              style: TextStyle(
                                fontSize: isTablet ? 16 : 14,
                                color: isDark
                                    ? Colors.grey[300]
                                    : const Color(0xFF666666),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Step content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const PageScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentStep = index;
                    });
                  },
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    return _buildStepContent(_steps[index]);
                  },
                ),
              ),

              // Pagination dots - Always visible between content and button
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _steps.length,
                    (index) => Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == _currentStep
                            ? (isDark ? Colors.white : const Color(0xFF333333))
                            : (isDark ? Colors.grey[600] : const Color(0xFFCCCCCC)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),

              // Next Button - Fixed at bottom
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor:
                          const Color(0xFFF15E66).withOpacity(0.3),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentStep == _steps.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          size: 20,
                        ),
                      ],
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

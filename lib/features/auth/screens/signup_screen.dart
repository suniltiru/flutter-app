import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'dart:io' show Platform;
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';
import 'welcome_screen.dart';
import 'auth_wrapper_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  late AnimationController _logoController;
  late AnimationController _formController;
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _logoScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _logoRotation = Tween<double>(
      begin: -0.2,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutBack,
    ));

    _formController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _formFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOut,
    ));

    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutCubic,
    ));

    _startAnimations();
  }

  void _startAnimations() async {
    await _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    await _formController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _logoController.dispose();
    _formController.dispose();
    super.dispose();
  }

  void _goBack() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const WelcomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the terms and conditions'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signup(
        _emailController.text.trim(),
        _passwordController.text,
        _emailController.text
            .trim()
            .split('@')[0], // Use email prefix as default username
      );

      if (mounted) {
        if (success) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  VerifyEmailScreen(
                email: _emailController.text.trim(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Signup failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Signup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleGoogleSignup() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Google signup
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google signup successful!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to auth wrapper to check account type
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const AuthWrapperScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google signup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleAppleSignup() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Apple signup
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Apple signup successful!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to auth wrapper to check account type
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const AuthWrapperScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Apple signup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showTermsAndConditions(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      Icons.description_outlined,
                      color: const Color(0xFFF15E66),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTermsSection(
                        'Account Terms',
                        'By creating an account on MUA Match, you agree to the following:\n\n'
                            '• You must be at least 18 years old to use this service\n'
                            '• You are responsible for maintaining the security of your account\n'
                            '• You agree to provide accurate and complete information\n'
                            '• One person may not maintain more than one account',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Service Usage',
                        '• MUA Match connects clients with makeup artists (MUAs)\n'
                            '• We do not guarantee the availability of any MUA\n'
                            '• Bookings are subject to MUA confirmation\n'
                            '• You agree to treat all users with respect',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Payments',
                        '• A deposit of 20% is required to secure bookings\n'
                            '• A platform service fee of €2.50 applies to each booking\n'
                            '• Remaining payments are arranged directly with the MUA\n'
                            '• Refund policies vary by MUA and booking type',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Cancellation Policy',
                        '• Cancellations must be made at least 24 hours in advance\n'
                            '• Late cancellations may result in loss of deposit\n'
                            '• No-shows will forfeit the full deposit amount\n'
                            '• MUAs may have additional cancellation policies',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Privacy & Data',
                        '• Your personal information is protected according to our Privacy Policy\n'
                            '• We do not share your data with third parties without consent\n'
                            '• You can request deletion of your data at any time\n'
                            '• We use cookies to improve your experience',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Liability',
                        '• MUA Match acts as a platform connecting clients and MUAs\n'
                            '• We are not responsible for the quality of services provided\n'
                            '• Disputes should be resolved directly with the MUA\n'
                            '• For assistance, contact our support team',
                        isDark,
                      ),
                      const SizedBox(height: 32),
                      // Last updated date
                      Center(
                        child: Text(
                          'Last updated: December 2025',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTermsSection(String title, String content, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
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
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () {
            _goBack();
          },
        ),
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          // Swipe right to go back
          if (details.primaryVelocity != null && details.primaryVelocity! > 0) {
            _goBack();
          }
        },
        child: Container(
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
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 400 : double.infinity,
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isTablet ? 32.0 : 24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),

                          // Logo
                          AnimatedBuilder(
                            animation: _logoController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _logoScale.value,
                                child: Transform.rotate(
                                  angle: _logoRotation.value,
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(30),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          const Color(0xFFF15E66),
                                          const Color(0xFFF15E66)
                                              .withOpacity(0.8),
                                          const Color(0xFFE53E3E),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFF15E66)
                                              .withOpacity(0.4),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                        ),
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      margin: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(26),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.2),
                                            Colors.white.withOpacity(0.1),
                                          ],
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: SvgPicture.asset(
                                          'assets/images/mm-logo.svg',
                                          width: 70,
                                          height: 70,
                                          placeholderBuilder: (context) =>
                                              Container(
                                            width: 70,
                                            height: 70,
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.white.withOpacity(0.3),
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 40),

                          // Create Account Title
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: isTablet ? 36 : 32,
                                      fontWeight: FontWeight.w900,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF1A202C),
                                      letterSpacing: -0.5,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.1),
                                          offset: const Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 12),

                          // Subtitle
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Text(
                                    'Sign up to get started',
                                    style: TextStyle(
                                      fontSize: isTablet ? 18 : 16,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : const Color(0xFF4A5568),
                                      letterSpacing: 0.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 40),

                          // Email Field
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: _buildEmailField(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // Password Field
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: _buildPasswordField(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // Confirm Password Field
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: _buildConfirmPasswordField(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // Terms and Conditions
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: _agreeToTerms,
                                        onChanged: (value) {
                                          setState(() {
                                            _agreeToTerms = value ?? false;
                                          });
                                        },
                                        activeColor: const Color(0xFFF15E66),
                                      ),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.grey[300]
                                                  : const Color(0xFF666666),
                                              fontSize: 14,
                                            ),
                                            children: [
                                              const TextSpan(
                                                  text: 'I agree to the '),
                                              TextSpan(
                                                text: 'Terms and Conditions',
                                                style: TextStyle(
                                                  color:
                                                      const Color(0xFFF15E66),
                                                  fontWeight: FontWeight.bold,
                                                  decoration:
                                                      TextDecoration.underline,
                                                  decorationColor:
                                                      const Color(0xFFF15E66),
                                                ),
                                                recognizer:
                                                    TapGestureRecognizer()
                                                      ..onTap = () {
                                                        _showTermsAndConditions(
                                                            context, isDark);
                                                      },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // Signup Button
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _handleSignup,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFF15E66),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                        ),
                                        elevation: 8,
                                        shadowColor: const Color(0xFFF15E66)
                                            .withOpacity(0.3),
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Create Account',
                                                  style: TextStyle(
                                                    fontSize:
                                                        isTablet ? 18 : 16,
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
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // Login Link
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Already have an account? ',
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.grey[400]
                                              : const Color(0xFF666666),
                                          fontSize: 14,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pushReplacement(
                                            PageRouteBuilder(
                                              pageBuilder: (context, animation,
                                                      secondaryAnimation) =>
                                                  const LoginScreen(),
                                              transitionsBuilder: (context,
                                                  animation,
                                                  secondaryAnimation,
                                                  child) {
                                                return FadeTransition(
                                                    opacity: animation,
                                                    child: child);
                                              },
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Sign In',
                                          style: TextStyle(
                                            color: Color(0xFFF15E66),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // Divider
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          color: Colors.grey[300],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Text(
                                          'or continue with',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          color: Colors.grey[300],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // Social Login Buttons
                          AnimatedBuilder(
                            animation: _formController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _formFade,
                                child: SlideTransition(
                                  position: _formSlide,
                                  child: Row(
                                    children: [
                                      // Google Login
                                      Expanded(
                                        child: SizedBox(
                                          height: 56,
                                          child: OutlinedButton.icon(
                                            onPressed: _handleGoogleSignup,
                                            icon: SvgPicture.asset(
                                              'assets/images/google-logo.svg',
                                              width: 20,
                                              height: 20,
                                              placeholderBuilder: (context) =>
                                                  Container(
                                                width: 20,
                                                height: 20,
                                                color: Colors.grey[300],
                                              ),
                                            ),
                                            label: Text(
                                              'Google',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? Colors.white
                                                    : const Color(0xFF333333),
                                              ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              side: BorderSide(
                                                color: isDark
                                                    ? Colors.grey[700]!
                                                    : const Color(0xFFE0E0E0),
                                                width: 1.5,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              backgroundColor: isDark
                                                  ? const Color(0xFF1E1E1E)
                                                  : Colors.white,
                                              foregroundColor: isDark
                                                  ? Colors.white
                                                  : const Color(0xFF333333),
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Apple Login - Only show on iOS
                                      if (Platform.isIOS) ...[
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: SizedBox(
                                            height: 56,
                                            child: OutlinedButton.icon(
                                              onPressed: _handleAppleSignup,
                                              icon: SvgPicture.asset(
                                                'assets/images/apple-logo.svg',
                                                width: 20,
                                                height: 20,
                                                colorFilter: ColorFilter.mode(
                                                  isDark ? Colors.white : Colors.black,
                                                  BlendMode.srcIn,
                                                ),
                                                placeholderBuilder: (context) =>
                                                    Container(
                                                  width: 20,
                                                  height: 20,
                                                  color: Colors.grey[300],
                                                ),
                                              ),
                                              label: Text(
                                                'Apple',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white
                                                      : const Color(0xFF333333),
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(
                                                  color: isDark
                                                      ? Colors.grey[700]!
                                                      : const Color(0xFFE0E0E0),
                                                  width: 1.5,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                backgroundColor: isDark
                                                    ? const Color(0xFF1E1E1E)
                                                    : Colors.white,
                                                foregroundColor: isDark
                                                    ? Colors.white
                                                    : const Color(0xFF333333),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofocus: true,
      style:
          TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: 'Email',
        labelStyle: TextStyle(
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        prefixIcon: Icon(Icons.email_outlined,
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        filled: true,
        fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF404040) : const Color(0xFFE0E0E0),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.next,
      style:
          TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: 'Password',
        labelStyle: TextStyle(
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        prefixIcon: Icon(Icons.lock_outline,
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF),
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF404040) : const Color(0xFFE0E0E0),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      textInputAction: TextInputAction.done,
      style:
          TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        labelStyle: TextStyle(
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        prefixIcon: Icon(Icons.lock_outline,
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
            color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF),
          ),
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF404040) : const Color(0xFFE0E0E0),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password';
        }
        if (value != _passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }
}

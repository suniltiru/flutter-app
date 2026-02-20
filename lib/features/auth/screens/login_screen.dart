import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'dart:io' show Platform;
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../client/screens/main_screen.dart';
import 'reset_password_screen.dart';
import 'welcome_screen.dart';
import 'auth_wrapper_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailOrUsernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  late AnimationController _shakeController;
  late AnimationController _logoController;
  late AnimationController _formController;
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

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
    _emailOrUsernameController.dispose();
    _passwordController.dispose();
    _shakeController.dispose();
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
        transitionDuration: const Duration(milliseconds: 50),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.login(
        _emailOrUsernameController.text.trim(),
        _passwordController.text,
      );

      if (authProvider.isLoggedIn) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const AuthWrapperScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 50),
            ),
          );
        }
      } else {
        if (mounted) {
          _shakeController.forward().then((_) {
            _shakeController.reset();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Invalid email/username or password'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _shakeController.forward().then((_) {
          _shakeController.reset();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: $e'),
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

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Google login
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google login successful!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to home screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google login failed: $e'),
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

  Future<void> _handleAppleLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Apple login
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Apple login successful!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to home screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Apple login failed: $e'),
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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;

    return Scaffold(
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
            child: Stack(
              children: [
                // Back button
                Positioned(
                  top: 8,
                  left: 8,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: isDark ? Colors.white : const Color(0xFF1A202C),
                    ),
                    onPressed: _goBack,
                  ),
                ),
                // Main content
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTablet ? 400 : double.infinity,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isTablet ? 32.0 : 24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 10),

                            // Logo
                            AnimatedBuilder(
                              animation: _logoController,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _logoScale.value,
                                  child: Transform.rotate(
                                    angle: _logoRotation.value,
                                    child: Container(
                                      width: 100,
                                      height: 100,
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
                                            color:
                                                Colors.black.withOpacity(0.1),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Container(
                                        margin: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(26),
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
                                          padding: const EdgeInsets.all(18),
                                          child: SvgPicture.asset(
                                            'assets/images/mm-logo.svg',
                                            width: 60,
                                            height: 60,
                                            placeholderBuilder: (context) =>
                                                Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.3),
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                              ),
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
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

                            const SizedBox(height: 30),

                            // Welcome Back Title
                            AnimatedBuilder(
                              animation: _formController,
                              builder: (context, child) {
                                return FadeTransition(
                                  opacity: _formFade,
                                  child: SlideTransition(
                                    position: _formSlide,
                                    child: Text(
                                      'Welcome Back',
                                      style: TextStyle(
                                        fontSize: isTablet ? 36 : 32,
                                        fontWeight: FontWeight.w900,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF1A202C),
                                        letterSpacing: -0.5,
                                        shadows: [
                                          Shadow(
                                            color:
                                                Colors.black.withOpacity(0.1),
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
                                      'Sign in to continue',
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

                            const SizedBox(height: 30),

                            // Email Field
                            AnimatedBuilder(
                              animation: _formController,
                              builder: (context, child) {
                                return FadeTransition(
                                  opacity: _formFade,
                                  child: SlideTransition(
                                    position: _formSlide,
                                    child: _buildEmailOrUsernameField(),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 16),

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

                            const SizedBox(height: 16),

                            // Remember Me & Forgot Password
                            AnimatedBuilder(
                              animation: _formController,
                              builder: (context, child) {
                                return FadeTransition(
                                  opacity: _formFade,
                                  child: SlideTransition(
                                    position: _formSlide,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Checkbox(
                                              value: _rememberMe,
                                              onChanged: (value) {
                                                setState(() {
                                                  _rememberMe = value ?? false;
                                                });
                                              },
                                              activeColor:
                                                  const Color(0xFFF15E66),
                                            ),
                                            Text(
                                              'Remember me',
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.grey[300]
                                                    : const Color(0xFF666666),
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const ResetPasswordScreen(),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            'Forgot Password?',
                                            style: TextStyle(
                                              color: Color(0xFFF15E66),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 24),

                            // Login Button
                            AnimatedBuilder(
                              animation: _formController,
                              builder: (context, child) {
                                return FadeTransition(
                                  opacity: _formFade,
                                  child: SlideTransition(
                                    position: _formSlide,
                                    child: AnimatedBuilder(
                                      animation: _shakeController,
                                      builder: (context, child) {
                                        return Transform.translate(
                                          offset: Offset(
                                              _shakeController.value * 10, 0),
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: 56,
                                            child: Semantics(
                                              label: 'Sign in button',
                                              hint:
                                                  'Tap to sign in to your account',
                                              button: true,
                                              child: ElevatedButton(
                                                onPressed: _isLoading
                                                    ? null
                                                    : _handleLogin,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      const Color(0xFFF15E66),
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            28),
                                                  ),
                                                  elevation: 8,
                                                  shadowColor:
                                                      const Color(0xFFF15E66)
                                                          .withOpacity(0.3),
                                                ),
                                                child: _isLoading
                                                    ? const SizedBox(
                                                        width: 20,
                                                        height: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            'Sign In',
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                          SizedBox(width: 8),
                                                          Icon(
                                                              Icons
                                                                  .arrow_forward,
                                                              size: 20),
                                                        ],
                                                      ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 24),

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

                            const SizedBox(height: 24),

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
                                              onPressed: _handleGoogleLogin,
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
                                                onPressed: _handleAppleLogin,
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
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailOrUsernameField() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Semantics(
      label: 'Email or username input field',
      hint: 'Enter your email address or username to sign in',
      textField: true,
      child: TextFormField(
        controller: _emailOrUsernameController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofocus: true,
        style: TextStyle(
            fontSize: 16, color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          labelText: 'Email or Username',
          hintText: 'Enter your email or username',
          labelStyle: TextStyle(
              color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
          hintStyle: TextStyle(
              color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
          prefixIcon: Icon(Icons.person_outline,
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
            return 'Please enter your email or username';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Semantics(
      label: 'Password input field',
      hint: 'Enter your password to sign in',
      textField: true,
      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _handleLogin(),
        style: TextStyle(
            fontSize: 16, color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          labelText: 'Password',
          hintText: 'Enter your password',
          labelStyle: TextStyle(
              color: isDark ? Colors.grey[300] : const Color(0xFF9CA3AF)),
          hintStyle: TextStyle(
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
      ),
    );
  }
}

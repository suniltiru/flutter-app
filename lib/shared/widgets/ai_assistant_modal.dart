import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/theme_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AIAssistantModal extends StatefulWidget {
  const AIAssistantModal({super.key});

  @override
  State<AIAssistantModal> createState() => _AIAssistantModalState();
}

class _AIAssistantModalState extends State<AIAssistantModal>
    with TickerProviderStateMixin {
  int _currentStep = 1;
  final int _totalSteps = 5;

  // Animation controllers
  late AnimationController _slideController;
  late AnimationController _progressController;
  late AnimationController _matchingController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  // Wizard data
  DateTime? _selectedDate;
  String _selectedCountry = 'Nederland'; // Default to Netherlands
  String _selectedCity = '';
  String _citySearchQuery = '';
  List<String> _filteredCities = [];
  Set<String> _selectedLooks = {};
  bool _wantsHairstyling = false;
  String _locationPreference =
      'doesn\'t matter'; // 'yes', 'no', 'doesn\'t matter'
  File? _uploadedPhoto;
  bool _isSubmitting = false;
  bool _isMatching = false;
  bool _showSuccess = false;

  final List<String> _countries = [
    'Nederland',
    'België',
    'Duitsland',
    'Frankrijk',
    'Verenigd Koninkrijk'
  ];
  final List<String> _cities = [
    'Amsterdam',
    'Rotterdam',
    'Utrecht',
    'Den Haag',
    'Eindhoven',
    'Tilburg',
    'Groningen',
    'Almere',
    'Breda',
    'Nijmegen',
    'Antwerpen',
    'Brussel',
    'Gent',
    'Brugge',
    'Berlijn',
    'München',
    'Hamburg',
    'Parijs',
    'Lyon',
    'Marseille',
    'Londen',
    'Manchester',
    'Birmingham'
  ];
  final List<Map<String, dynamic>> _lookTypes = [
    {
      'name': 'Full Glam',
      'description': 'Bold and dramatic makeup',
      'icon': Icons.flash_on,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Soft/Natural Glam',
      'description': 'Elegant and polished look',
      'icon': Icons.auto_awesome,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Bridal',
      'description': 'Timeless and romantic for weddings',
      'icon': Icons.favorite,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Photoshoot',
      'description': 'Camera-ready professional look',
      'icon': Icons.camera_alt,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Festival',
      'description': 'Vibrant and playful colors',
      'icon': Icons.palette,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Special Effects',
      'description': 'Artistic and avant-garde style',
      'icon': Icons.brush,
      'color': const Color(0xFFF15E66),
    },
    {
      'name': 'Dark Skin',
      'description': 'Specialized for darker skin tones',
      'icon': Icons.face,
      'color': const Color(0xFFF15E66),
    },
  ];

  // Step content data
  final List<Map<String, String>> _stepContent = [
    {
      'title': 'When is your glam day?',
      'subtitle': 'Select date & location ✨',
    },
    {
      'title': 'What kind of look are you going for?',
      'subtitle': 'Choose one or more styles that match your vision 💄',
    },
    {
      'title': 'Extra services',
      'subtitle': 'Tell us about additional services you\'d like 📋',
    },
    {
      'title': 'Upload inspiration photo',
      'subtitle': 'Show us your dream look (optional) 📸',
    },
    {
      'title': 'Review & Find Your Perfect MUA',
      'subtitle': 'Check your details and let us work our magic ✨',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _matchingController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    // Start initial animations
    _slideController.forward();
    _progressController.animateTo(_currentStep / _totalSteps);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _progressController.dispose();
    _matchingController.dispose();
    super.dispose();
  }

  Future<void> _nextStep() async {
    if (_currentStep < _totalSteps) {
      // Slide out current step
      await _slideController.reverse();

      setState(() {
        _currentStep++;
      });

      // Update progress bar
      _progressController.animateTo(_currentStep / _totalSteps);

      // Slide in new step
      _slideController.forward();
    }
  }

  Future<void> _previousStep() async {
    if (_currentStep > 1) {
      // Slide out current step
      await _slideController.reverse();

      setState(() {
        _currentStep--;
      });

      // Update progress bar
      _progressController.animateTo(_currentStep / _totalSteps);

      // Slide in new step
      _slideController.forward();
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFF15E66),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF15E66),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _filterCities(String query) {
    setState(() {
      _citySearchQuery = query;
      if (query.length >= 1) {
        _filteredCities = _cities
            .where((city) => city.toLowerCase().contains(query.toLowerCase()))
            .toList();
      } else {
        _filteredCities = [];
      }
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _uploadedPhoto = File(image.path);
      });
    }
  }

  Future<void> _submitIntake() async {
    setState(() {
      _isSubmitting = true;
      _isMatching = true;
    });

    // Start matching animation
    _matchingController.repeat();

    try {
      // Show matching animation for 3 seconds
      await Future.delayed(const Duration(seconds: 3));

      // Prepare intake data for future API call
      final intakeData = {
        'date': _selectedDate?.toIso8601String(),
        'country': _selectedCountry,
        'city': _selectedCity,
        'looks': _selectedLooks.toList(),
        'wantsHairstyling': _wantsHairstyling,
        'locationPreference': _locationPreference,
        'hasPhoto': _uploadedPhoto != null,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // Simulate API call (replace with actual API call later)
      await Future.delayed(const Duration(milliseconds: 500));

      // Log the data for now (will be sent to API later)
      print('Intake data prepared: $intakeData');

      // For now, simulate success
      // TODO: Replace with actual API call
      // final response = await http.post(
      //   Uri.parse('/api/intake'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: json.encode(intakeData),
      // );

      setState(() {
        _isMatching = false;
        _showSuccess = true;
      });

      _matchingController.stop();
      _showSuccessMessage();
    } catch (e) {
      setState(() {
        _isMatching = false;
      });
      _matchingController.stop();
      _showErrorMessage('Network error. Please check your connection.');
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Intake submitted successfully! We\'ll match you with the perfect MUA.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
    Navigator.pop(context);
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 1:
        return _selectedDate != null &&
            _selectedCountry.isNotEmpty &&
            _selectedCity.isNotEmpty;
      case 2:
        return _selectedLooks.isNotEmpty;
      case 3:
        return true; // Extra services are optional
      case 4:
        return true; // Photo upload is optional
      case 5:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFFFF5F5),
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
              // Header with progress
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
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
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'GLAM AI - My Beauty Assistant',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 48), // Balance the back button
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Progress indicator
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF15E66).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF15E66).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            'Step $_currentStep of $_totalSteps',
                            style: const TextStyle(
                              color: Color(0xFFF15E66),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${((_currentStep / _totalSteps) * 100).round()}% Complete',
                          style: TextStyle(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: isDark ? Colors.grey[700] : Colors.grey[200],
                      ),
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressController.value,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF15E66),
                                    Color(0xFFE55A5A)
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF15E66)
                                        .withOpacity(0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Step content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: _buildStepContent(isDark),
                    ),
                  ),
                ),
              ),

              // Navigation buttons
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
                child: Row(
                  children: [
                    if (_currentStep > 1)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[300]!,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Back',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    if (_currentStep > 1) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _currentStep == _totalSteps
                            ? (_isSubmitting ? null : _submitIntake)
                            : (_canProceedToNextStep() ? _nextStep : null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF15E66),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _currentStep == _totalSteps
                                    ? 'Show Results'
                                    : 'Next',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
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
      ),
    );
  }

  Widget _buildStepContent(bool isDark) {
    switch (_currentStep) {
      case 1:
        return _buildStep1DateLocation(isDark);
      case 2:
        return _buildStep2LookSelection(isDark);
      case 3:
        return _buildStep3ExtraServices(isDark);
      case 4:
        return _buildStep4PhotoUpload(isDark);
      case 5:
        return _buildStep5ReviewConfirm(isDark);
      default:
        return Container();
    }
  }

  Widget _buildStep1DateLocation(bool isDark) {
    final stepData = _stepContent[_currentStep - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step header with animation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF15E66).withOpacity(0.1),
                const Color(0xFFE55A5A).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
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
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepData['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stepData['subtitle']!,
                          style: TextStyle(
                            fontSize: 16,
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
        ),
        const SizedBox(height: 32),

        // Date picker
        Text(
          'Select Date',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _selectedDate != null
                    ? const Color(0xFFF15E66)
                    : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                width: _selectedDate != null ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: _selectedDate != null
                      ? const Color(0xFFF15E66)
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedDate != null
                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                        : 'Select a date',
                    style: TextStyle(
                      fontSize: 16,
                      color: _selectedDate != null
                          ? (isDark ? Colors.white : Colors.black87)
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      fontWeight: _selectedDate != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (_selectedDate != null)
                  Icon(
                    Icons.check_circle,
                    color: const Color(0xFFF15E66),
                    size: 20,
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Country dropdown
        Text(
          'Select Country',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _selectedCountry.isNotEmpty
                  ? const Color(0xFFF15E66)
                  : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
              width: _selectedCountry.isNotEmpty ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCountry.isEmpty ? null : _selectedCountry,
              hint: Text(
                'Choose your country',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              items: _countries.map((String country) {
                return DropdownMenuItem<String>(
                  value: country,
                  child: Text(
                    country,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCountry = newValue ?? '';
                  _selectedCity = ''; // Reset city when country changes
                  _citySearchQuery = '';
                  _filteredCities = [];
                });
              },
            ),
          ),
        ),

        const SizedBox(height: 24),

        // City search field
        Text(
          'Select City',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: [
            TextField(
              onChanged: _filterCities,
              decoration: InputDecoration(
                hintText: 'Type city name',
                hintStyle: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                prefixIcon: Icon(
                  Icons.location_city,
                  color: _selectedCity.isNotEmpty
                      ? const Color(0xFFF15E66)
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
                suffixIcon: _selectedCity.isNotEmpty
                    ? Icon(
                        Icons.check_circle,
                        color: const Color(0xFFF15E66),
                        size: 20,
                      )
                    : null,
                filled: true,
                fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: _selectedCity.isNotEmpty
                        ? const Color(0xFFF15E66)
                        : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                    width: _selectedCity.isNotEmpty ? 2 : 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: _selectedCity.isNotEmpty
                        ? const Color(0xFFF15E66)
                        : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                    width: _selectedCity.isNotEmpty ? 2 : 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFF15E66),
                    width: 2,
                  ),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
            ),
            if (_filteredCities.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.3)
                          : Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: _filteredCities.take(5).map((city) {
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCity = city;
                          _citySearchQuery = city;
                          _filteredCities = [];
                        });
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Text(
                          city,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildStep2LookSelection(bool isDark) {
    final stepData = _stepContent[_currentStep - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step header with animation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF15E66).withOpacity(0.1),
                const Color(0xFFE55A5A).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.palette,
                      color: Color(0xFFF15E66),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepData['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stepData['subtitle']!,
                          style: TextStyle(
                            fontSize: 16,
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
        ),
        const SizedBox(height: 32),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemCount: _lookTypes.length,
          itemBuilder: (context, index) {
            final look = _lookTypes[index];
            final isSelected = _selectedLooks.contains(look['name']);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedLooks.remove(look['name']);
                    } else {
                      _selectedLooks.add(look['name']!);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [
                              (look['color'] as Color).withOpacity(0.2),
                              const Color(0xFFF15E66).withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: !isSelected
                        ? (isDark ? const Color(0xFF2D2D2D) : Colors.white)
                        : null,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? (look['color'] as Color)
                          : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: (look['color'] as Color).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (look['color'] as Color).withOpacity(0.2)
                              : (isDark ? Colors.grey[700] : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          look['icon'] as IconData,
                          size: 24,
                          color: isSelected
                              ? (look['color'] as Color)
                              : (isDark ? Colors.grey[400] : Colors.grey[600]),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        look['name']!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? (look['color'] as Color)
                              : (isDark ? Colors.white : Colors.black87),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate()
                .scale(
                  duration: 200.ms,
                  curve: Curves.easeInOut,
                )
                .fadeIn(
                  duration: 300.ms,
                  delay: (index * 100).ms,
                );
          },
        ),
      ],
    );
  }

  Widget _buildStep3ExtraServices(bool isDark) {
    final stepData = _stepContent[_currentStep - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step header with animation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF15E66).withOpacity(0.1),
                const Color(0xFFE55A5A).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_box,
                      color: Color(0xFFF15E66),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepData['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stepData['subtitle']!,
                          style: TextStyle(
                            fontSize: 16,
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
        ),
        const SizedBox(height: 32),

        // Hairstyling question
        Text(
          'Would you like hairstyling as well?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _wantsHairstyling = true;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _wantsHairstyling
                        ? const Color(0xFFF15E66).withOpacity(0.1)
                        : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _wantsHairstyling
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                      width: _wantsHairstyling ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: _wantsHairstyling
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Yes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _wantsHairstyling
                              ? const Color(0xFFF15E66)
                              : (isDark ? Colors.white : Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _wantsHairstyling = false;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: !_wantsHairstyling
                        ? const Color(0xFFF15E66).withOpacity(0.1)
                        : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !_wantsHairstyling
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                      width: !_wantsHairstyling ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cancel,
                        color: !_wantsHairstyling
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'No',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: !_wantsHairstyling
                              ? const Color(0xFFF15E66)
                              : (isDark ? Colors.white : Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Location preference question
        Text(
          'Do you want the MUA to come to your location?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            _buildLocationOption('Yes', 'yes', isDark),
            const SizedBox(height: 12),
            _buildLocationOption('No', 'no', isDark),
            const SizedBox(height: 12),
            _buildLocationOption('Doesn\'t matter', 'doesn\'t matter', isDark),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationOption(String label, String value, bool isDark) {
    final isSelected = _locationPreference == value;

    return InkWell(
      onTap: () {
        setState(() {
          _locationPreference = value;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF15E66).withOpacity(0.1)
              : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? const Color(0xFFF15E66)
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : (isDark ? Colors.white : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep4PhotoUpload(bool isDark) {
    final stepData = _stepContent[_currentStep - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step header with animation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFF15E66).withOpacity(0.1),
                const Color(0xFFE55A5A).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo_camera,
                      color: Color(0xFFF15E66),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepData['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stepData['subtitle']!,
                          style: TextStyle(
                            fontSize: 16,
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
        ),
        const SizedBox(height: 32),

        // Upload area
        InkWell(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _uploadedPhoto != null
                    ? const Color(0xFFF15E66)
                    : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                width: _uploadedPhoto != null ? 2 : 1,
                style: BorderStyle.solid,
              ),
            ),
            child: _uploadedPhoto != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _uploadedPhoto!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload,
                        size: 48,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tap to upload inspiration photo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Optional - PNG or JPG files only',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[500] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF15E66).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFFF15E66),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'AI will use this photo to match you with the best MUA for your skin tone and features. This step is optional.',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep5ReviewConfirm(bool isDark) {
    final stepData = _stepContent[_currentStep - 1];

    if (_isMatching) {
      return _buildMatchingScreen(isDark);
    }

    if (_showSuccess) {
      return _buildSuccessScreen(isDark);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step header with animation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green.withOpacity(0.1),
                const Color(0xFFF15E66).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.green.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepData['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stepData['subtitle']!,
                          style: TextStyle(
                            fontSize: 16,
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
        ),
        const SizedBox(height: 32),

        // Summary cards
        _buildSummaryCard(
          'Date & Location',
          '${_selectedDate != null ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}' : 'Not selected'}\n$_selectedCountry, $_selectedCity',
          Icons.calendar_today,
          isDark,
        ),

        const SizedBox(height: 16),

        _buildSummaryCard(
          'Makeup Looks',
          _selectedLooks.isEmpty
              ? 'No looks selected'
              : _selectedLooks.join(', '),
          Icons.palette,
          isDark,
        ),

        const SizedBox(height: 16),

        _buildSummaryCard(
          'Extra Services',
          'Hairstyling: ${_wantsHairstyling ? 'Yes' : 'No'}\nLocation: ${_locationPreference.replaceAll('_', ' ').toUpperCase()}',
          Icons.add_box,
          isDark,
        ),

        const SizedBox(height: 16),

        _buildSummaryCard(
          'Inspiration Photo',
          _uploadedPhoto != null ? 'Photo uploaded' : 'No photo uploaded',
          Icons.photo,
          isDark,
        ),

        const SizedBox(height: 32),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.green.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Once confirmed, we\'ll match you with the perfect MUA based on your preferences and send you their details within 24 hours.',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
      String title, String content, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFFF15E66),
            size: 24,
          ),
          const SizedBox(width: 16),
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
                const SizedBox(height: 4),
                Text(
                  content,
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
    );
  }

  Widget _buildMatchingScreen(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated matching icon
          AnimatedBuilder(
            animation: _matchingController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _matchingController.value * 2 * 3.14159,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFF15E66),
                        const Color(0xFFE55A5A),
                        Colors.purple,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF15E66).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 40),

          Text(
            'Finding your perfect MUA...',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          Text(
            'We\'re matching your preferences with our top-rated makeup artists in your area ✨',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 40),

          // Animated dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              return AnimatedBuilder(
                animation: _matchingController,
                builder: (context, child) {
                  final delay = index * 0.3;
                  final animValue = (_matchingController.value + delay) % 1.0;
                  final opacity =
                      (animValue < 0.5) ? animValue * 2 : (1 - animValue) * 2;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(opacity),
                      shape: BoxShape.circle,
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Success animation
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.green, Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 60,
            ),
          ).animate().scale(
                duration: 500.ms,
                curve: Curves.elasticOut,
              ),

          const SizedBox(height: 40),

          Text(
            'Perfect Match Found! ✨',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(
                duration: 600.ms,
                delay: 300.ms,
              ),

          const SizedBox(height: 16),

          Text(
            'We\'ve found amazing MUAs that match your style and preferences. You\'ll receive their profiles and availability within 24 hours!',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(
                duration: 600.ms,
                delay: 500.ms,
              ),

          const SizedBox(height: 40),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.green.withOpacity(0.3),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active,
                      color: Colors.green,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'We\'ll notify you as soon as we have your matches ready!',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(
                duration: 600.ms,
                delay: 700.ms,
              ),
        ],
      ),
    );
  }
}

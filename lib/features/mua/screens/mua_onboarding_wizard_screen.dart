import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'mua_dashboard_screen.dart';

class MUAOnboardingWizardScreen extends StatefulWidget {
  const MUAOnboardingWizardScreen({super.key});

  @override
  State<MUAOnboardingWizardScreen> createState() =>
      _MUAOnboardingWizardScreenState();
}

class _MUAOnboardingWizardScreenState extends State<MUAOnboardingWizardScreen>
    with TickerProviderStateMixin {
  int _currentStep = 1;
  final int _totalSteps = 7;

  // Animation controllers
  late AnimationController _slideController;
  late AnimationController _progressController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  // Step 1: Services
  final List<String> _predefinedServices = [
    'Bridal Makeup',
    'Soft Glam',
    'Natural Look',
    'Photoshoot',
    'Full Beat',
    'Color Pop',
    'Editorial',
    'Evening Glam',
    'Special Effects',
    'Hairstyling',
  ];
  List<String> _customServices = [];
  List<String> _selectedServices = [];
  final TextEditingController _customServiceController =
      TextEditingController();

  // Step 2: Specializations
  final List<String> _predefinedSpecializations = [
    'Bridal Makeup',
    'Editorial',
    'Special Effects',
    'Natural Glam',
    'Evening Makeup',
    'Glamour',
    'Fashion',
    'Photography',
    'Film & TV',
    'Hairstyling',
  ];
  List<String> _customSpecializations = [];
  List<String> _selectedSpecializations = [];
  final TextEditingController _customSpecializationController =
      TextEditingController();

  // Step 3: Profile Information
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _vatNumberController = TextEditingController();
  String _selectedCountry = 'Netherlands';
  String _selectedCountryCode = '+31';
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _houseNumberController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _facebookController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  List<String> _filteredCities = [];
  bool _showCitySuggestions = false;
  final FocusNode _cityFocusNode = FocusNode();

  // Work location preferences
  String _workLocationType = 'both'; // 'salon', 'mobile', 'both'
  final TextEditingController _salonStreetController = TextEditingController();
  final TextEditingController _salonHouseNumberController =
      TextEditingController();
  final TextEditingController _salonPostalCodeController =
      TextEditingController();
  final TextEditingController _salonCityController = TextEditingController();

  final List<Map<String, String>> _countryCodes = [
    {'code': '+31', 'country': 'Netherlands', 'flag': '🇳🇱'},
    {'code': '+32', 'country': 'Belgium', 'flag': '🇧🇪'},
    {'code': '+49', 'country': 'Germany', 'flag': '🇩🇪'},
    {'code': '+33', 'country': 'France', 'flag': '🇫🇷'},
    {'code': '+44', 'country': 'UK', 'flag': '🇬🇧'},
    {'code': '+1', 'country': 'USA', 'flag': '🇺🇸'},
  ];

  final List<String> _countries = [
    'Netherlands',
    'Belgium',
    'Germany',
    'France',
    'UK',
    'USA',
  ];

  List<String> _getCitiesForCountry(String? country) {
    switch (country) {
      case 'Netherlands':
        return [
          'Amsterdam',
          'Rotterdam',
          'The Hague',
          'Utrecht',
          'Eindhoven',
          'Groningen',
          'Tilburg',
          'Almere',
          'Breda',
          'Nijmegen'
        ];
      case 'Belgium':
        return [
          'Brussels',
          'Antwerp',
          'Ghent',
          'Charleroi',
          'Liège',
          'Bruges',
          'Namur',
          'Leuven',
          'Mons',
          'Aalst'
        ];
      case 'Germany':
        return [
          'Berlin',
          'Munich',
          'Hamburg',
          'Cologne',
          'Frankfurt',
          'Stuttgart',
          'Düsseldorf',
          'Dortmund',
          'Essen',
          'Leipzig'
        ];
      case 'France':
        return [
          'Paris',
          'Marseille',
          'Lyon',
          'Toulouse',
          'Nice',
          'Nantes',
          'Strasbourg',
          'Montpellier',
          'Bordeaux',
          'Lille'
        ];
      case 'UK':
        return [
          'London',
          'Birmingham',
          'Manchester',
          'Glasgow',
          'Liverpool',
          'Leeds',
          'Sheffield',
          'Edinburgh',
          'Bristol',
          'Cardiff'
        ];
      case 'USA':
        return [
          'New York',
          'Los Angeles',
          'Chicago',
          'Houston',
          'Phoenix',
          'Philadelphia',
          'San Antonio',
          'San Diego',
          'Dallas',
          'San Jose'
        ];
      default:
        return [];
    }
  }

  void _updateCountryCode(String country) {
    final countryData = _countryCodes.firstWhere(
      (c) => c['country'] == country,
      orElse: () => {'code': '+31', 'country': 'Netherlands', 'flag': '🇳🇱'},
    );
    setState(() {
      _selectedCountryCode = countryData['code']!;
    });
  }

  // Step 4: Prices
  final Map<String, TextEditingController> _priceControllers = {};
  final Map<String, TextEditingController> _durationControllers = {};
  final Map<String, String> _durationUnits = {}; // 'hours' or 'minutes'
  String _selectedCurrency = '€';

  // Step 5: Opening Hours
  final Map<String, Map<String, dynamic>> _openingHours = {
    'Monday': {'isOpen': true, 'start': '09:00', 'end': '17:00'},
    'Tuesday': {'isOpen': true, 'start': '09:00', 'end': '17:00'},
    'Wednesday': {'isOpen': true, 'start': '09:00', 'end': '17:00'},
    'Thursday': {'isOpen': true, 'start': '09:00', 'end': '17:00'},
    'Friday': {'isOpen': true, 'start': '09:00', 'end': '17:00'},
    'Saturday': {'isOpen': true, 'start': '10:00', 'end': '16:00'},
    'Sunday': {'isOpen': false, 'start': '09:00', 'end': '17:00'},
  };

  // Step 6: Portfolio
  List<File> _portfolioImages = [];

  // Step 7: Publish
  bool _makeProfileVisible = true;
  bool _isSubmitting = false;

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

    _slideController.forward();
    _progressController.animateTo(_currentStep / _totalSteps);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _progressController.dispose();
    _customServiceController.dispose();
    _customSpecializationController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _vatNumberController.dispose();
    _streetController.dispose();
    _houseNumberController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _websiteController.dispose();
    _salonStreetController.dispose();
    _salonHouseNumberController.dispose();
    _salonPostalCodeController.dispose();
    _salonCityController.dispose();
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    for (var controller in _durationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _nextStep() async {
    if (_currentStep < _totalSteps && _canProceedToNextStep()) {
      await _slideController.reverse();
      setState(() {
        _currentStep++;
        if (_currentStep == 4) {
          _initializePriceControllers();
          _initializeDurationControllers();
        }
      });
      _progressController.animateTo(_currentStep / _totalSteps);
      _slideController.forward();
    }
  }

  Future<void> _previousStep() async {
    if (_currentStep > 1) {
      await _slideController.reverse();
      setState(() {
        _currentStep--;
      });
      _progressController.animateTo(_currentStep / _totalSteps);
      _slideController.forward();
    }
  }

  void _initializePriceControllers() {
    for (var service in _selectedServices) {
      if (!_priceControllers.containsKey(service)) {
        _priceControllers[service] = TextEditingController();
      }
    }
  }

  void _initializeDurationControllers() {
    for (var service in _selectedServices) {
      if (!_durationControllers.containsKey(service)) {
        _durationControllers[service] = TextEditingController();
      }
      if (!_durationUnits.containsKey(service)) {
        _durationUnits[service] = 'hours'; // Default to hours
      }
    }
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 1:
        return _selectedServices.isNotEmpty;
      case 2:
        return _selectedSpecializations.isNotEmpty &&
            _selectedSpecializations.length <= 5;
      case 3:
        // Basic required fields
        bool basicFieldsFilled = _firstNameController.text.isNotEmpty &&
            _lastNameController.text.isNotEmpty &&
            _phoneController.text.isNotEmpty &&
            _cityController.text.isNotEmpty;

        // If salon or both, require salon address
        if (_workLocationType == 'salon' || _workLocationType == 'both') {
          return basicFieldsFilled &&
              _salonStreetController.text.isNotEmpty &&
              _salonHouseNumberController.text.isNotEmpty &&
              _salonPostalCodeController.text.isNotEmpty &&
              _salonCityController.text.isNotEmpty;
        }
        return basicFieldsFilled;
      case 4:
        return _priceControllers.values
                .any((controller) => controller.text.isNotEmpty) &&
            _durationControllers.values
                .any((controller) => controller.text.isNotEmpty);
      case 5:
        return true;
      case 6:
        return _portfolioImages.length >= 3;
      case 7:
        return true;
      default:
        return false;
    }
  }

  Future<void> _pickPortfolioImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (images.isNotEmpty && mounted) {
        setState(() {
          _portfolioImages.addAll(images.map((img) => File(img.path)));
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${images.length} photo${images.length > 1 ? 's' : ''} added'),
            backgroundColor: const Color(0xFFF15E66),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting photos: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      print('Error picking portfolio images: $e');
    }
  }

  void _showEditServicesSheet(bool isDark) {
    final defaultServices = [
      'Bridal Makeup',
      'Natural Look',
      'Glam Makeup',
      'Editorial/Fashion',
      'Special Effects',
      'Party Makeup',
      'Photoshoot',
      'Airbrush Makeup',
      'Theatrical Makeup',
      'Hair Styling',
    ];

    // Get custom services (services that are not in defaultServices)
    List<String> customServices =
        _selectedServices.where((s) => !defaultServices.contains(s)).toList();

    List<String> tempSelected = List.from(_selectedServices);
    List<String> tempCustomServices = List.from(customServices);
    final customServiceController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final allServices = [...defaultServices, ...tempCustomServices];

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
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
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Edit Services',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          )),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            // Remove controllers for deselected services
                            for (var service in _selectedServices) {
                              if (!tempSelected.contains(service)) {
                                _priceControllers[service]?.dispose();
                                _priceControllers.remove(service);
                                _durationControllers[service]?.dispose();
                                _durationControllers.remove(service);
                                _durationUnits.remove(service);
                              }
                            }
                            // Add controllers for newly selected services
                            for (var service in tempSelected) {
                              if (!_priceControllers.containsKey(service)) {
                                _priceControllers[service] =
                                    TextEditingController();
                              }
                              if (!_durationControllers.containsKey(service)) {
                                _durationControllers[service] =
                                    TextEditingController();
                              }
                              if (!_durationUnits.containsKey(service)) {
                                _durationUnits[service] = 'hours';
                              }
                            }
                            _selectedServices = tempSelected;
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Done',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFF15E66),
                            )),
                      ),
                    ],
                  ),
                ),
                Divider(
                    color: isDark ? Colors.grey[700] : Colors.grey[200],
                    height: 1),
                // Services list
                Expanded(
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: allServices.length + 1, // +1 for add custom
                    itemBuilder: (context, index) {
                      // Add custom service option at the end
                      if (index == allServices.length) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8, top: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2D2D2D)
                                : const Color(0xFFF8F8F8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey[700]
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.add,
                                    size: 18,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: customServiceController,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Add custom service...',
                                    hintStyle: TextStyle(
                                      fontSize: 15,
                                      color: isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[400],
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onSubmitted: (value) {
                                    if (value.trim().isNotEmpty) {
                                      setModalState(() {
                                        tempCustomServices.add(value.trim());
                                        tempSelected.add(value.trim());
                                        customServiceController.clear();
                                      });
                                    }
                                  },
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (customServiceController.text
                                      .trim()
                                      .isNotEmpty) {
                                    setModalState(() {
                                      tempCustomServices.add(
                                          customServiceController.text.trim());
                                      tempSelected.add(
                                          customServiceController.text.trim());
                                      customServiceController.clear();
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF15E66)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.add,
                                      size: 16, color: Color(0xFFF15E66)),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final service = allServices[index];
                      final isSelected = tempSelected.contains(service);
                      final isCustom = tempCustomServices.contains(service);

                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            if (isSelected) {
                              tempSelected.remove(service);
                            } else {
                              tempSelected.add(service);
                            }
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF15E66).withOpacity(0.1)
                                : (isDark
                                    ? const Color(0xFF2D2D2D)
                                    : const Color(0xFFF8F8F8)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF15E66)
                                  : (isDark
                                      ? Colors.grey[700]!
                                      : Colors.grey[300]!),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFF15E66).withOpacity(0.2)
                                      : (isDark
                                          ? Colors.grey[700]
                                          : Colors.grey[200]),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                    isCustom ? Icons.star_outline : Icons.brush,
                                    size: 18,
                                    color: isSelected
                                        ? const Color(0xFFF15E66)
                                        : (isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[600])),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(service,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? const Color(0xFFF15E66)
                                          : (isDark
                                              ? Colors.white
                                              : Colors.black87),
                                    )),
                              ),
                              if (isSelected)
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF15E66),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check,
                                      size: 14, color: Colors.white),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Selected count
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF252525)
                        : const Color(0xFFF5F5F5),
                    border: Border(
                      top: BorderSide(
                          color:
                              isDark ? Colors.grey[700]! : Colors.grey[200]!),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${tempSelected.length} services selected',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          )),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _submitOnboarding() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final onboardingData = {
        'services': _selectedServices,
        'profile': {
          'firstName': _firstNameController.text,
          'lastName': _lastNameController.text,
          'businessName': _businessNameController.text,
          'vatNumber': _vatNumberController.text,
          'phone': _phoneController.text,
          'country': _selectedCountry,
          'address': {
            'street': _streetController.text,
            'houseNumber': _houseNumberController.text,
            'postalCode': _postalCodeController.text,
            'city': _cityController.text,
          },
          'socialMedia': {
            'facebook': _facebookController.text,
            'instagram': _instagramController.text,
            'website': _websiteController.text,
          },
        },
        'prices': _priceControllers
            .map((key, controller) => MapEntry(key, controller.text)),
        'openingHours': _openingHours,
        'portfolioImageCount': _portfolioImages.length,
        'isPublished': _makeProfileVisible,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      print('MUA Onboarding data: $onboardingData');

      if (mounted) {
        // Navigate directly to Dashboard with success flag
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
                const MUADashboardScreen(showProfileLiveToast: true),
          ),
        );
      }
    } catch (e) {
      _showErrorDialog();
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content:
            const Text('Failed to submit onboarding data. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildStepContent(isDark),
                  ),
                ),
              ),
            ),
            _buildNavigationButtons(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                onPressed: _currentStep > 1
                    ? _previousStep
                    : () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Expanded(
                child: Text(
                  'MUA Onboarding',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
          const SizedBox(height: 12),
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
                        colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF15E66).withOpacity(0.3),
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
    );
  }

  Widget _buildStepContent(bool isDark) {
    switch (_currentStep) {
      case 1:
        return _buildStep1Services(isDark);
      case 2:
        return _buildStep2Specializations(isDark);
      case 3:
        return _buildStep3ProfileInfo(isDark);
      case 4:
        return _buildStep4Prices(isDark);
      case 5:
        return _buildStep5OpeningHours(isDark);
      case 6:
        return _buildStep6Portfolio(isDark);
      case 7:
        return _buildStep7Publish(isDark);
      default:
        return Container();
    }
  }

  Widget _buildNavigationButtons(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
          // Hide back button on last step (step 6)
          if (_currentStep > 1 && _currentStep < _totalSteps)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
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
          if (_currentStep > 1 && _currentStep < _totalSteps)
            const SizedBox(width: 16),
          Expanded(
            flex: _currentStep == _totalSteps ? 1 : 1,
            child: ElevatedButton(
              onPressed: _currentStep == _totalSteps
                  ? (_isSubmitting ? null : _submitOnboarding)
                  : (_canProceedToNextStep() ? _nextStep : null),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: _currentStep == _totalSteps ? 4 : 2,
                shadowColor: const Color(0xFFF15E66).withOpacity(0.4),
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
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentStep == _totalSteps
                              ? 'Publish My Profile'
                              : 'Next',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_currentStep == _totalSteps) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.rocket_launch_rounded,
                              color: Colors.white, size: 18),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // I'll continue with the step implementations in the next message due to length
  // Placeholder implementations
  Widget _buildStep1Services(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Services',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose the services you offer',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [..._predefinedServices, ..._customServices].map((service) {
            final isSelected = _selectedServices.contains(service);
            final isCustom = _customServices.contains(service);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedServices.remove(service);
                  } else {
                    _selectedServices.add(service);
                  }
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFF15E66).withOpacity(0.1)
                      : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFF15E66)
                        : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.add_circle_outline,
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      service,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.white : Colors.black87),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    if (isCustom) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _customServices.remove(service);
                            _selectedServices.remove(service);
                          });
                        },
                        child: Icon(
                          Icons.close,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          size: 18,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF15E66).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.add_box, color: Color(0xFFF15E66), size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'Add Custom Service',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _customServiceController,
                decoration: InputDecoration(
                  hintText: 'Enter service name (e.g., "Airbrush Makeup")',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  suffixIcon: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                    onPressed: () {
                      final serviceName = _customServiceController.text.trim();
                      if (serviceName.isNotEmpty) {
                        setState(() {
                          _customServices.add(serviceName);
                          _selectedServices.add(serviceName);
                          _customServiceController.clear();
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✓ "$serviceName" added'),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFF15E66),
                      width: 2,
                    ),
                  ),
                ),
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    setState(() {
                      _customServices.add(value.trim());
                      _selectedServices.add(value.trim());
                      _customServiceController.clear();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✓ "$value" added'),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Press Enter or click + to add',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        if (_selectedServices.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${_selectedServices.length} service${_selectedServices.length > 1 ? 's' : ''} selected',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep2Specializations(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Specializations',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose up to 5 specializations (max 5)',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ..._predefinedSpecializations,
            ..._customSpecializations,
          ].map((spec) {
            final isSelected = _selectedSpecializations.contains(spec);
            final isCustom = _customSpecializations.contains(spec);
            final canSelect = _selectedSpecializations.length < 5 || isSelected;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canSelect
                  ? () {
                      setState(() {
                        if (isSelected) {
                          _selectedSpecializations.remove(spec);
                        } else {
                          if (_selectedSpecializations.length < 5) {
                            _selectedSpecializations.add(spec);
                          }
                        }
                      });
                    }
                  : null,
              child: Opacity(
                opacity: canSelect ? 1.0 : 0.5,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF15E66).withOpacity(0.1)
                        : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.add_circle_outline,
                        color: isSelected
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        spec,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFFF15E66)
                              : (isDark ? Colors.white : Colors.black87),
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      if (isCustom) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _customSpecializations.remove(spec);
                              _selectedSpecializations.remove(spec);
                            });
                          },
                          child: Icon(
                            Icons.close,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            size: 18,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (_selectedSpecializations.length >= 5)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.orange.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.orange[700],
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Maximum of 5 specializations reached',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _selectedSpecializations.length >= 5
                ? (isDark
                    ? Colors.grey[800]!.withOpacity(0.5)
                    : Colors.grey[200]!.withOpacity(0.5))
                : const Color(0xFFF15E66).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _selectedSpecializations.length >= 5
                  ? (isDark ? Colors.grey[700]! : Colors.grey[300]!)
                  : const Color(0xFFF15E66).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.add_box,
                    color: _selectedSpecializations.length >= 5
                        ? (isDark ? Colors.grey[600] : Colors.grey[400])
                        : const Color(0xFFF15E66),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Add Custom Specialization',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _selectedSpecializations.length >= 5
                          ? (isDark ? Colors.grey[500] : Colors.grey[500])
                          : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _customSpecializationController,
                enabled: _selectedSpecializations.length < 5,
                decoration: InputDecoration(
                  hintText: _selectedSpecializations.length >= 5
                      ? 'Maximum reached'
                      : 'Enter specialization name',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  suffixIcon: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: _selectedSpecializations.length >= 5
                            ? null
                            : const LinearGradient(
                                colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                              ),
                        color: _selectedSpecializations.length >= 5
                            ? (isDark ? Colors.grey[700] : Colors.grey[300])
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.add,
                        color: _selectedSpecializations.length >= 5
                            ? (isDark ? Colors.grey[500] : Colors.grey[500])
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: _selectedSpecializations.length >= 5
                        ? null
                        : () {
                            final specName =
                                _customSpecializationController.text.trim();
                            if (specName.isNotEmpty &&
                                !_selectedSpecializations.contains(specName) &&
                                _selectedSpecializations.length < 5) {
                              setState(() {
                                _customSpecializations.add(specName);
                                _selectedSpecializations.add(specName);
                                _customSpecializationController.clear();
                              });
                            }
                          },
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _selectedSpecializations.length >= 5
                          ? (isDark ? Colors.grey[600]! : Colors.grey[300]!)
                          : const Color(0xFFF15E66),
                      width: 2,
                    ),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                ),
                style: TextStyle(
                  color: _selectedSpecializations.length >= 5
                      ? (isDark ? Colors.grey[500] : Colors.grey[500])
                      : (isDark ? Colors.white : Colors.black87),
                ),
                onSubmitted: _selectedSpecializations.length >= 5
                    ? null
                    : (value) {
                        if (value.trim().isNotEmpty &&
                            !_selectedSpecializations.contains(value.trim()) &&
                            _selectedSpecializations.length < 5) {
                          setState(() {
                            _customSpecializations.add(value.trim());
                            _selectedSpecializations.add(value.trim());
                            _customSpecializationController.clear();
                          });
                        }
                      },
              ),
            ],
          ),
        ),
        if (_selectedSpecializations.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${_selectedSpecializations.length}/5 specializations selected',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep3ProfileInfo(bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Profile Information',
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87)),
      const SizedBox(height: 8),
      Text('Tell us about yourself and your business location',
          style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey[400] : Colors.grey[600])),
      const SizedBox(height: 24),

      // Name fields
      Row(children: [
        Expanded(
          child: _buildTextField(
            controller: _firstNameController,
            label: 'First Name',
            isRequired: true,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTextField(
            controller: _lastNameController,
            label: 'Last Name',
            isRequired: true,
            isDark: isDark,
          ),
        ),
      ]),
      const SizedBox(height: 16),

      // Phone with country code
      Text('Phone Number *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          )),
      const SizedBox(height: 8),
      Container(
        height: 56,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        child: Row(
          children: [
            // Country code dropdown
            Container(
              width: 95,
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                  ),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCountryCode,
                  isExpanded: true,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 15,
                  ),
                  items: _countryCodes.map((country) {
                    return DropdownMenuItem(
                      value: country['code'],
                      child: Text('${country['flag']} ${country['code']}'),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCountryCode = newValue ?? '+31';
                    });
                  },
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    size: 20,
                  ),
                ),
              ),
            ),
            // Phone number field
            Expanded(
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '612345678',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // Country dropdown
      Text('Country *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          )),
      const SizedBox(height: 8),
      Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedCountry,
            isExpanded: true,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 16,
            ),
            items: _countries.map((country) {
              return DropdownMenuItem(
                value: country,
                child: Text(country),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCountry = newValue ?? 'Netherlands';
                _cityController.clear();
                _updateCountryCode(_selectedCountry);
              });
            },
            icon: Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),

      // City with autocomplete
      Text('City *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          )),
      const SizedBox(height: 8),
      Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<String>.empty();
          }
          final cities = _getCitiesForCountry(_selectedCountry);
          return cities.where((city) =>
              city.toLowerCase().contains(textEditingValue.text.toLowerCase()));
        },
        onSelected: (String selection) {
          _cityController.text = selection;
          setState(() {});
        },
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
          // Sync the autocomplete controller with our controller
          if (_cityController.text.isNotEmpty &&
              controller.text != _cityController.text) {
            controller.text = _cityController.text;
          }
          return TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: (value) {
              _cityController.text = value;
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Start typing to search cities...',
              hintStyle: TextStyle(color: Colors.grey[400]),
              filled: true,
              fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFF15E66), width: 2),
              ),
            ),
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: MediaQuery.of(context).size.width - 48,
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options.elementAt(index);
                    return ListTile(
                      title: Text(
                        option,
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87),
                      ),
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),

      const SizedBox(height: 24),

      // Work Location Section - Clean Header
      Text(
        'Where do you provide your services?',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'Let clients know how they can book you',
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      const SizedBox(height: 16),

      // Three elegant option cards in a row
      Row(
        children: [
          // Salon Option
          Expanded(
            child: _buildWorkLocationCard(
              icon: Icons.store_rounded,
              title: 'At my salon',
              subtitle: '',
              isSelected: _workLocationType == 'salon',
              isDark: isDark,
              onTap: () => setState(() => _workLocationType = 'salon'),
            ),
          ),
          const SizedBox(width: 10),
          // Mobile Option
          Expanded(
            child: _buildWorkLocationCard(
              icon: Icons.directions_car_rounded,
              title: 'I travel to clients',
              subtitle: '',
              isSelected: _workLocationType == 'mobile',
              isDark: isDark,
              onTap: () => setState(() => _workLocationType = 'mobile'),
            ),
          ),
          const SizedBox(width: 10),
          // Both Option
          Expanded(
            child: _buildWorkLocationCard(
              icon: Icons.sync_alt_rounded,
              title: 'Flexible',
              subtitle: '',
              isSelected: _workLocationType == 'both',
              isDark: isDark,
              onTap: () => setState(() => _workLocationType = 'both'),
            ),
          ),
        ],
      ),

      // Confirmation message for selected option
      if (_workLocationType.isNotEmpty) ...[
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF4CAF50), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _workLocationType == 'salon'
                      ? 'Clients can book you at your salon'
                      : _workLocationType == 'mobile'
                          ? 'Clients can book you at their location'
                          : 'Clients can book you at your salon or at their location',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? const Color(0xFF81C784)
                        : const Color(0xFF388E3C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],

      // Salon address section - only if salon or both
      if (_workLocationType == 'salon' || _workLocationType == 'both') ...[
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF252525), const Color(0xFF1A1A1A)]
                  : [const Color(0xFFFAFAFA), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFF15E66).withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.business_rounded,
                        size: 18, color: Color(0xFFF15E66)),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Salon Address *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[300] : Colors.grey[700],
                          )),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Street + Number row
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildCompactTextField(
                      controller: _salonStreetController,
                      hint: 'Street name',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 70,
                    child: _buildCompactTextField(
                      controller: _salonHouseNumberController,
                      hint: 'Nr.',
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Postal + City row
              Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: _buildCompactTextField(
                      controller: _salonPostalCodeController,
                      hint: 'Postcode',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildCompactTextField(
                      controller: _salonCityController,
                      hint: 'City',
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ]);
  }

  Widget _buildWorkLocationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF252525) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[700]! : Colors.grey[200]!),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFFF15E66).withOpacity(0.12)
                  : Colors.black.withOpacity(0.03),
              blurRadius: isSelected ? 6 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF15E66).withOpacity(0.12)
                        : (isDark ? Colors.grey[800] : const Color(0xFFF5F5F5)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isSelected
                        ? const Color(0xFFF15E66)
                        : (isDark ? Colors.grey[400] : Colors.grey[500]),
                  ),
                ),
                if (isSelected)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF15E66),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              isDark ? const Color(0xFF252525) : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      child:
                          const Icon(Icons.check, size: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : (isDark ? Colors.white : Colors.black87),
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.grey[500] : Colors.grey[500],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactTextField({
    required TextEditingController controller,
    required String hint,
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(
        fontSize: 14,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.grey[500] : Colors.grey[400],
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF333333) : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required bool isDark,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle:
            TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
        filled: true,
        fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF15E66), width: 2),
        ),
      ),
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
    );
  }

  Widget _buildStep4Prices(bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Set Your Prices',
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87)),
      const SizedBox(height: 8),
      Text('Define pricing and duration for each service',
          style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey[400] : Colors.grey[600])),
      const SizedBox(height: 24),

      // Currency selector card
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
          ),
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF15E66).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.currency_exchange,
                  color: Color(0xFFF15E66), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Currency',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      )),
                  Text('Select your preferred currency',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      )),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCurrency,
                  isDense: true,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  items: const [
                    DropdownMenuItem(value: '€', child: Text('€ EUR')),
                    DropdownMenuItem(value: '\$', child: Text('\$ USD')),
                    DropdownMenuItem(value: '£', child: Text('£ GBP')),
                    DropdownMenuItem(value: 'CHF', child: Text('CHF')),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCurrency = newValue ?? '€';
                    });
                  },
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: isDark ? Colors.white : Colors.black87,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),

      // Services header with edit button
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Your Services',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              )),
          GestureDetector(
            onTap: () => _showEditServicesSheet(isDark),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text('Edit',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFF15E66).withOpacity(0.8),
                  )),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Service cards
      ..._selectedServices.map((service) {
        if (!_priceControllers.containsKey(service)) {
          _priceControllers[service] = TextEditingController();
        }
        if (!_durationControllers.containsKey(service)) {
          _durationControllers[service] = TextEditingController();
        }
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
            ),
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
              // Service name with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.brush,
                        color: Color(0xFFF15E66), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      service,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Price and Duration row
              Row(
                children: [
                  // Price input
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            )),
                        const SizedBox(height: 6),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2D2D2D)
                                : const Color(0xFFF8F8F8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          child: TextField(
                            controller: _priceControllers[service],
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              prefixText: '$_selectedCurrency ',
                              prefixStyle: TextStyle(
                                color: const Color(0xFFF15E66),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              hintText: '0',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                            ),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Duration input
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Duration',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            )),
                        const SizedBox(height: 6),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2D2D2D)
                                : const Color(0xFFF8F8F8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _durationControllers[service],
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  textAlign: TextAlign.center,
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle:
                                        TextStyle(color: Colors.grey[400]),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 12),
                                  ),
                                  style: TextStyle(
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              // Vertical divider
                              Container(
                                width: 1,
                                height: 28,
                                color: isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[300],
                              ),
                              // Unit selector
                              Container(
                                width: 52,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF353535)
                                      : const Color(0xFFF6F6F7),
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(11),
                                    bottomRight: Radius.circular(11),
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _durationUnits[service] ?? 'hours',
                                    isExpanded: true,
                                    alignment: Alignment.center,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey[300]
                                          : Colors.grey[700],
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'hours',
                                          child: Center(child: Text('hrs'))),
                                      DropdownMenuItem(
                                          value: 'minutes',
                                          child: Center(child: Text('min'))),
                                    ],
                                    onChanged: (String? newValue) {
                                      setState(() {
                                        _durationUnits[service] =
                                            newValue ?? 'hours';
                                      });
                                    },
                                    icon: const SizedBox.shrink(),
                                  ),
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
            ],
          ),
        );
      }),
    ]);
  }

  Widget _buildStep5OpeningHours(bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Opening Hours',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87)),
      const SizedBox(height: 6),
      Text('Set your weekly availability',
          style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600])),
      const SizedBox(height: 16),
      ..._openingHours.keys.map((day) {
        final hours = _openingHours[day]!;
        return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: hours['isOpen']
                        ? const Color(0xFFF15E66).withOpacity(0.3)
                        : (isDark ? Colors.grey[700]! : Colors.grey[200]!))),
            child: Row(children: [
              SizedBox(
                  width: 85,
                  child: Text(day,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87))),
              Transform.scale(
                scale: 0.85,
                child: Switch(
                    value: hours['isOpen'],
                    onChanged: (val) {
                      setState(() {
                        _openingHours[day]!['isOpen'] = val;
                      });
                    },
                    activeColor: const Color(0xFFF15E66)),
              ),
              const Spacer(),
              if (hours['isOpen']) ...[
                GestureDetector(
                  onTap: () => _showTimePicker(day, 'start', isDark),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3D3D3D)
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(hours['start'],
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('-',
                      style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600])),
                ),
                GestureDetector(
                  onTap: () => _showTimePicker(day, 'end', isDark),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3D3D3D)
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(hours['end'],
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87)),
                  ),
                ),
              ] else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF3D3D3D)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Closed',
                      style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[500] : Colors.grey[500])),
                ),
            ]));
      }),
    ]);
  }

  void _showTimePicker(String day, String type, bool isDark) {
    final currentTime = _openingHours[day]![type] as String;
    final parts = currentTime.split(':');
    int selectedHour = int.parse(parts[0]);
    int selectedMinute = (int.parse(parts[1]) ~/ 15) * 15;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          void saveAndClose() {
            setState(() {
              _openingHours[day]![type] =
                  '${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}';
            });
            Navigator.pop(context);
          }

          return Container(
            height: 300,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$day - ${type == 'start' ? 'Opens' : 'Closes'}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          )),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Hour picker
                      SizedBox(
                        width: 70,
                        child: ListWheelScrollView.useDelegate(
                          itemExtent: 44,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          controller: FixedExtentScrollController(
                            initialItem: selectedHour,
                          ),
                          onSelectedItemChanged: (index) {
                            setModalState(() => selectedHour = index);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 24,
                            builder: (context, index) {
                              final isSelected = index == selectedHour;
                              return GestureDetector(
                                onTap: () {
                                  setModalState(() => selectedHour = index);
                                  Future.delayed(
                                      const Duration(milliseconds: 150),
                                      saveAndClose);
                                },
                                child: Center(
                                  child: Text(
                                    index.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: isSelected ? 22 : 16,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? const Color(0xFFF15E66)
                                          : (isDark
                                              ? Colors.grey[500]
                                              : Colors.grey[400]),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Text(':',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          )),
                      // Minute picker
                      SizedBox(
                        width: 70,
                        child: ListWheelScrollView.useDelegate(
                          itemExtent: 44,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          controller: FixedExtentScrollController(
                            initialItem: selectedMinute ~/ 15,
                          ),
                          onSelectedItemChanged: (index) {
                            setModalState(() => selectedMinute = index * 15);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 4,
                            builder: (context, index) {
                              final minute = index * 15;
                              final isSelected = minute == selectedMinute;
                              return GestureDetector(
                                onTap: () {
                                  setModalState(() => selectedMinute = minute);
                                  Future.delayed(
                                      const Duration(milliseconds: 150),
                                      saveAndClose);
                                },
                                child: Center(
                                  child: Text(
                                    minute.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: isSelected ? 22 : 16,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? const Color(0xFFF15E66)
                                          : (isDark
                                              ? Colors.grey[500]
                                              : Colors.grey[400]),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Confirm button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveAndClose,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF15E66),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Confirm',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep6Portfolio(bool isDark) {
    final int requiredPhotos = 3;
    final int uploadedPhotos = _portfolioImages.length;
    final bool hasEnoughPhotos = uploadedPhotos >= requiredPhotos;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Portfolio',
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87)),
      const SizedBox(height: 8),
      Text('Show off your best work to attract clients',
          style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey[400] : Colors.grey[600])),
      const SizedBox(height: 20),

      // Progress indicator
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: hasEnoughPhotos
              ? const Color(0xFFE8F5E9)
              : (isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFF3E0)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasEnoughPhotos
                ? Colors.green.withOpacity(0.3)
                : Colors.orange.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasEnoughPhotos ? Icons.check_circle : Icons.info_outline,
              color: hasEnoughPhotos ? Colors.green : Colors.orange,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasEnoughPhotos
                        ? 'Looking great!'
                        : 'Upload at least $requiredPhotos photos',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: hasEnoughPhotos
                          ? Colors.green[700]
                          : Colors.orange[700],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$uploadedPhotos / $requiredPhotos photos uploaded',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 20),

      // Upload button
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _pickPortfolioImage,
          icon: const Icon(Icons.add_photo_alternate,
              color: Colors.white, size: 22),
          label: Text(
            _portfolioImages.isEmpty ? 'Add Photos' : 'Add More Photos',
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF15E66),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 2,
          ),
        ),
      ),

      const SizedBox(height: 20),

      // Photo grid
      if (_portfolioImages.isEmpty)
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 48,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 12),
                Text(
                  'Your photos will appear here',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[500] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        )
      else
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemCount: _portfolioImages.length,
          itemBuilder: (context, index) {
            return Container(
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
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _portfolioImages[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _portfolioImages.removeAt(index);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  // Photo number badge
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
    ]);
  }

  Widget _buildStep7Publish(bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      const SizedBox(height: 40),

      // Success icon with rings
      Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF15E66).withOpacity(0.08),
                width: 1,
              ),
            ),
          ),
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF15E66).withOpacity(0.12),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF15E66), Color(0xFFE94057)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF15E66).withOpacity(0.35),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child:
                const Icon(Icons.check_rounded, size: 40, color: Colors.white),
          ),
        ],
      ),
      const SizedBox(height: 32),

      // Title
      Text(
        'Ready to Go Live!',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Your profile is complete. Publish now and let clients discover your amazing work.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ),
      const SizedBox(height: 40),

      // What happens next - simplified
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            _buildSimpleCheckItem('Profile goes live instantly', isDark),
            const SizedBox(height: 14),
            _buildSimpleCheckItem('Clients can find and book you', isDark),
            const SizedBox(height: 14),
            _buildSimpleCheckItem('Receive booking notifications', isDark),
          ],
        ),
      ),
      const SizedBox(height: 20),

      // Payments info - subtle single line
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'A 10% service fee applies to the 20% deposit only. No commission is taken on your bookings.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.grey[500] : Colors.grey[500],
          ),
        ),
      ),
    ]);
  }

  Widget _buildNextStepItem(IconData icon, String text, bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF15E66).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFFF15E66)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              )),
        ),
        Icon(Icons.check_circle_rounded,
            size: 18, color: const Color(0xFF4CAF50)),
      ],
    );
  }

  Widget _buildSimpleCheckItem(String text, bool isDark) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 20,
          color: Color(0xFF4CAF50),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
      ],
    );
  }
}

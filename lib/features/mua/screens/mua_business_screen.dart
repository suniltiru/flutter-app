import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/language_provider.dart';
import 'public_profile_preview_screen.dart';
import '../widgets/ratings_header.dart';
import 'all_reviews_screen.dart';

class MuaBusinessScreen extends StatefulWidget {
  final String? initialTab;
  final int? highlightedPhotoIndex;
  final String? highlightedReviewId;

  const MuaBusinessScreen({
    super.key,
    this.initialTab,
    this.highlightedPhotoIndex,
    this.highlightedReviewId,
  });

  @override
  State<MuaBusinessScreen> createState() => _MuaBusinessScreenState();
}

class _MuaBusinessScreenState extends State<MuaBusinessScreen> {
  bool _isProfilePublic = true;
  late String _selectedTab;
  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  // Reviews filter and sort
  String _selectedReviewFilter = 'All Reviews';
  String _selectedReviewSort = 'Most Recent';

  // Review replies - Map<reviewId, replyText>
  Map<String, String> _reviewReplies = {};

  // Profile picture
  File? _profileImageFile;
  String? _profileImagePath;

  // Profile data
  String _businessName = 'Cecilia Studio';
  String _businessDescription =
      'Professional Makeup Artist | Bridal & Glam Specialist';
  String _yearsOfExperience = '6–10 years';
  String _aboutMe =
      'Passionate about creating stunning looks for every occasion. I specialize in bridal makeup and glam looks.';

  // Work location type: 'salon', 'mobile', or 'both'
  String _workLocationType = 'salon';

  // Contact data
  String _salonStreet = 'Keizersgracht 123';
  String _salonCity = 'Amsterdam';
  String _salonPostalCode = '1015 CJ';
  String _phone = '+31 6 12345678';
  String _email = 'contact@cecilia.com';
  String _instagram = '@ceceliiastudios';

  // Business hours data - per dag
  Map<String, Map<String, String>> _businessHours = {
    'monday': {'open': '09:00', 'close': '19:00', 'closed': 'false'},
    'tuesday': {'open': '09:00', 'close': '19:00', 'closed': 'false'},
    'wednesday': {'open': '09:00', 'close': '19:00', 'closed': 'false'},
    'thursday': {'open': '09:00', 'close': '19:00', 'closed': 'false'},
    'friday': {'open': '09:00', 'close': '19:00', 'closed': 'false'},
    'saturday': {'open': '10:00', 'close': '16:00', 'closed': 'false'},
    'sunday': {'open': '00:00', 'close': '00:00', 'closed': 'true'},
  };

  // Portfolio data
  List<Map<String, dynamic>> _portfolioItems = [
    {
      'likes': '342',
      'imagePath': 'assets/images/makeup_bridal.jpg',
    },
    {
      'likes': '289',
      'imagePath': 'assets/images/makeup_evening.jpg',
    },
    {
      'likes': '156',
      'imagePath': 'assets/images/makeup_natural.jpg',
    },
    {
      'likes': '423',
      'imagePath': 'assets/images/makeup_editorial.jpg',
    },
    {
      'likes': '278',
      'imagePath': 'assets/images/makeup_wedding.jpg',
    },
    {
      'likes': '195',
      'imagePath': 'assets/images/makeup_glamour.jpg',
    },
  ];

  // Calculate if photo is most popular based on likes
  bool _isMostPopular(int index) {
    if (_portfolioItems.isEmpty) return false;

    final currentLikes =
        int.tryParse(_portfolioItems[index]['likes']?.toString() ?? '0') ?? 0;

    // Find the maximum likes
    int maxLikes = 0;
    for (var item in _portfolioItems) {
      final likes = int.tryParse(item['likes']?.toString() ?? '0') ?? 0;
      if (likes > maxLikes) {
        maxLikes = likes;
      }
    }

    // Most popular if it has the highest likes (or within top 2 if there are many photos)
    return currentLikes == maxLikes && currentLikes > 0;
  }

  // Specializations data
  List<String> _specializations = [
    'Bridal Makeup',
    'Editorial',
    'Special Effects',
    'Natural Glam',
  ];

  // Currency mapping based on country/locale
  String _getCurrencyForLocale(String locale) {
    switch (locale.toLowerCase()) {
      case 'nl': // Netherlands
        return 'EUR';
      case 'de': // Germany
        return 'EUR';
      case 'fr': // France
        return 'EUR';
      case 'es': // Spain
        return 'EUR';
      case 'en':
        return 'USD'; // Default to USD for English
      default:
        return 'EUR'; // Default to EUR
    }
  }

  // Available currencies
  final List<Map<String, String>> _currencies = [
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
    {'code': 'CHF', 'symbol': 'CHF', 'name': 'Swiss Franc'},
    {'code': 'SEK', 'symbol': 'kr', 'name': 'Swedish Krona'},
    {'code': 'NOK', 'symbol': 'kr', 'name': 'Norwegian Krone'},
    {'code': 'DKK', 'symbol': 'kr', 'name': 'Danish Krone'},
  ];

  // Helper to format duration
  String _formatDuration(int hours, int minutes) {
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}min';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}min';
    }
  }

  // Helper to format price with currency
  String _formatPrice(String price, String currency) {
    final symbol = _currencies.firstWhere(
          (c) => c['code'] == currency,
          orElse: () => {'symbol': '\$'},
        )['symbol'] ??
        '\$';
    return '$symbol$price';
  }

  // Services data
  List<Map<String, dynamic>> _services = [
    {
      'name': 'Bridal Package',
      'description': 'Groom styling + consultation',
      'price': '200',
      'currency': 'EUR',
      'durationHours': 1,
      'durationMinutes': 0,
      'isPopular': true,
    },
    {
      'name': 'Bridal Package',
      'description': 'Complete bridal look + trial session',
      'price': '350',
      'currency': 'EUR',
      'durationHours': 1,
      'durationMinutes': 30,
      'isPopular': false,
    },
    {
      'name': 'Bridesmaid Package',
      'description': 'Individual styling + group discount',
      'price': '250',
      'currency': 'EUR',
      'durationHours': 1,
      'durationMinutes': 15,
      'isPopular': false,
    },
  ];

  // Getter for sorted services - popular ones first
  List<Map<String, dynamic>> get _sortedServices {
    final sorted = List<Map<String, dynamic>>.from(_services);
    sorted.sort((a, b) {
      final aPopular = a['isPopular'] == true ? 0 : 1;
      final bPopular = b['isPopular'] == true ? 0 : 1;
      return aPopular.compareTo(bPopular);
    });
    return sorted;
  }

  // Sample reviews data for highlighting
  final List<Map<String, dynamic>> _allReviews = [
    {
      'name': 'Sarah Johnson',
      'rating': 5,
      'date': '2 days ago',
      'text':
          'Absolutely stunning work! Cecilia made me feel like a queen on my wedding day. The attention to detail was incredible.',
      'service': 'Bridal Makeup',
      'imageUrl': 'https://i.pravatar.cc/150?img=12',
    },
    {
      'name': 'Emma Williams',
      'rating': 5,
      'date': '1 week ago',
      'text':
          'Professional and talented. Highly recommend! The makeup lasted all day and looked flawless in photos.',
      'service': 'Evening Makeup',
      'imageUrl': 'https://i.pravatar.cc/150?img=5',
    },
    {
      'name': 'Maria Garcia',
      'rating': 5,
      'date': '2 weeks ago',
      'text':
          'Great attention to detail and very friendly. Made me feel comfortable throughout the entire process.',
      'service': 'Natural Glam',
      'imageUrl': 'https://i.pravatar.cc/150?img=8',
    },
    {
      'name': 'Olivia Brown',
      'rating': 4,
      'date': '3 weeks ago',
      'text':
          'Amazing experience! The makeup artist was punctual and the results exceeded my expectations.',
      'service': 'Hair Styling',
      'imageUrl': 'https://i.pravatar.cc/150?img=10',
    },
    {
      'name': 'Sophie Wilson',
      'rating': 5,
      'date': '1 month ago',
      'text':
          'Beautiful work! The colors matched perfectly with my dress and the overall look was elegant.',
      'service': 'Bridal Makeup',
      'imageUrl': 'https://i.pravatar.cc/150?img=15',
    },
    {
      'name': 'Jessica Martinez',
      'rating': 4,
      'date': '1 month ago',
      'text':
          'Good service overall. The makeup was nice but took longer than expected.',
      'service': 'Photo Shoot',
      'imageUrl': 'https://i.pravatar.cc/150?img=20',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab ?? 'Profile';

    // Show highlighted photo in fullscreen after build
    if (widget.highlightedPhotoIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.highlightedPhotoIndex! < _portfolioItems.length) {
          _showFullScreenPhoto(context, widget.highlightedPhotoIndex!, false);
        }
      });
    }

    // Scroll to highlighted review after build
    if (widget.highlightedReviewId != null && widget.initialTab == 'Reviews') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Scroll down to show reviews section (approximately 800 pixels down + review index * 150)
        final reviewIndex = _highlightedReviewIndex ?? 0;
        final scrollOffset = 800.0 + (reviewIndex * 180.0);
        _scrollController.animateTo(
          scrollOffset,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Get highlighted review index from widget
  int? get _highlightedReviewIndex {
    if (widget.highlightedReviewId == null) return null;
    final indexStr = widget.highlightedReviewId!.replaceAll('review_', '');
    final index = int.tryParse(indexStr);
    if (index == null || index < 1) return null;
    return index - 1; // Convert to 0-based index
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            _buildProfileHeader(authProvider, isDark),
            const SizedBox(height: 12),

            // Preview Public Profile Button - Above tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PublicProfilePreviewScreen(
                        businessName: _businessName,
                        businessDescription: _businessDescription,
                        profileImageFile: _profileImageFile,
                        profileImagePath: _profileImagePath,
                        yearsOfExperience: _yearsOfExperience,
                        specialization: _aboutMe,
                        address: '$_salonStreet, $_salonPostalCode $_salonCity',
                        phone: _phone,
                        email: _email,
                        instagram: _instagram,
                        businessHours: _businessHours,
                        services: _services,
                        portfolioItems: _portfolioItems,
                        specializations: _specializations,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color:
                        isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                    border: Border.all(
                      color: const Color(0xFFF15E66),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.1 : 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Preview My Public Profile',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFF15E66),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tab Section - Modern Design
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 'Profile'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedTab == 'Profile'
                                ? const Color(0xFFF15E66)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Profile',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _selectedTab == 'Profile'
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 'Services'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedTab == 'Services'
                                ? const Color(0xFFF15E66)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Services',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _selectedTab == 'Services'
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 'Portfolio'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedTab == 'Portfolio'
                                ? const Color(0xFFF15E66)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Portfolio',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _selectedTab == 'Portfolio'
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 'Reviews'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedTab == 'Reviews'
                                ? const Color(0xFFF15E66)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Reviews',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _selectedTab == 'Reviews'
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[700]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Conditional content based on tab
            if (_selectedTab == 'Profile') ...[
              const SizedBox(height: 8),

              // Profile Visibility Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                  padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                    color:
                        isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey[300]!,
                      width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.1 : 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isProfilePublic
                              ? const Color(0xFFF15E66).withOpacity(0.15)
                              : Colors.grey.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _isProfilePublic
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 20,
                          color: _isProfilePublic
                              ? const Color(0xFFF15E66)
                              : (isDark ? Colors.grey[400] : Colors.grey[600]),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Profile Visibility',
                        style: TextStyle(
                                fontSize: 14,
                          fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isProfilePublic
                                  ? 'Your profile is visible to clients'
                                  : 'Your profile is hidden from clients',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isProfilePublic,
                        onChanged: (value) {
                          setState(() {
                            _isProfilePublic = value;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                value
                                    ? 'Profile is now visible to clients'
                                    : 'Profile is now hidden from clients',
                              ),
                              backgroundColor: const Color(0xFFF15E66),
                              duration: const Duration(milliseconds: 2000),
                      ),
                          );
                        },
                        activeColor: const Color(0xFFF15E66),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // About Me - Editable
              _buildSection(
                title: 'About Me',
                isDark: isDark,
                onEdit: () => _showEditProfessionalInfoDialog(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      'Experience',
                      _yearsOfExperience,
                      Icons.work_outline,
                      isDark,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: const Color(0xFFF15E66),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _aboutMe.isNotEmpty
                                ? _aboutMe
                                : 'Tell clients about yourself and your work...',
                            style: TextStyle(
                              fontSize: 13,
                              color: _aboutMe.isNotEmpty
                                  ? (isDark ? Colors.white : Colors.black87)
                                  : (isDark
                                      ? Colors.grey[500]
                                      : Colors.grey[500]),
                              fontStyle: _aboutMe.isEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Work Location & Address (Combined)
              _buildSection(
                title: 'Work Location',
                isDark: isDark,
                onEdit: () => _showEditWorkLocationAndAddressDialog(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Type - clean display
                    Row(
                      children: [
                        Icon(
                          _workLocationType == 'salon'
                              ? Icons.store_outlined
                              : _workLocationType == 'mobile'
                                  ? Icons.directions_car_outlined
                                  : Icons.swap_horiz_outlined,
                          size: 18,
                          color: const Color(0xFFF15E66),
                        ),
                        const SizedBox(width: 12),
                    Text(
                          _workLocationType == 'salon'
                              ? 'At my salon'
                              : _workLocationType == 'mobile'
                                  ? 'I travel to clients'
                                  : 'Salon & Mobile',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    // Salon Address - Only show if salon or both
                    if ((_workLocationType == 'salon' ||
                            _workLocationType == 'both') &&
                        _salonStreet.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: const Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _salonStreet,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$_salonPostalCode $_salonCity',
                      style: TextStyle(
                        fontSize: 13,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Contact Info - Editable
              _buildSection(
                title: 'Contact',
                isDark: isDark,
                onEdit: () => _showEditContactDialog(isDark),
                child: Column(
                  children: [
                    _buildContactItem(
                      'Phone',
                      _phone,
                      Icons.phone_outlined,
                      isDark,
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      'Email',
                      _email,
                      Icons.email_outlined,
                      isDark,
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      'Instagram',
                      _instagram,
                      Icons.image_outlined,
                      isDark,
                      isConnected: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Business Hours - Editable per dag
              _buildSection(
                title: 'Business Hours',
                isDark: isDark,
                onEdit: () => _showEditBusinessHoursDialog(isDark),
                child: Column(
                  children: [
                    _buildHoursRowDisplay('Monday', 'monday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Tuesday', 'tuesday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Wednesday', 'wednesday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Thursday', 'thursday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Friday', 'friday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Saturday', 'saturday', isDark),
                    const SizedBox(height: 8),
                    _buildHoursRowDisplay('Sunday', 'sunday', isDark),
                  ],
                ),
              ),
            ] else if (_selectedTab == 'Services') ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildServicesSection(isDark),
                  ],
                ),
              ),
            ] else if (_selectedTab == 'Portfolio') ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildPortfolioSection(isDark),
                  ],
                ),
              ),
            ] else if (_selectedTab == 'Reviews') ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildReviewsSection(isDark),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AuthProvider authProvider, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        bottom: 20,
        left: 20,
        right: 20,
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Profile Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture - Editable
              GestureDetector(
                onTap: () => _pickProfileImage(isDark),
                child: Stack(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _profileImageFile == null &&
                                _profileImagePath == null
                            ? const LinearGradient(
                                colors: [Color(0xFFA78BFA), Color(0xFFEC4899)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: _profileImageFile != null ||
                                _profileImagePath != null
                            ? Colors.transparent
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEC4899).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _profileImageFile != null
                            ? Image.file(
                                _profileImageFile!,
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildFallbackProfilePicture();
                                },
                              )
                            : _profileImagePath != null
                                ? Image.network(
                                    _profileImagePath!,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildFallbackProfilePicture();
                                    },
                                  )
                                : _buildFallbackProfilePicture(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0084FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                    // Edit icon overlay
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Name and Description - Combined Edit
              Expanded(
                child: GestureDetector(
                  onTap: () => _showEditProfileHeaderDialog(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      // Business Name with Edit icon
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _businessName,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color:
                                  isDark ? Colors.grey[800] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Verified Badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF34C759),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Verified',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                      // Description
                      Text(
                            _businessDescription,
                            style: TextStyle(
                              fontSize: 13,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                              height: 1.4,
                          ),
                        ),
                      ],
                    ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stats Row - Modern Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard('4.9', 'Rating', isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('280+', 'Reviews', isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('1.2k', 'Clients', isDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF15E66),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileHeaderDialog(bool isDark) {
    final TextEditingController nameController =
        TextEditingController(text: _businessName);
    final TextEditingController descController =
        TextEditingController(text: _businessDescription);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Edit Profile',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Business Name',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'Enter business name',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 2,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Subtitle',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'e.g., Professional Makeup Artist',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                setState(() {
                  _businessName = nameController.text.trim();
                  _businessDescription = descController.text.trim();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated'),
                    backgroundColor: Color(0xFFF15E66),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditBusinessNameDialog(bool isDark) {
    final TextEditingController nameController =
        TextEditingController(text: _businessName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Edit Business Name',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: nameController,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Enter business name',
            hintStyle:
                TextStyle(color: isDark ? Colors.grey[600] : Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                setState(() {
                  _businessName = nameController.text.trim();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Business name updated'),
                    backgroundColor: Color(0xFFF15E66),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDescriptionDialog(bool isDark) {
    final TextEditingController descController =
        TextEditingController(text: _businessDescription);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Edit Description',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: descController,
          maxLines: 3,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Enter business description',
            hintStyle:
                TextStyle(color: isDark ? Colors.grey[600] : Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              if (descController.text.trim().isNotEmpty) {
                setState(() {
                  _businessDescription = descController.text.trim();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Description updated'),
                    backgroundColor: Color(0xFFF15E66),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String value, String label, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF15E66),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.grey[500] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackProfilePicture() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA78BFA), Color(0xFFEC4899)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          'C',
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _pickProfileImage(bool isDark) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImageFile = File(image.path);
          _profileImagePath = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated'),
            backgroundColor: Color(0xFFF15E66),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildHoursRowDisplay(String day, String dayKey, bool isDark) {
    final dayData = _businessHours[dayKey] ??
        {'open': '00:00', 'close': '00:00', 'closed': 'true'};
    final isClosed = dayData['closed'] == 'true';
    final openTime = dayData['open'] ?? '00:00';
    final closeTime = dayData['close'] ?? '00:00';
    final displayText = isClosed ? 'Closed' : '$openTime - $closeTime';

    return _buildHoursRow(day, displayText);
  }

  void _showEditBusinessHoursDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Edit Business Hours',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDayHoursEditor('Monday', 'monday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Tuesday', 'tuesday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Wednesday', 'wednesday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Thursday', 'thursday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Friday', 'friday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Saturday', 'saturday', isDark),
              const SizedBox(height: 16),
              _buildDayHoursEditor('Sunday', 'sunday', isDark),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Business hours updated'),
                  backgroundColor: Color(0xFFF15E66),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHoursEditor(String day, String dayKey, bool isDark) {
    final dayData = _businessHours[dayKey] ??
        {'open': '09:00', 'close': '17:00', 'closed': 'false'};
    bool isClosed = dayData['closed'] == 'true';
    String openTime = dayData['open'] ?? '09:00';
    String closeTime = dayData['close'] ?? '17:00';

    return StatefulBuilder(
      builder: (context, setDialogState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Closed',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            value: isClosed,
            onChanged: (value) {
              setDialogState(() {
                isClosed = value;
                _businessHours[dayKey] = {
                  'open': openTime,
                  'close': closeTime,
                  'closed': value.toString(),
                };
              });
            },
            activeColor: const Color(0xFFF15E66),
          ),
          if (!isClosed) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final String? picked = await _showCustomTimePicker(
                        context,
                        isDark,
                        openTime,
                      );
                      if (picked != null) {
                        setDialogState(() {
                          openTime = picked;
                          _businessHours[dayKey] = {
                            'open': openTime,
                            'close': closeTime,
                            'closed': 'false',
                          };
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Open',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                openTime,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final String? picked = await _showCustomTimePicker(
                        context,
                        isDark,
                        closeTime,
                      );
                      if (picked != null) {
                        setDialogState(() {
                          closeTime = picked;
                          _businessHours[dayKey] = {
                            'open': openTime,
                            'close': closeTime,
                            'closed': 'false',
                          };
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                closeTime,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  TimeOfDay _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  Future<String?> _showCustomTimePicker(
    BuildContext context,
    bool isDark,
    String initialTime,
  ) async {
    final parts = initialTime.split(':');
    int selectedHour = int.tryParse(parts[0]) ?? 9;
    int selectedMinute = int.tryParse(parts[1]) ?? 0;

    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tijd opgeven',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Time Picker
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Hour
                    _buildTimeWheel(
                      context,
                      isDark,
                      selectedHour,
                      0,
                      23,
                      (value) {
                        setDialogState(() {
                          selectedHour = value;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      ':',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Minute
                    _buildTimeWheel(
                      context,
                      isDark,
                      selectedMinute,
                      0,
                      59,
                      (value) {
                        setDialogState(() {
                          selectedMinute = value;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        'Uur',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 80,
                      child: Text(
                        'Minuut',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        final timeString =
                            '${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}';
                        Navigator.pop(context, timeString);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF15E66),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeWheel(
    BuildContext context,
    bool isDark,
    int selectedValue,
    int min,
    int max,
    Function(int) onChanged,
  ) {
    return Container(
      width: 80,
      height: 120,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListWheelScrollView.useDelegate(
        itemExtent: 40,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(
          initialItem: selectedValue.clamp(min, max) - min,
        ),
        onSelectedItemChanged: (index) {
          onChanged(index + min);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            if (index < 0 || index > (max - min)) return const SizedBox();
            final value = index + min;
            final isSelected = value == selectedValue;
            return Center(
              child: Text(
                value.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: isSelected ? 28 : 20,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? (isDark ? Colors.white : Colors.black87)
                      : (isDark ? Colors.grey[500] : Colors.grey[400]),
                ),
              ),
            );
          },
          childCount: max - min + 1,
        ),
      ),
    );
  }

  void _showEditProfessionalInfoDialog(bool isDark) {
    // Normalize the experience value to match dropdown options
    String normalizedExperience = _yearsOfExperience;
    if (normalizedExperience.isNotEmpty) {
      normalizedExperience = normalizedExperience.toLowerCase();
      // Map old values to new dropdown options
      if (normalizedExperience.contains('<1') || normalizedExperience.contains('< 1')) {
        normalizedExperience = '< 1 year';
      } else if (normalizedExperience.contains('10+') || normalizedExperience.contains('15+')) {
        normalizedExperience = '10+ years';
      } else {
        // Extract number and map to range
        final numberMatch = RegExp(r'(\d+)').firstMatch(normalizedExperience);
        if (numberMatch != null) {
          final number = int.tryParse(numberMatch.group(1) ?? '');
          if (number != null) {
            if (number == 1 || number == 2) {
              normalizedExperience = '1–2 years';
            } else if (number >= 3 && number <= 5) {
              normalizedExperience = '3–5 years';
            } else if (number >= 6 && number <= 10) {
              normalizedExperience = '6–10 years';
            } else if (number > 10) {
              normalizedExperience = '10+ years';
            } else {
              normalizedExperience = '< 1 year';
            }
          }
        }
      }
    }
    
    final TextEditingController yearsController =
        TextEditingController(text: normalizedExperience);
    final TextEditingController aboutMeController =
        TextEditingController(text: _aboutMe);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'About Me',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: yearsController.text.isNotEmpty && [
                  '< 1 year',
                  '1–2 years',
                  '3–5 years',
                  '6–10 years',
                  '10+ years',
                ].any((opt) => opt.toLowerCase() == yearsController.text.toLowerCase())
                    ? [
                        '< 1 year',
                        '1–2 years',
                        '3–5 years',
                        '6–10 years',
                        '10+ years',
                      ].firstWhere(
                        (opt) => opt.toLowerCase() == yearsController.text.toLowerCase(),
                        orElse: () => yearsController.text,
                      )
                    : null,
                decoration: InputDecoration(
                  labelText: 'Experience',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'Select years of experience',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
                dropdownColor: isDark ? Colors.grey[800] : Colors.grey[100],
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                items: [
                  '< 1 year',
                  '1–2 years',
                  '3–5 years',
                  '6–10 years',
                  '10+ years',
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    yearsController.text = newValue;
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: aboutMeController,
                maxLines: 4,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'About my work',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'Tell clients about yourself...',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _yearsOfExperience = yearsController.text.trim();
                _aboutMe = aboutMeController.text.trim();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Professional information updated'),
                  backgroundColor: Color(0xFFF15E66),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditWorkLocationDialog(bool isDark) {
    String tempWorkLocationType = _workLocationType;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Work Location',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildWorkLocationOption(
                'At my salon',
                'Clients can book you at your salon',
                Icons.store_outlined,
                'salon',
                tempWorkLocationType,
                isDark,
                (value) => setDialogState(() => tempWorkLocationType = value),
              ),
              const SizedBox(height: 12),
              _buildWorkLocationOption(
                'I travel to clients',
                'Clients can book you at their location',
                Icons.directions_car_outlined,
                'mobile',
                tempWorkLocationType,
                isDark,
                (value) => setDialogState(() => tempWorkLocationType = value),
              ),
              const SizedBox(height: 12),
              _buildWorkLocationOption(
                'Flexible',
                'Clients can book at your salon or their location',
                Icons.swap_horiz_outlined,
                'both',
                tempWorkLocationType,
                isDark,
                (value) => setDialogState(() => tempWorkLocationType = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600]),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _workLocationType = tempWorkLocationType;
                });
                Navigator.pop(context);
              },
              child: const Text(
                'Save',
                style: TextStyle(
                    color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkLocationOption(
    String title,
    String subtitle,
    IconData icon,
    String value,
    String groupValue,
    bool isDark,
    Function(String) onChanged,
  ) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF15E66).withOpacity(0.08)
              : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFF15E66) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFFF15E66)
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[500] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: Color(0xFFF15E66), size: 20),
          ],
        ),
      ),
    );
  }

  void _showEditWorkLocationAndAddressDialog(bool isDark) {
    String tempWorkLocationType = _workLocationType;
    final TextEditingController streetController =
        TextEditingController(text: _salonStreet);
    final TextEditingController cityController =
        TextEditingController(text: _salonCity);
    final TextEditingController postalCodeController =
        TextEditingController(text: _salonPostalCode);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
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
                      Icons.location_on_outlined,
                      color: const Color(0xFFF15E66),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Work Location',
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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where do you work?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Location type options
                      _buildWorkLocationOption(
                        'At my salon',
                        'Clients can book you at your salon',
                        Icons.store_outlined,
                        'salon',
                        tempWorkLocationType,
                        isDark,
                        (value) =>
                            setModalState(() => tempWorkLocationType = value),
                      ),
                      const SizedBox(height: 12),
                      _buildWorkLocationOption(
                        'I travel to clients',
                        'Clients can book you at their location',
                        Icons.directions_car_outlined,
                        'mobile',
                        tempWorkLocationType,
                        isDark,
                        (value) =>
                            setModalState(() => tempWorkLocationType = value),
                      ),
                      const SizedBox(height: 12),
                      _buildWorkLocationOption(
                        'Flexible',
                        'Clients can book at your salon or their location',
                        Icons.swap_horiz_outlined,
                        'both',
                        tempWorkLocationType,
                        isDark,
                        (value) =>
                            setModalState(() => tempWorkLocationType = value),
                      ),
                      // Address fields - show when salon or both is selected
                      if (tempWorkLocationType == 'salon' ||
                          tempWorkLocationType == 'both') ...[
                        const SizedBox(height: 32),
                        Text(
                          'Salon Address',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: streetController,
                          style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(
                            labelText: 'Street & Number',
                            labelStyle: TextStyle(
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600]),
                            hintText: 'Keizersgracht 123',
                            hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[400]),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor:
                                isDark ? Colors.grey[800] : Colors.grey[100],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: postalCodeController,
                                style: TextStyle(
                                    color:
                                        isDark ? Colors.white : Colors.black87),
                                decoration: InputDecoration(
                                  labelText: 'Postal Code',
                                  labelStyle: TextStyle(
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600]),
                                  hintText: '1015 CJ',
                                  hintStyle: TextStyle(
                                      color: isDark
                                          ? Colors.grey[600]
                                          : Colors.grey[400]),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  filled: true,
                                  fillColor: isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: cityController,
                                style: TextStyle(
                                    color:
                                        isDark ? Colors.white : Colors.black87),
                                decoration: InputDecoration(
                                  labelText: 'City',
                                  labelStyle: TextStyle(
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600]),
                                  hintText: 'Amsterdam',
                                  hintStyle: TextStyle(
                                      color: isDark
                                          ? Colors.grey[600]
                                          : Colors.grey[400]),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  filled: true,
                                  fillColor: isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Save button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _workLocationType = tempWorkLocationType;
                        if (tempWorkLocationType == 'salon' ||
                            tempWorkLocationType == 'both') {
                          _salonStreet = streetController.text;
                          _salonCity = cityController.text;
                          _salonPostalCode = postalCodeController.text;
                        }
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Work location updated'),
                          backgroundColor: Color(0xFFF15E66),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

  void _showEditSalonAddressDialog(bool isDark) {
    final TextEditingController streetController =
        TextEditingController(text: _salonStreet);
    final TextEditingController cityController =
        TextEditingController(text: _salonCity);
    final TextEditingController postalCodeController =
        TextEditingController(text: _salonPostalCode);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Salon Address',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: streetController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Street & Number',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'Keizersgracht 123',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: postalCodeController,
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87),
                      decoration: InputDecoration(
                        labelText: 'Postal Code',
                        labelStyle: TextStyle(
                            color:
                                isDark ? Colors.grey[400] : Colors.grey[600]),
                        hintText: '1015 CJ',
                        hintStyle: TextStyle(
                            color:
                                isDark ? Colors.grey[600] : Colors.grey[400]),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: cityController,
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87),
                      decoration: InputDecoration(
                        labelText: 'City',
                        labelStyle: TextStyle(
                            color:
                                isDark ? Colors.grey[400] : Colors.grey[600]),
                        hintText: 'Amsterdam',
                        hintStyle: TextStyle(
                            color:
                                isDark ? Colors.grey[600] : Colors.grey[400]),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _salonStreet = streetController.text.trim();
                _salonCity = cityController.text.trim();
                _salonPostalCode = postalCodeController.text.trim();
              });
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditContactDialog(bool isDark) {
    final TextEditingController phoneController =
        TextEditingController(text: _phone);
    final TextEditingController emailController =
        TextEditingController(text: _email);
    final TextEditingController instagramController =
        TextEditingController(text: _instagram);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Edit Contact',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phoneController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Phone',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: '123-4567',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: 'contact@example.com',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: instagramController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  labelText: 'Instagram',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  hintText: '@username',
                  hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _phone = phoneController.text.trim();
                _email = emailController.text.trim();
                _instagram = instagramController.text.trim();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contact information updated'),
                  backgroundColor: Color(0xFFF15E66),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool isActive, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        color: isActive
            ? const Color(0xFFF15E66)
            : (isDark ? Colors.grey[400] : Colors.grey[600]),
        decoration: isActive ? TextDecoration.underline : TextDecoration.none,
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required bool isDark,
    required Widget child,
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFF15E66)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPortfolioPlaceholder(bool isDark) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Icon(Icons.image_outlined, size: 32, color: Colors.grey),
      ),
    );
  }

  Widget _buildContactItem(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    bool isConnected = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: const Color(0xFFF15E66)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        if (isConnected)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
            'Connected',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHoursRow(String day, [String? hours]) {
    return Builder(
      builder: (context) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        final isDark = themeProvider.isDarkMode(context);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              day,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            if (hours != null)
              Text(
                hours,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPortfolioSection(bool isDark) {
    final totalLikes = _portfolioItems.fold<int>(
      0,
      (sum, item) =>
          sum + (int.tryParse(item['likes']?.toString() ?? '0') ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with Stats
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Portfolio',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_portfolioItems.length} photos • $totalLikes total likes',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Action Buttons - Exact zoals afbeelding
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleUploadPhotos(isDark),
                  icon: Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: isDark ? Colors.grey[200] : const Color(0xFFE91E63),
                  ),
                  label: Text(
                    'Upload Photos',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          isDark ? Colors.grey[200] : const Color(0xFFE91E63),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.grey[800]?.withOpacity(0.5)
                        : const Color(0xFFFFE5E8).withOpacity(0.7),
                    side: BorderSide(
                      color: isDark
                          ? Colors.grey[500]!
                          : const Color(0xFFE91E63).withOpacity(0.6),
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleImportFromIG(isDark),
                  icon: Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: isDark ? Colors.grey[200] : const Color(0xFF9C27B0),
                  ),
                  label: Text(
                    'Import from IG',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          isDark ? Colors.grey[200] : const Color(0xFF9C27B0),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.grey[800]?.withOpacity(0.5)
                        : const Color(0xFFF3E5F5).withOpacity(0.7),
                    side: BorderSide(
                      color: isDark
                          ? Colors.grey[500]!
                          : const Color(0xFF9C27B0).withOpacity(0.6),
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Portfolio Grid - Clean and Modern
        if (_portfolioItems.isEmpty)
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 64,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No photos yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload photos to showcase your work',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: _portfolioItems.length,
              itemBuilder: (context, index) {
                final item = _portfolioItems[index];
                return GestureDetector(
                  onTap: () {
                    _showFullScreenPhoto(context, index, isDark);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Photo or placeholder gradient background
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: item['isFile'] == true &&
                                  item['imagePath'] != null
                              ? Image.file(
                                  File(item['imagePath']),
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        const Color(0xFF8B7355)
                                            .withOpacity(0.8),
                                        const Color(0xFF5D4037)
                                            .withOpacity(0.8),
                                      ],
                                    ),
                                  ),
                                ),
                        ),

                        // Most Popular Badge - top left (automatic based on likes)
                        if (_isMostPopular(index))
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF9800),
                                    Color(0xFFFF6F00),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF9800)
                                        .withOpacity(0.4),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'Most Popular',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),

                        // Edit button - top right
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              _showEditPhotoDialog(context, index, isDark);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),

                        // Photo info - bottom
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.8),
                                  Colors.black.withOpacity(0.0),
                                ],
                              ),
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.favorite,
                                  color: Color(0xFFF15E66),
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${item['likes'] ?? '0'} likes',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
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
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildServicesSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Specializations Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Specializations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () {
                  _showEditSpecializationsDialog(context, isDark);
                },
                child: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _specializations.map((spec) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5E8),
                  border: Border.all(
                    color: const Color(0xFFE91E63),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  spec,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE91E63),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),

        // Services & Pricing Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Services & Pricing',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () => _showEditServicesDialog(isDark),
                child: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Services List - sorted by popular first
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: List.generate(
              _sortedServices.length,
              (sortedIndex) {
                final service = _sortedServices[sortedIndex];
                // Find original index for editing
                final originalIndex = _services.indexWhere((s) =>
                    s['name'] == service['name'] &&
                    s['price'] == service['price']);
                return GestureDetector(
                  onTap: () {
                    _showEditServiceDialog(context, originalIndex, isDark);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                service['name'] ?? '',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            if (service['isPopular'] == true)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF15E66),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Popular',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatDuration(
                                    service['durationHours'] ?? 0,
                                    service['durationMinutes'] ?? 0,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              _formatPrice(
                                service['price']?.toString() ?? '0',
                                service['currency']?.toString() ?? 'EUR',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF15E66),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Add New Service Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showAddServiceDialog(isDark);
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add New Service'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF15E66),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection(bool isDark) {
    // Sample reviews data - uitgebreid
    final List<Map<String, dynamic>> allReviews = [
      {
        'id': 'review_1',
        'name': 'Sarah Johnson',
        'rating': 5,
        'date': '2 days ago',
        'text':
            'Absolutely stunning work! Cecilia made me feel like a queen on my wedding day. The attention to detail was incredible.',
        'service': 'Bridal Makeup',
        'imageUrl': 'https://i.pravatar.cc/150?img=12',
      },
      {
        'id': 'review_2',
        'name': 'Emma Williams',
        'rating': 5,
        'date': '1 week ago',
        'text':
            'Professional and talented. Highly recommend! The makeup lasted all day and looked flawless in photos.',
        'service': 'Evening Makeup',
        'imageUrl': 'https://i.pravatar.cc/150?img=5',
      },
      {
        'id': 'review_3',
        'name': 'Maria Garcia',
        'rating': 5,
        'date': '2 weeks ago',
        'text':
            'Great attention to detail and very friendly. Made me feel comfortable throughout the entire process.',
        'service': 'Natural Glam',
        'imageUrl': 'https://i.pravatar.cc/150?img=8',
      },
      {
        'id': 'review_4',
        'name': 'Olivia Brown',
        'rating': 4,
        'date': '3 weeks ago',
        'text':
            'Amazing experience! The makeup artist was punctual and the results exceeded my expectations.',
        'service': 'Hair Styling',
        'imageUrl': 'https://i.pravatar.cc/150?img=10',
      },
      {
        'id': 'review_5',
        'name': 'Sophie Wilson',
        'rating': 5,
        'date': '1 month ago',
        'text':
            'Beautiful work! The colors matched perfectly with my dress and the overall look was elegant.',
        'service': 'Bridal Makeup',
        'imageUrl': 'https://i.pravatar.cc/150?img=15',
      },
      {
        'id': 'review_6',
        'name': 'Jessica Martinez',
        'rating': 4,
        'date': '1 month ago',
        'text':
            'Good service overall. The makeup was nice but took longer than expected.',
        'service': 'Photo Shoot',
        'imageUrl': 'https://i.pravatar.cc/150?img=20',
      },
    ];

    // Filter reviews based on selected filter
    List<Map<String, dynamic>> filteredReviews = allReviews;
    if (_selectedReviewFilter == '5 Stars') {
      filteredReviews = allReviews.where((r) => r['rating'] == 5).toList();
    } else if (_selectedReviewFilter == '4 Stars') {
      filteredReviews = allReviews.where((r) => r['rating'] == 4).toList();
    } else if (_selectedReviewFilter == '3 Stars') {
      filteredReviews = allReviews.where((r) => r['rating'] == 3).toList();
    } else if (_selectedReviewFilter == '2 Stars') {
      filteredReviews = allReviews.where((r) => r['rating'] == 2).toList();
    } else if (_selectedReviewFilter == '1 Star') {
      filteredReviews = allReviews.where((r) => r['rating'] == 1).toList();
    }

    // Sort reviews
    if (_selectedReviewSort == 'Most Recent') {
      // Already sorted by date (newest first)
    } else if (_selectedReviewSort == 'Oldest First') {
      filteredReviews = filteredReviews.reversed.toList();
    } else if (_selectedReviewSort == 'Highest Rated') {
      filteredReviews
          .sort((a, b) => (b['rating'] as int).compareTo(a['rating'] as int));
    } else if (_selectedReviewSort == 'Lowest Rated') {
      filteredReviews
          .sort((a, b) => (a['rating'] as int).compareTo(b['rating'] as int));
    }

    // Calculate stats
    final totalReviews = allReviews.length;
    final averageRating =
        allReviews.map((r) => r['rating'] as int).reduce((a, b) => a + b) /
            totalReviews;
    final ratingDistribution = {
      5: allReviews.where((r) => r['rating'] == 5).length,
      4: allReviews.where((r) => r['rating'] == 4).length,
      3: allReviews.where((r) => r['rating'] == 3).length,
      2: allReviews.where((r) => r['rating'] == 2).length,
      1: allReviews.where((r) => r['rating'] == 1).length,
    };

    // Transform reviews data to match AllReviewsScreen format
    final List<Map<String, dynamic>> transformedReviews = allReviews.map((review) {
      return {
        'id': review['id'] as String,
        'name': review['name'] as String,
        'review': review['text'] as String,
        'rating': review['rating'] as int,
        'date': review['date'] as String,
        'imageUrl': review['imageUrl'] as String?,
        'service': review['service'] as String?,
      };
    }).toList();

    // Get MUA data from AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final muaData = {
      'name': _businessName,
      'shortBio': _businessDescription,
      'rating': averageRating,
      'review_count': totalReviews,
    };

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviews & Ratings Header with View All button
          RatingsHeader(
            onViewAll: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AllReviewsScreen(
                    muaData: muaData,
                    reviews: transformedReviews,
                    averageRating: averageRating,
                    totalReviews: totalReviews,
                    ratingDistribution: ratingDistribution,
                    allowReplies: true,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          // Overview Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF2D1B1B), const Color(0xFF1E1E1E)]
                    : [const Color(0xFFFFF3E0), Colors.white],
              ),
              borderRadius: BorderRadius.circular(16),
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
                // Left: Overall Rating
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE91E63),
                          height: 1.0,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(
                          5,
                          (index) => const Icon(
                            Icons.star,
                            color: Color(0xFFFFD700), // GEEL
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.rate_review_outlined,
                            size: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$totalReviews reviews',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[300] : Colors.black87,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                // Right: Rating Distribution
                Expanded(
                  flex: 3,
                  child: Column(
                    children: List.generate(5, (stars) {
                      final rating = 5 - stars;
                      final count = ratingDistribution[rating] ?? 0;
                      final percentage =
                          totalReviews > 0 ? count / totalReviews : 0.0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 12,
                              child: Text(
                                '$rating',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star,
                              color: Color(0xFFFFD700), // GEEL
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Stack(
                                children: [
                                  Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color: isDark
                                          ? Colors.grey[800]
                                          : Colors.grey[200],
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: percentage,
                                    child: Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        gradient: const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFFFF8A65),
                                            Color(0xFFFFB3BA),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 35,
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.normal,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Filter and Sort Section
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showReviewFilterDialog(isDark),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.filter_list,
                          size: 18,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedReviewFilter,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _showReviewSortDialog(isDark),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sort,
                    size: 18,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Reviews List
          ...filteredReviews.asMap().entries.map((entry) {
            final index = entry.key;
            final review = entry.value;
            final isHighlighted = _highlightedReviewIndex != null &&
                allReviews.indexOf(review) == _highlightedReviewIndex;
            return _buildReviewCard(review, isDark,
                _reviewReplies[review['id'] as String? ?? ''], isHighlighted);
          }),
          if (filteredReviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_outline,
                      size: 64,
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No reviews found',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(
      Map<String, dynamic> review, bool isDark, String? existingReply,
      [bool isHighlighted = false]) {
    final reviewId = review['id'] as String? ?? '';
    final name = review['name'] as String;
    final rating = review['rating'] as int;
    final date = review['date'] as String;
    final text = review['text'] as String;
    final service = review['service'] as String?;
    final imageUrl = review['imageUrl'] as String?;
    final hasReply = existingReply != null && existingReply.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildReviewAvatar(name);
                        },
                      )
                    : _buildReviewAvatar(name),
              ),
              const SizedBox(width: 12),
              // Review Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name and Rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              if (service != null) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF15E66)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    service,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFF15E66),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            ...List.generate(
                            5,
                            (index) => Icon(
                              Icons.star,
                                size: 14,
                              color: index < rating
                                  ? const Color(0xFFFFD700) // GEEL
                                  : Colors.grey[300]!,
                            ),
                          ),
                            const SizedBox(width: 4),
                            Text(
                              '($rating.0)',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Date
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Review Text
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Reply Section
                    if (hasReply) ...[
                      Container(
                        margin: const EdgeInsets.only(left: 0),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[900] : Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                isDark ? Colors.grey[800]! : Colors.grey[200]!,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Your reply',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _reviewReplies.remove(reviewId);
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Reply deleted'),
                                        backgroundColor: Color(0xFFF15E66),
                                        duration: Duration(milliseconds: 1500),
                                      ),
                                    );
                                  },
                                  child: Icon(
                                    Icons.delete_outline,
                                    size: 16,
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _showReplyDialog(
                                      isDark, reviewId, existingReply),
                                  child: Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              existingReply,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.grey[300]
                                    : Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Reply Button - Always visible if no reply yet
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _showReplyDialog(isDark, reviewId, null),
                            icon: const Icon(
                              Icons.reply_outlined,
                              size: 16,
                              color: Color(0xFFF15E66),
                            ),
                            label: const Text(
                              'Reply',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFF15E66),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewAvatar(String name) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA78BFA), Color(0xFFEC4899)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showReviewFilterDialog(bool isDark) {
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
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...[
                    'All Reviews',
                    '5 Stars',
                    '4 Stars',
                    '3 Stars',
                    '2 Stars',
                    '1 Star',
                  ].map((option) => GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedReviewFilter = option;
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isDark
                                    ? Colors.grey[800]!
                                    : Colors.grey[200]!,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                option,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              if (_selectedReviewFilter == option)
                                Icon(
                                  Icons.check,
                                  color: const Color(0xFFF15E66),
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReviewSortDialog(bool isDark) {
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
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sort Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...[
                    'Most Recent',
                    'Oldest First',
                    'Highest Rated',
                    'Lowest Rated',
                  ].map((option) => GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedReviewSort = option;
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isDark
                                    ? Colors.grey[800]!
                                    : Colors.grey[200]!,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                option,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              if (_selectedReviewSort == option)
                                Icon(
                                  Icons.check,
                                  color: const Color(0xFFF15E66),
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReplyDialog(bool isDark, String reviewId, String? existingReply) {
    final TextEditingController replyController =
        TextEditingController(text: existingReply ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          existingReply != null ? 'Edit Reply' : 'Reply to Review',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: TextField(
          controller: replyController,
          maxLines: 5,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Write your reply...',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFF15E66),
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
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
          ElevatedButton(
            onPressed: () {
              final replyText = replyController.text.trim();
              if (replyText.isNotEmpty) {
                setState(() {
                  _reviewReplies[reviewId] = replyText;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(existingReply != null
                        ? 'Reply updated'
                        : 'Reply posted'),
                    backgroundColor: const Color(0xFFF15E66),
                    duration: const Duration(milliseconds: 1500),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Post Reply'),
          ),
        ],
      ),
    );
  }

  void _showVisibilityDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Profile Visibility',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isProfilePublic
                  ? 'Your profile is currently visible to clients. They can find and book you through the app.'
                  : 'Your profile is currently hidden. Clients cannot find or book you through the app.',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: Text(
                'Make profile visible',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                _isProfilePublic
                    ? 'Your profile is visible to clients'
                    : 'Your profile is hidden from clients',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              value: _isProfilePublic,
              onChanged: (value) {
                setState(() {
                  _isProfilePublic = value;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value
                          ? 'Profile is now visible to clients'
                          : 'Profile is now hidden from clients',
                    ),
                    backgroundColor: const Color(0xFFF15E66),
                    duration: const Duration(milliseconds: 2000),
                  ),
                );
              },
              activeColor: const Color(0xFFF15E66),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleUploadPhotos(bool isDark) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _portfolioItems.add({
            'likes': '0',
            'imagePath': image.path,
            'isFile': true,
          });
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo uploaded successfully!'),
              backgroundColor: Color(0xFFF15E66),
              duration: Duration(milliseconds: 1500),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading photo: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(milliseconds: 2000),
          ),
        );
      }
    }
  }

  Future<void> _handleImportFromIG(bool isDark) async {
    showDialog(
      context: context,
      builder: (dialogContext) => _InstagramImportDialog(
        isDark: isDark,
        onImport: (photos) {
          setState(() {
            for (var photo in photos) {
              _portfolioItems.add({
                'likes': photo['likes'],
                'imagePath': photo['url'],
                'isFromIG': true,
              });
            }
          });
          Navigator.pop(dialogContext);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
        content: Text(
                '${photos.length} photo${photos.length > 1 ? 's' : ''} imported successfully!',
              ),
              backgroundColor: const Color(0xFF9C27B0),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showFullScreenPhoto(BuildContext context, int index, bool isDark) {
    if (index < 0 || index >= _portfolioItems.length) return;

    final item = _portfolioItems[index];

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Full screen image
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Container(
                  width: MediaQuery.of(dialogContext).size.width,
                  height: MediaQuery.of(dialogContext).size.height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF8B7355).withOpacity(0.9),
                        const Color(0xFF5D4037).withOpacity(0.9),
                      ],
                    ),
                  ),
                  child: item['isFile'] == true && item['imagePath'] != null
                      ? Image.file(
                          File(item['imagePath']),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFF8B7355),
                                    const Color(0xFF5D4037),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF8B7355),
                                const Color(0xFF5D4037),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
            // Edit button
            Positioned(
              top: 40,
              right: 70,
              child: IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: Colors.white, size: 28),
                onPressed: () {
                  // Show edit dialog directly in the full-screen viewer
                  if (index >= 0 && index < _portfolioItems.length) {
                    _showEditPhotoDialog(dialogContext, index, isDark);
                  }
                },
              ),
            ),
            // Photo info at bottom
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: Color(0xFFF15E66),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item['likes'] ?? '0'} likes',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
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

  void _showEditPhotoDialog(BuildContext context, int index, bool isDark) {
    final photo = _portfolioItems[index];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C20) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Replace Photo
                  ListTile(
                    leading: Icon(
                      Icons.photo_camera_outlined,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    title: Text(
                      'Replace Photo',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context); // Close bottom sheet
                      try {
                        final XFile? image = await _imagePicker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1200,
                          maxHeight: 1200,
                          imageQuality: 85,
                        );

                        if (image != null) {
                          if (mounted) {
                            setState(() {
                              _portfolioItems[index] = {
                                'likes': photo['likes'] ?? '0',
                                'imagePath': image.path,
                                'isFile': true,
                              };
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Photo replaced successfully!'),
                                backgroundColor: Color(0xFFF15E66),
                                duration: Duration(milliseconds: 1500),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error replacing photo: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  ),
                  // Crop Photo (placeholder)
                  ListTile(
                    leading: Icon(
                      Icons.crop_outlined,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    title: Text(
                      'Crop Photo',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context); // Close bottom sheet
                      // Show crop screen/dialog
                      _showCropPhotoDialog(context, index, isDark);
                    },
                  ),
                  const Divider(height: 1),
                  // Delete Photo
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'Delete Photo',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context); // Close bottom sheet
                      // Show delete confirmation dialog
                      _showDeletePhotoConfirmation(context, index, isDark);
                    },
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCropPhotoDialog(BuildContext context, int index, bool isDark) {
    final photo = _portfolioItems[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Crop Photo',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Preview of the photo
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: photo['isFile'] == true
                      ? FileImage(File(photo['imagePath']))
                      : AssetImage(photo['imagePath']) as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Crop feature coming soon! You will be able to adjust the crop area and save your changes.',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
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
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Crop feature will be available soon!'),
                  backgroundColor: Color(0xFFF15E66),
                  duration: Duration(milliseconds: 1500),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
            ),
            child: const Text(
              'OK',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeletePhotoConfirmation(
      BuildContext context, int index, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Delete Photo',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Preview of the photo to be deleted
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: _portfolioItems[index]['isFile'] == true
                      ? FileImage(File(_portfolioItems[index]['imagePath']))
                      : AssetImage(_portfolioItems[index]['imagePath'])
                          as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Are you sure you want to delete this photo? This action cannot be undone.',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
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
          ElevatedButton(
            onPressed: () {
              if (mounted) {
                setState(() {
                  _portfolioItems.removeAt(index);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Photo deleted successfully!'),
                    backgroundColor: Color(0xFFF15E66),
                    duration: Duration(milliseconds: 1500),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditSpecializationsDialog(BuildContext context, bool isDark) {
    final tempSpecializations = List<String>.from(_specializations);
    final predefinedSpecializations = [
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
    final tempCustomSpecializations = tempSpecializations
        .where((spec) => !predefinedSpecializations.contains(spec))
        .toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final TextEditingController customSpecController =
            TextEditingController();
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          title: Text(
            'Edit Specializations',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
              child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select your specializations:',
                  style: TextStyle(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                        ...predefinedSpecializations,
                        ...tempCustomSpecializations,
                  ].map((spec) {
                    final isSelected = tempSpecializations.contains(spec);
                        final isCustom =
                            tempCustomSpecializations.contains(spec);
                    return GestureDetector(
                      onTap: () {
                            setModalState(() {
                          if (isSelected) {
                            tempSpecializations.remove(spec);
                                if (isCustom) {
                                  tempCustomSpecializations.remove(spec);
                                }
                          } else {
                                if (tempSpecializations.length < 5) {
                              tempSpecializations.add(spec);
                            }
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFFFE5E8)
                                  : (isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100]),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFE91E63)
                                : (isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[300]!),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                          spec,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFFE91E63)
                                : (isDark
                                    ? Colors.grey[300]
                                    : Colors.grey[700]),
                          ),
                                ),
                                if (isCustom && isSelected) ...[
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        tempSpecializations.remove(spec);
                                        tempCustomSpecializations.remove(spec);
                                      });
                                    },
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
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
                    // Maximum reached message
                    if (tempSpecializations.length >= 5)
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
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tempSpecializations.length >= 5
                            ? (isDark
                                ? Colors.grey[800]!.withOpacity(0.5)
                                : Colors.grey[200]!.withOpacity(0.5))
                            : const Color(0xFFF15E66).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: tempSpecializations.length >= 5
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
                                color: tempSpecializations.length >= 5
                                    ? (isDark
                                        ? Colors.grey[600]
                                        : Colors.grey[400])
                                    : const Color(0xFFF15E66),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                Text(
                                'Add Custom Specialization',
                  style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: tempSpecializations.length >= 5
                                      ? (isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[500])
                                      : (isDark
                                          ? Colors.white
                                          : Colors.black87),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: customSpecController,
                            enabled: tempSpecializations.length < 5,
                            decoration: InputDecoration(
                              hintText: tempSpecializations.length >= 5
                                  ? 'Maximum reached'
                                  : 'Enter specialization name',
                              hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              suffixIcon: IconButton(
                                icon: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    gradient: tempSpecializations.length >= 5
                                        ? null
                                        : const LinearGradient(
                                            colors: [
                                              Color(0xFFF15E66),
                                              Color(0xFFE55A5A)
                                            ],
                                          ),
                                    color: tempSpecializations.length >= 5
                                        ? (isDark
                                            ? Colors.grey[700]
                                            : Colors.grey[300])
                                        : null,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    color: tempSpecializations.length >= 5
                                        ? (isDark
                                            ? Colors.grey[500]
                                            : Colors.grey[500])
                                        : Colors.white,
                                    size: 18,
                                  ),
                                ),
                                onPressed: tempSpecializations.length >= 5
                                    ? null
                                    : () {
                                        final specName =
                                            customSpecController.text.trim();
                                        if (specName.isNotEmpty &&
                                            !tempSpecializations
                                                .contains(specName) &&
                                            tempSpecializations.length < 5) {
                                          setModalState(() {
                                            tempCustomSpecializations
                                                .add(specName);
                                            tempSpecializations.add(specName);
                                            customSpecController.clear();
                                          });
                                        }
                                      },
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? const Color(0xFF2D2D2D)
                                  : Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.grey[600]!
                                      : Colors.grey[300]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: tempSpecializations.length >= 5
                                      ? (isDark
                                          ? Colors.grey[600]!
                                          : Colors.grey[300]!)
                                      : const Color(0xFFF15E66),
                                  width: 2,
                                ),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.grey[700]!
                                      : Colors.grey[300]!,
                                ),
                              ),
                            ),
                            style: TextStyle(
                              color: tempSpecializations.length >= 5
                                  ? (isDark
                                      ? Colors.grey[500]
                                      : Colors.grey[500])
                                  : (isDark ? Colors.white : Colors.black87),
                            ),
                            onSubmitted: tempSpecializations.length >= 5
                                ? null
                                : (value) {
                                    if (value.trim().isNotEmpty &&
                                        !tempSpecializations
                                            .contains(value.trim()) &&
                                        tempSpecializations.length < 5) {
                                      setModalState(() {
                                        tempCustomSpecializations
                                            .add(value.trim());
                                        tempSpecializations.add(value.trim());
                                        customSpecController.clear();
                                      });
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selected: ${tempSpecializations.length}/5',
                      style: TextStyle(
                        color: tempSpecializations.length >= 5
                            ? Colors.orange[700]
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    fontSize: 12,
                        fontWeight: tempSpecializations.length >= 5
                            ? FontWeight.w600
                            : FontWeight.normal,
                  ),
                ),
              ],
                ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  customSpecController.dispose();
                  Navigator.pop(dialogContext);
                },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _specializations = tempSpecializations;
                  });
                  customSpecController.dispose();
                  Navigator.pop(dialogContext);
                },
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Color(0xFFF15E66),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditServicesDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Services & Pricing',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Services List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _services.length,
                itemBuilder: (context, index) {
                  final service = _services[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['name'] ?? 'Service',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '€${service['price'] ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFF15E66),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '• ${_formatDuration(service['durationHours'] ?? 0, service['durationMinutes'] ?? 0)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            _showEditServiceDialog(context, index, isDark);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF15E66).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Color(0xFFF15E66),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Add Service Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddServiceDialog(isDark);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add New Service'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF15E66),
                    side: const BorderSide(color: Color(0xFFF15E66)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddServiceDialog(bool isDark) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final durationController = TextEditingController(text: '60');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Add New Service',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Service Name',
                labelStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600]),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
              ),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price (€)',
                      labelStyle: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                    ),
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: durationController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Duration (min)',
                      labelStyle: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                    ),
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  priceController.text.isNotEmpty) {
                // Parse total minutes and convert to hours + minutes
                final totalMinutes =
                    int.tryParse(durationController.text) ?? 60;
                final hours = totalMinutes ~/ 60;
                final minutes = totalMinutes % 60;

                setState(() {
                  _services.add({
                    'name': nameController.text.trim(),
                    'price': priceController.text.trim(),
                    'currency': 'EUR',
                    'durationHours': hours,
                    'durationMinutes': minutes,
                    'isPopular': false,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Service added!'),
                    backgroundColor: Color(0xFFF15E66),
                    duration: Duration(milliseconds: 1500),
                  ),
                );
              }
              },
              child: const Text(
              'Add',
                style: TextStyle(
                  color: Color(0xFFF15E66), fontWeight: FontWeight.bold),
              ),
            ),
          ],
      ),
    );
  }

  void _showEditServiceDialog(BuildContext context, int index, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (editContext) => _EditServiceScreen(
          service: _services[index],
          index: index,
          onSave: (updatedService) {
            // Close the edit screen first
            if (Navigator.of(editContext).canPop()) {
              Navigator.of(editContext).pop();
            }
            // Then update state after dialog is closed
            Future.delayed(const Duration(milliseconds: 200), () {
              if (mounted) {
                setState(() {
                  _services[index] = updatedService;
                });
                // Show success message
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Service updated successfully!'),
                      backgroundColor: Color(0xFFF15E66),
                      duration: Duration(milliseconds: 1500),
                    ),
                  );
                }
              }
            });
          },
          onDelete: () {
            // Close the edit screen first
            if (Navigator.of(editContext).canPop()) {
              Navigator.of(editContext).pop();
            }
            // Then update state after dialog is closed
            Future.delayed(const Duration(milliseconds: 200), () {
              if (mounted) {
                setState(() {
                  _services.removeAt(index);
                });
                // Show success message
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Service deleted!'),
                      backgroundColor: Color(0xFFF15E66),
                      duration: Duration(milliseconds: 1500),
                    ),
                  );
                }
              }
            });
          },
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String section, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _EditSectionScreen(
          section: section,
          initialData: {
            'yearsOfExperience': _yearsOfExperience,
            'aboutMe': _aboutMe,
            'address': '$_salonStreet, $_salonPostalCode $_salonCity',
            'phone': _phone,
            'email': _email,
            'instagram': _instagram,
            'businessHours': _businessHours,
            'portfolioItems': _portfolioItems,
          },
          onSave: (updatedData) {
            setState(() {
              _yearsOfExperience =
                  updatedData['yearsOfExperience'] ?? _yearsOfExperience;
              _aboutMe = updatedData['aboutMe'] ?? _aboutMe;
              // Address is now handled separately via salon address fields
              _phone = updatedData['phone'] ?? _phone;
              _email = updatedData['email'] ?? _email;
              _instagram = updatedData['instagram'] ?? _instagram;
              if (updatedData['businessHours'] != null) {
                _businessHours = Map<String, Map<String, String>>.from(
                  (updatedData['businessHours'] as Map).map(
                    (key, value) => MapEntry(
                      key.toString(),
                      Map<String, String>.from(value as Map),
                    ),
                  ),
                );
              }
              if (updatedData['portfolioItems'] != null) {
                _portfolioItems = List<Map<String, dynamic>>.from(
                    updatedData['portfolioItems']);
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$section updated successfully!'),
                backgroundColor: const Color(0xFFF15E66),
                duration: const Duration(milliseconds: 1500),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEditTextField(String label, String initialValue, bool isDark,
      Function(String) onChanged) {
    return TextField(
      controller: TextEditingController(text: initialValue),
      onChanged: onChanged,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFF15E66),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
      ),
    );
  }
}

class _InstagramImportDialog extends StatefulWidget {
  final bool isDark;
  final Function(List<Map<String, dynamic>>) onImport;

  const _InstagramImportDialog({
    required this.isDark,
    required this.onImport,
  });

  @override
  State<_InstagramImportDialog> createState() => _InstagramImportDialogState();
}

class _InstagramImportDialogState extends State<_InstagramImportDialog> {
  String? instagramUsername;
  bool isLoggedIn = false;
  bool isConnected = false;
  bool isLoadingPhotos = false;
  List<Map<String, dynamic>> availablePhotos = [];
  List<int> selectedPhotoIndices = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: widget.isDark ? const Color(0xFF1C1C20) : Colors.white,
      title: Text(
        isLoggedIn ? 'Import from Instagram' : 'Login to Instagram',
        style: TextStyle(
          color: widget.isDark ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isLoggedIn) ...[
                Text(
                  'Login with your Instagram account to import photos.',
                  style: TextStyle(
                    color: widget.isDark ? Colors.grey[300] : Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Open Instagram login page
                      final url = Uri.parse(
                          'https://www.instagram.com/accounts/login/');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(
                          url,
                          mode: LaunchMode.externalApplication,
                        );
                        // After opening Instagram, show loading and then proceed
                        setState(() {
                          isLoggedIn = true;
                          isLoadingPhotos = true;
                          instagramUsername =
                              'your_account'; // This would come from the actual login
                        });
                        // Simulate loading photos after login
                        Future.delayed(const Duration(seconds: 2), () {
                          setState(() {
                            isLoadingPhotos = false;
                            isConnected = true;
                            // Simulate available photos
                            availablePhotos = List.generate(
                              12,
                              (index) => {
                                'id': index,
                                'url':
                                    'https://via.placeholder.com/300x300/9C27B0/FFFFFF?text=Photo+${index + 1}',
                                'likes': (100 + index * 50).toString(),
                              },
                            );
                          });
                        });
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Could not open Instagram'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.login, color: Colors.white),
                    label: const Text(
                      'Login to Instagram',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9C27B0),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ] else if (!isConnected) ...[
                // Loading photos after login
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF9C27B0),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Loading your photos...',
                        style: TextStyle(
                          color: widget.isDark ? Colors.white : Colors.black87,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Logged in as @$instagramUsername',
                            style: TextStyle(
                              color:
                                  widget.isDark ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${availablePhotos.length} photos available',
                            style: TextStyle(
                              color: widget.isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isLoggedIn = false;
                          isConnected = false;
                          availablePhotos = [];
                          selectedPhotoIndices = [];
                        });
                      },
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.red[400],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Select photos to import:',
                  style: TextStyle(
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 300,
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: availablePhotos.length,
                    itemBuilder: (context, index) {
                      final isSelected = selectedPhotoIndices.contains(index);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedPhotoIndices.remove(index);
                            } else {
                              if (selectedPhotoIndices.length < 10) {
                                selectedPhotoIndices.add(index);
                              }
                            }
                          });
                        },
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF9C27B0)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  availablePhotos[index]['url'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    );
                                  },
                                ),
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF9C27B0),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (selectedPhotoIndices.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9C27B0).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: const Color(0xFF9C27B0),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${selectedPhotoIndices.length} photo${selectedPhotoIndices.length > 1 ? 's' : ''} selected',
                            style: TextStyle(
                              color: const Color(0xFF9C27B0),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: TextStyle(
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ),
        if (isConnected)
          ElevatedButton(
            onPressed: selectedPhotoIndices.isEmpty
                ? null
                : () {
                    final selectedPhotos = selectedPhotoIndices
                        .map((index) => availablePhotos[index])
                        .toList();
                    widget.onImport(selectedPhotos);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9C27B0),
              disabledBackgroundColor: Colors.grey[400],
            ),
            child: const Text(
              'Import Selected',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _EditSectionScreen extends StatefulWidget {
  final String section;
  final Map<String, dynamic> initialData;
  final Function(Map<String, dynamic>) onSave;

  const _EditSectionScreen({
    required this.section,
    required this.initialData,
    required this.onSave,
  });

  @override
  State<_EditSectionScreen> createState() => _EditSectionScreenState();
}

class _EditSectionScreenState extends State<_EditSectionScreen> {
  late TextEditingController yearsController;
  late TextEditingController specializationController;
  late TextEditingController addressController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController instagramController;
  late TextEditingController mondayFridayController;
  late TextEditingController saturdayController;
  late TextEditingController sundayController;
  late TextEditingController portfolioPhotosController;
  late TextEditingController portfolioLikesController;

  @override
  void initState() {
    super.initState();
    yearsController = TextEditingController(
        text: widget.initialData['yearsOfExperience'] ?? '');
    specializationController =
        TextEditingController(text: widget.initialData['specialization'] ?? '');
    addressController =
        TextEditingController(text: widget.initialData['address'] ?? '');
    phoneController =
        TextEditingController(text: widget.initialData['phone'] ?? '');
    emailController =
        TextEditingController(text: widget.initialData['email'] ?? '');
    instagramController =
        TextEditingController(text: widget.initialData['instagram'] ?? '');

    final hours =
        widget.initialData['businessHours'] as Map<String, String>? ?? {};
    mondayFridayController =
        TextEditingController(text: hours['monday_friday'] ?? '');
    saturdayController = TextEditingController(text: hours['saturday'] ?? '');
    sundayController = TextEditingController(text: hours['sunday'] ?? '');

    portfolioPhotosController = TextEditingController(
        text: widget.initialData['portfolioPhotos']?.toString() ?? '');
    portfolioLikesController = TextEditingController(
        text: widget.initialData['portfolioLikes']?.toString() ?? '');
  }

  @override
  void dispose() {
    yearsController.dispose();
    specializationController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    instagramController.dispose();
    mondayFridayController.dispose();
    saturdayController.dispose();
    sundayController.dispose();
    portfolioPhotosController.dispose();
    portfolioLikesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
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
          icon: Icon(Icons.arrow_back_ios,
              color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit ${widget.section}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 100),
        child: Column(
          children: [
            if (widget.section == 'Professional Information') ...[
              _buildExperienceDropdown(yearsController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget(
                  'Specialization', specializationController, isDark,
                  maxLines: 3),
            ] else if (widget.section == 'Contact & Location') ...[
              _buildTextFieldWidget('Address', addressController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget('Phone', phoneController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget('Email', emailController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget('Instagram', instagramController, isDark),
            ] else if (widget.section == 'Business Hours') ...[
              _buildTextFieldWidget(
                  'Monday - Friday', mondayFridayController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget('Saturday', saturdayController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget('Sunday', sundayController, isDark),
            ] else if (widget.section == 'Portfolio') ...[
              _buildTextFieldWidget(
                  'Total Photos', portfolioPhotosController, isDark),
              const SizedBox(height: 16),
              _buildTextFieldWidget(
                  'Total Likes', portfolioLikesController, isDark),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFFF15E66)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFFF15E66),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final updatedData = <String, dynamic>{};

                    if (widget.section == 'Professional Information') {
                      updatedData['yearsOfExperience'] = yearsController.text;
                      updatedData['specialization'] =
                          specializationController.text;
                    } else if (widget.section == 'Contact & Location') {
                      updatedData['address'] = addressController.text;
                      updatedData['phone'] = phoneController.text;
                      updatedData['email'] = emailController.text;
                      updatedData['instagram'] = instagramController.text;
                    } else if (widget.section == 'Business Hours') {
                      updatedData['businessHours'] = {
                        'monday_friday': mondayFridayController.text,
                        'saturday': saturdayController.text,
                        'sunday': sundayController.text,
                      };
                    } else if (widget.section == 'Portfolio') {
                      updatedData['portfolioPhotos'] =
                          int.tryParse(portfolioPhotosController.text) ?? 0;
                      updatedData['portfolioLikes'] =
                          int.tryParse(portfolioLikesController.text) ?? 0;
                    }

                    widget.onSave(updatedData);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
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

  Widget _buildExperienceDropdown(TextEditingController controller, bool isDark) {
    final experienceOptions = [
      '< 1 year',
      '1–2 years',
      '3–5 years',
      '6–10 years',
      '10+ years',
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Years of Experience',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: controller.text.isNotEmpty && experienceOptions.any(
                  (opt) => opt.toLowerCase() == controller.text.toLowerCase())
              ? experienceOptions.firstWhere(
                  (opt) => opt.toLowerCase() == controller.text.toLowerCase(),
                  orElse: () => controller.text,
                )
              : null,
          decoration: InputDecoration(
            hintText: 'Select years of experience',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFF15E66),
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
          ),
          dropdownColor: isDark ? Colors.grey[900] : Colors.grey[50],
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          items: experienceOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              controller.text = newValue;
            }
          },
        ),
      ],
    );
  }

  Widget _buildTextFieldWidget(
      String label, TextEditingController controller, bool isDark,
      {int maxLines = 1}) {
    // Limit Experience field to single line and max 20 characters
    final isExperienceField = label.toLowerCase().contains('experience');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: isExperienceField ? 1 : maxLines,
          maxLength: isExperienceField ? 20 : null,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            counterText: isExperienceField ? '' : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFF15E66),
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
          ),
        ),
      ],
    );
  }
}

class _EditServiceScreen extends StatefulWidget {
  final Map<String, dynamic> service;
  final int index;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onDelete;

  const _EditServiceScreen({
    required this.service,
    required this.index,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<_EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<_EditServiceScreen> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  String selectedCurrency = 'EUR';
  int durationHours = 1;
  int durationMinutes = 0;
  bool isPopular = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.service['name'] ?? '');

    // Handle old format (price with currency symbol) or new format
    final priceValue = widget.service['price']?.toString() ?? '0';
    if (priceValue.startsWith('\$') ||
        priceValue.startsWith('€') ||
        priceValue.startsWith('£')) {
      // Old format - extract number
      priceController = TextEditingController(
          text: priceValue.replaceAll(RegExp(r'[^\d.]'), ''));
    } else {
      priceController = TextEditingController(text: priceValue);
    }

    selectedCurrency = widget.service['currency']?.toString() ?? 'EUR';
    final durationStr = widget.service['duration']?.toString();
    durationHours = widget.service['durationHours'] ??
        (durationStr != null && durationStr.contains('hour') ? 1 : 0);
    durationMinutes = widget.service['durationMinutes'] ?? 0;
    isPopular = widget.service['isPopular'] == true;
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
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
          icon: Icon(Icons.arrow_back_ios,
              color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Service',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFF15E66)),
            onPressed: () {
              widget.onDelete();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 100),
        child: Column(
          children: [
            _buildServiceTextField('Service Name', nameController, isDark),
            const SizedBox(height: 16),
            // Price with Currency Selector
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: selectedCurrency,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFF15E66),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor:
                              isDark ? Colors.grey[900] : Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                        dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'EUR', child: Text('EUR (€)')),
                          DropdownMenuItem(
                              value: 'USD', child: Text('USD (\$)')),
                          DropdownMenuItem(
                              value: 'GBP', child: Text('GBP (£)')),
                          DropdownMenuItem(value: 'CHF', child: Text('CHF')),
                          DropdownMenuItem(
                              value: 'SEK', child: Text('SEK (kr)')),
                          DropdownMenuItem(
                              value: 'NOK', child: Text('NOK (kr)')),
                          DropdownMenuItem(
                              value: 'DKK', child: Text('DKK (kr)')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCurrency = value ?? 'EUR';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[500] : Colors.grey[400],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFF15E66),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor:
                              isDark ? Colors.grey[900] : Colors.grey[50],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Duration Picker
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Duration',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hours',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? Colors.grey[900] : Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: DropdownButtonFormField<int>(
                              value: durationHours,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              dropdownColor:
                                  isDark ? Colors.grey[800] : Colors.white,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              items: List.generate(24, (index) => index)
                                  .map((hour) {
                                return DropdownMenuItem(
                                  value: hour,
                                  child: Text('$hour h'),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  durationHours = value ?? 0;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Minutes',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? Colors.grey[900] : Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: TextFormField(
                              initialValue: durationMinutes.toString(),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: '0',
                                hintStyle: TextStyle(
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[400],
                                ),
                                suffixText: 'min',
                                suffixStyle: TextStyle(
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  durationMinutes = int.tryParse(value) ?? 0;
                                  if (durationMinutes > 59)
                                    durationMinutes = 59;
                                  if (durationMinutes < 0) durationMinutes = 0;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey[800]?.withOpacity(0.5)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Total: ${durationHours > 0 || durationMinutes > 0 ? "${durationHours > 0 ? "${durationHours}h " : ""}${durationMinutes > 0 ? "${durationMinutes}min" : ""}" : "0min"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: isPopular,
                  onChanged: (value) {
                    setState(() {
                      isPopular = value ?? false;
                    });
                  },
                  activeColor: const Color(0xFFF15E66),
                ),
                const SizedBox(width: 8),
                Text(
                  'Mark as Popular',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFFF15E66)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFFF15E66),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isEmpty ||
                        priceController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                          backgroundColor: Color(0xFFF15E66),
                        ),
                      );
                      return;
                    }
                    // Save the service first
                    widget.onSave({
                      'name': nameController.text,
                      'price': priceController.text,
                      'currency': selectedCurrency,
                      'durationHours': durationHours,
                      'durationMinutes': durationMinutes,
                      'isPopular': isPopular,
                    });
                    // Then close the dialog - use Navigator.of(context).pop() for better context handling
                    if (mounted && Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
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

  Widget _buildServiceTextField(
      String label, TextEditingController controller, bool isDark,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFF15E66),
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
          ),
        ),
      ],
    );
  }
}

class _AddServiceScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const _AddServiceScreen({required this.onSave});

  @override
  State<_AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<_AddServiceScreen> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  String selectedCurrency = 'EUR';
  int durationHours = 1;
  int durationMinutes = 0;
  bool isPopular = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    priceController = TextEditingController();

    // Auto-detect currency based on locale
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final locale = languageProvider.locale.languageCode;
    if (locale == 'nl' || locale == 'de' || locale == 'fr' || locale == 'es') {
      selectedCurrency = 'EUR';
    } else if (locale == 'en') {
      selectedCurrency = 'USD';
    } else {
      selectedCurrency = 'EUR'; // Default
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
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
          icon: Icon(Icons.arrow_back_ios,
              color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add New Service',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 100),
        child: Column(
          children: [
            _buildServiceTextField('Service Name', nameController, isDark),
            const SizedBox(height: 16),
            // Price with Currency Selector
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: selectedCurrency,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFF15E66),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor:
                              isDark ? Colors.grey[900] : Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                        dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'EUR', child: Text('EUR (€)')),
                          DropdownMenuItem(
                              value: 'USD', child: Text('USD (\$)')),
                          DropdownMenuItem(
                              value: 'GBP', child: Text('GBP (£)')),
                          DropdownMenuItem(value: 'CHF', child: Text('CHF')),
                          DropdownMenuItem(
                              value: 'SEK', child: Text('SEK (kr)')),
                          DropdownMenuItem(
                              value: 'NOK', child: Text('NOK (kr)')),
                          DropdownMenuItem(
                              value: 'DKK', child: Text('DKK (kr)')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCurrency = value ?? 'EUR';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[500] : Colors.grey[400],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFF15E66),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor:
                              isDark ? Colors.grey[900] : Colors.grey[50],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Duration Picker
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Duration',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hours',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? Colors.grey[900] : Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: DropdownButtonFormField<int>(
                              value: durationHours,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              dropdownColor:
                                  isDark ? Colors.grey[800] : Colors.white,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              items: List.generate(24, (index) => index)
                                  .map((hour) {
                                return DropdownMenuItem(
                                  value: hour,
                                  child: Text('$hour h'),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  durationHours = value ?? 0;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Minutes',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? Colors.grey[900] : Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: TextFormField(
                              initialValue: durationMinutes.toString(),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: '0',
                                hintStyle: TextStyle(
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[400],
                                ),
                                suffixText: 'min',
                                suffixStyle: TextStyle(
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  durationMinutes = int.tryParse(value) ?? 0;
                                  if (durationMinutes > 59)
                                    durationMinutes = 59;
                                  if (durationMinutes < 0) durationMinutes = 0;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey[800]?.withOpacity(0.5)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Total: ${durationHours > 0 || durationMinutes > 0 ? "${durationHours > 0 ? "${durationHours}h " : ""}${durationMinutes > 0 ? "${durationMinutes}min" : ""}" : "0min"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: isPopular,
                  onChanged: (value) {
                    setState(() {
                      isPopular = value ?? false;
                    });
                  },
                  activeColor: const Color(0xFFF15E66),
                ),
                const SizedBox(width: 8),
                Text(
                  'Mark as Popular',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFFF15E66)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFFF15E66),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isEmpty ||
                        priceController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                          backgroundColor: Color(0xFFF15E66),
                        ),
                      );
                      return;
                    }
                    if (nameController.text.isEmpty ||
                        priceController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                          backgroundColor: Color(0xFFF15E66),
                        ),
                      );
                      return;
                    }
                    // Save the service first
                    widget.onSave({
                      'name': nameController.text,
                      'price': priceController.text,
                      'currency': selectedCurrency,
                      'durationHours': durationHours,
                      'durationMinutes': durationMinutes,
                      'isPopular': isPopular,
                    });
                    // Then close the dialog
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Add Service',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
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

  Widget _buildServiceTextField(
      String label, TextEditingController controller, bool isDark,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFF15E66),
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class MuaProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _muas = [];
  List<Map<String, dynamic>> _favorites = [];
  Map<String, dynamic>? _selectedMua;
  bool _isLoading = false;
  String _searchQuery = '';
  Map<String, dynamic> _filters = {};
  String _sortBy = 'rating';

  List<Map<String, dynamic>> get muas => _muas;
  List<Map<String, dynamic>> get favorites => _favorites;
  Map<String, dynamic>? get selectedMua => _selectedMua;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  Map<String, dynamic> get filters => _filters;
  String get sortBy => _sortBy;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilters(Map<String, dynamic> newFilters) {
    _filters = newFilters;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void setSelectedMua(Map<String, dynamic>? mua) {
    _selectedMua = mua;
    notifyListeners();
  }

  Future<void> searchMuas() async {
    setLoading(true);

    await Future.delayed(const Duration(seconds: 1));

    _muas = [
      {
        'id': '1',
        'full_name': 'Sophie Anderson',
        'specialties': ['Bridal', 'Natural Glam', 'On-Location Services'],
        'rating': 4.8,
        'review_count': 127,
        'location': 'Amsterdam',
        'country': 'NL',
        'base_rate': 85,
        'profileImage': 'assets/images/placeholders/avatar1.jpg',
        'bio':
            'Professional makeup artist specializing in bridal and natural glam looks. With over 5 years of experience, I help clients feel confident and beautiful on their special day.',
        'shortBio': 'Bridal & natural glam specialist',
        'portfolio': [
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
        ],
        'phone': '+31 6 12345678',
        'email': 'sophie@muamatch.nl',
        'instagram': '@sophie_makeup_art',
        'experience': '5+ years',
        'languages': ['Nederlands', 'Engels'],
        'businessName': 'Sophie Beauty Studio',
        'businessAddress': 'Prinsengracht 123',
        'city': 'Amsterdam',
        'weekdayHours': '9:00 - 18:00',
        'saturdayHours': '10:00 - 16:00',
        'sundayHours': 'Closed',
      },
      {
        'id': '2',
        'full_name': 'Emma Martinez',
        'specialties': ['Soft Glam', 'Editorial'],
        'rating': 4.9,
        'review_count': 203,
        'location': 'Rotterdam',
        'country': 'NL',
        'base_rate': 95,
        'profileImage': 'assets/images/placeholders/avatar2.jpg',
        'bio':
            'Creative makeup artist with expertise in soft glam and editorial looks. Passionate about enhancing natural beauty and creating stunning transformations.',
        'shortBio': 'Soft glam & editorial expert',
        'portfolio': [
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
        ],
        'phone': '+31 6 87654321',
        'email': 'emma@muamatch.nl',
        'instagram': '@emma_martinez_mua',
        'experience': '6+ years',
        'languages': ['Nederlands', 'Engels', 'Spaans'],
      },
      {
        'id': '3',
        'full_name': 'Lisa Chen',
        'specialties': ['Full Beat', 'Photoshoot'],
        'rating': 4.7,
        'review_count': 89,
        'location': 'Utrecht',
        'country': 'NL',
        'base_rate': 75,
        'profileImage': 'assets/images/placeholders/avatar3.jpg',
        'bio':
            'Specialized in full beat makeup and photoshoot styling. Expert in creating camera-ready looks that photograph beautifully.',
        'shortBio': 'Full beat & photoshoot specialist',
        'portfolio': [
          'assets/images/placeholders/photo_makeup.jpg',
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
        ],
        'phone': '+31 6 11223344',
        'email': 'lisa@muamatch.nl',
        'instagram': '@lisa_chen_mua',
        'experience': '4+ years',
        'languages': ['Nederlands', 'Engels', 'Mandarijn'],
      },
      {
        'id': '4',
        'full_name': 'Isabella Rodriguez',
        'specialties': ['Glamour', 'Evening Look'],
        'rating': 4.9,
        'review_count': 145,
        'location': 'Den Haag',
        'country': 'NL',
        'base_rate': 105,
        'profileImage': 'assets/images/placeholders/avatar4.jpg',
        'bio':
            'Glamour makeup specialist creating stunning evening looks. Known for dramatic and sophisticated makeup that makes you shine.',
        'shortBio': 'Glamour specialist for evening looks',
        'portfolio': [
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
        ],
        'phone': '+31 6 55667788',
        'email': 'isabella@muamatch.nl',
        'instagram': '@isabella_glam_mua',
        'experience': '7+ years',
        'languages': ['Nederlands', 'Engels', 'Spaans'],
      },
      {
        'id': '5',
        'full_name': 'Maya Patel',
        'specialties': ['Bridal', 'Special Events'],
        'rating': 4.8,
        'review_count': 167,
        'location': 'Eindhoven',
        'country': 'NL',
        'base_rate': 110,
        'profileImage': 'assets/images/placeholders/avatar5.jpg',
        'bio':
            'Bridal makeup expert specializing in special events. Creating timeless and elegant looks that last all day and night.',
        'shortBio': 'Bridal expert creating elegant looks',
        'portfolio': [
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/bridal_package.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
        ],
        'phone': '+31 6 99887766',
        'email': 'maya@muamatch.nl',
        'instagram': '@maya_bridal_mua',
        'experience': '8+ years',
        'languages': ['Nederlands', 'Engels', 'Hindi'],
      },
      {
        'id': '6',
        'full_name': 'Olivia Thompson',
        'specialties': ['Natural', 'Everyday'],
        'rating': 4.6,
        'review_count': 98,
        'location': 'Amsterdam',
        'country': 'NL',
        'base_rate': 70,
        'profileImage': 'assets/images/placeholders/avatar1.jpg',
        'bio':
            'Natural makeup specialist focusing on everyday beauty. Expert in enhancing your natural features with subtle, flawless techniques.',
        'shortBio': 'Natural makeup specialist',
        'portfolio': [
          'assets/images/placeholders/natural_makeup.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
        ],
        'phone': '+31 6 44332211',
        'email': 'olivia@muamatch.nl',
        'instagram': '@olivia_natural_mua',
        'experience': '3+ years',
        'languages': ['Nederlands', 'Engels'],
      },
      {
        'id': '7',
        'full_name': 'Nina Williams',
        'specialties': ['Editorial', 'Creative'],
        'rating': 4.9,
        'review_count': 212,
        'location': 'Rotterdam',
        'country': 'NL',
        'base_rate': 120,
        'profileImage': 'assets/images/placeholders/avatar2.jpg',
        'bio':
            'Creative and editorial makeup artist pushing boundaries with innovative looks. Specializing in artistic and avant-garde makeup styles.',
        'shortBio': 'Creative editorial artist',
        'portfolio': [
          'assets/images/placeholders/photo_makeup.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
        ],
        'phone': '+31 6 77889900',
        'email': 'nina@muamatch.nl',
        'instagram': '@nina_creative_mua',
        'experience': '9+ years',
        'languages': ['Nederlands', 'Engels', 'Frans'],
      },
      {
        'id': '8',
        'full_name': 'Zara Ahmed',
        'specialties': ['Soft Glam', 'Bridal'],
        'rating': 4.7,
        'review_count': 134,
        'location': 'Utrecht',
        'country': 'NL',
        'base_rate': 95,
        'profileImage': 'assets/images/placeholders/avatar3.jpg',
        'bio':
            'Soft glam specialist combining elegance with modern techniques. Perfect for brides who want a romantic, glowing look.',
        'shortBio': 'Soft glam specialist',
        'portfolio': [
          'assets/images/placeholders/bridal_makeup.jpg',
          'assets/images/placeholders/evening_makeup.jpg',
          'assets/images/placeholders/natural_makeup.jpg',
          'assets/images/placeholders/photo_makeup.jpg',
        ],
        'phone': '+31 6 33445566',
        'email': 'zara@muamatch.nl',
        'instagram': '@zara_softglam_mua',
        'experience': '5+ years',
        'languages': ['Nederlands', 'Engels', 'Arabisch'],
      },
    ];

    setLoading(false);
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    setLoading(true);
    await Future.delayed(const Duration(milliseconds: 500));
    _favorites = [];
    setLoading(false);
    notifyListeners();
  }

  Future<bool> addToFavorites(String muaId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return true;
  }

  Future<bool> removeFromFavorites(String muaId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return true;
  }

  Future<bool> isFavorite(String muaId) async {
    return false;
  }

  Future<Map<String, dynamic>?> getMuaProfile(String muaId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }

  Future<List<Map<String, dynamic>>> getMuaServices(String muaId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  Future<List<Map<String, dynamic>>> getMuaAvailability(String muaId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  void filterMuas({double? minRating, double? maxDistance, List<String>? specializations}) {
    setLoading(true);

    // Apply filters to the MUA list
    List<Map<String, dynamic>> filteredMuas = List.from(_muas);

    if (minRating != null && minRating > 0) {
      filteredMuas = filteredMuas.where((mua) {
        final rating = mua['rating'] as double? ?? 0.0;
        return rating >= minRating;
      }).toList();
    }

    if (maxDistance != null) {
      // In a real app, you would filter by distance here
      // For now, we'll just keep all MUAs
    }

    if (specializations != null && specializations.isNotEmpty) {
      filteredMuas = filteredMuas.where((mua) {
        final muaSpecialties = mua['specialties'] as List<dynamic>? ?? [];
        return specializations.any((spec) {
          // Map filter keys to actual specialty names
          switch (spec) {
            case 'hairstylist':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('hair'));
            case 'ziana':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('ziana'));
            case 'on_location_services':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('location') || s.toString().toLowerCase().contains('plaats'));
            case 'full_glam':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('full') || s.toString().toLowerCase().contains('glamour'));
            case 'bridal':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('bridal') || s.toString().toLowerCase().contains('bruids'));
            case 'natural_soft_glam':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('natural') || s.toString().toLowerCase().contains('soft'));
            case 'dark_skin':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('dark') || s.toString().toLowerCase().contains('donker'));
            case 'festival_looks':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('festival'));
            case 'special_effects':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('special') || s.toString().toLowerCase().contains('creative'));
            case 'photoshoot':
              return muaSpecialties.any((s) => s.toString().toLowerCase().contains('photo') || s.toString().toLowerCase().contains('editorial'));
            default:
              return false;
          }
        });
      }).toList();
    }

    _muas = filteredMuas;
    setLoading(false);
    notifyListeners();
  }

  void clearFilters() {
    _filters = {};
    _searchQuery = '';
    _sortBy = 'rating';
    searchMuas(); // Reload all MUAs
    notifyListeners();
  }

  void clearResults() {
    _muas = [];
    notifyListeners();
  }
}

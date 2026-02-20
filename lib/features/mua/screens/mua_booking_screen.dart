import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/models/mua_data.dart';
import '../../../shared/widgets/city_search_dropdown.dart';

class MUABookingScreen extends StatefulWidget {
  const MUABookingScreen({super.key});

  @override
  State<MUABookingScreen> createState() => _MUABookingScreenState();
}

class _MUABookingScreenState extends State<MUABookingScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  final List<String> _popularLocations = const [
    'Amsterdam',
    'Rotterdam',
    'Den Haag',
    'Utrecht'
  ];

  DateTime? _selectedDate;
  String _selectedTime = '';
  String _selectedLocation = '';
  String _selectedRadius = '20km';
  String _searchQuery = '';
  double _minPrice = 0;
  double _maxPrice = 200;
  double _minRating = 0;
  bool _showFilters = false;
  bool _isLoading = false;

  List<Map<String, dynamic>> _filteredMUAs = [];
  List<String> _availableTimes = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00'
  ];

  @override
  void initState() {
    super.initState();
    _filteredMUAs = MUAData.getMockMUAs();
    _loadSavedValues();
  }

  Future<void> _loadSavedValues() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedRadius = prefs.getString('selected_radius') ?? '20km';
      final savedDateString = prefs.getString('selected_date');
      if (savedDateString != null) {
        _selectedDate = DateTime.parse(savedDateString);
        print(
            '📅 Loaded saved date: ${_selectedDate!.day}-${_selectedDate!.month}-${_selectedDate!.year}');
      }
      print('📍 Loaded saved radius: $_selectedRadius');
    });
    _filterMUAs();
  }

  Future<void> _saveSelectedRadius() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_radius', _selectedRadius);
  }

  Future<void> _saveSelectedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (_selectedDate != null) {
      await prefs.setString('selected_date', _selectedDate!.toIso8601String());
    }
  }

  String _formatSelectedDate() {
    if (_selectedDate == null) return 'Selecteer datum';
    return '${_selectedDate!.day.toString().padLeft(2, '0')}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.year}';
  }

  Widget _buildInlineDatePicker(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.grey[50],
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with label and current date display
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Datum:',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatSelectedDate(),
                        style: TextStyle(
                          fontSize: 16,
                          color: _selectedDate == null
                              ? (isDark ? Colors.grey[400] : Colors.grey[600])
                              : (isDark ? Colors.white : Colors.black),
                          fontWeight: _selectedDate == null
                              ? FontWeight.normal
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Inline calendar
          Container(
            height: 200,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CalendarDatePicker(
              initialDate:
                  _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateChanged: (DateTime date) {
                _selectDateDirectly(date);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _filterMUAs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<Map<String, dynamic>> results = [];

      // Always search in database with all filters
      results = await _searchMUAsWithFilters();

      setState(() {
        _filteredMUAs = results;
        _isLoading = false;
      });
    } catch (e) {
      print('Filter error: $e');
      // Fallback to mock data on error
      setState(() {
        _filteredMUAs = MUAData.getMockMUAs();
        _isLoading = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> _searchMUAsWithFilters() async {
    try {
      print('🔍 Starting MUA search with query: "$_searchQuery"');
      List<Map<String, dynamic>> results = MUAData.getMockMUAs();

      // Filter mock data op basis van search query
      if (_searchQuery.isNotEmpty) {
        results = results.where((mua) {
          final name = (mua['name'] ?? '').toString().toLowerCase();
          final location = (mua['location'] ?? '').toString().toLowerCase();
          final query = _searchQuery.toLowerCase();
          return name.contains(query) || location.contains(query);
        }).toList();
      }

      if (_selectedLocation.isNotEmpty) {
        results = results.where((mua) {
          final location = (mua['location'] ?? '').toString().toLowerCase();
          return location == _selectedLocation.toLowerCase();
        }).toList();
      }

      if (_selectedDate != null) {
        results = results.where((mua) {
          final availableDates =
              (mua['available_dates'] as List<dynamic>?)?.cast<String>() ?? [];
          return availableDates.any((dateString) {
            final date = DateTime.tryParse(dateString);
            if (date == null) return false;
            return date.year == _selectedDate!.year &&
                date.month == _selectedDate!.month &&
                date.day == _selectedDate!.day;
          });
        }).toList();
      }

      if (_selectedTime.isNotEmpty) {
        results = results.where((mua) {
          final availableTimes =
              (mua['available_times'] as List<dynamic>?)?.cast<String>() ?? [];
          return availableTimes.contains(_selectedTime);
        }).toList();
      }

      results = results.where((mua) {
        final rating = (mua['rating'] as num?)?.toDouble() ?? 0;
        return rating >= _minRating;
      }).toList();

      results = results.where((mua) {
        final priceString = (mua['price'] ?? '').toString();
        final sanitized = priceString.replaceAll(RegExp(r'[^0-9.]'), '');
        final price = double.tryParse(sanitized) ?? 0;
        return price >= _minPrice && price <= _maxPrice;
      }).toList();

      results.sort((a, b) {
        final ratingA = (a['rating'] as num?)?.toDouble() ?? 0;
        final ratingB = (b['rating'] as num?)?.toDouble() ?? 0;
        if (ratingB.compareTo(ratingA) != 0) {
          return ratingB.compareTo(ratingA);
        }

        final priceAString = (a['price'] ?? '').toString();
        final priceBString = (b['price'] ?? '').toString();
        final priceA =
            double.tryParse(priceAString.replaceAll(RegExp(r'[^0-9.]'), '')) ??
                0;
        final priceB =
            double.tryParse(priceBString.replaceAll(RegExp(r'[^0-9.]'), '')) ??
                0;
        return priceA.compareTo(priceB);
      });

      return results;
    } catch (e) {
      print('❌ Database search error: $e');
      return MUAData.getMockMUAs();
    }
  }

  Future<List<Map<String, dynamic>>> _filterByRadius(
      List<Map<String, dynamic>> results) async {
    // For now, return all results as we don't have user location
    // In a real app, you'd filter by distance from user's location
    return results;
  }

  Future<List<Map<String, dynamic>>> _filterByDate(
      List<Map<String, dynamic>> results) async {
    // For now, return all results as we don't have real availability data
    // In a real app, you'd check MUA availability for the selected date
    return results;
  }

  void _selectDateDirectly(DateTime date) {
    if (date != _selectedDate) {
      print(
          '📅 Date selected directly: ${date.day}-${date.month}-${date.year}');
      setState(() {
        _selectedDate = date;
        _selectedTime = '';
      });
      _saveSelectedDate(); // Fire and forget for immediate response
      print('💾 Date saved to SharedPreferences immediately');
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    // Handle the selection immediately when user picks a date
    if (picked != null && picked != _selectedDate) {
      _selectDateDirectly(picked);
    }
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
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Boek een MUA',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchSection(isDark),
          if (_showFilters) _buildFiltersSection(isDark),
          _buildResultsHeader(isDark),
          Expanded(
            child: _filteredMUAs.isEmpty
                ? _buildEmptyState(isDark)
                : _buildMUAsList(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.15 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Zoek naar boekingen',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : const Color(0xFFF7F2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    _showFilters ? Icons.tune : Icons.filter_list,
                    color: isDark ? Colors.grey[300] : const Color(0xFF4A5568),
                    size: 22,
                  ),
                  onPressed: () {
                    setState(() {
                      _showFilters = !_showFilters;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF252525) : Colors.grey[50],
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                  child: InkWell(
                    onTap: _showSearchModal,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: isDark
                                ? Colors.grey[400]
                                : const Color(0xFF718096),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _searchQuery.isNotEmpty
                                  ? _searchQuery
                                  : 'Zoek op naam, locatie of specialisatie...',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey[400]
                                    : const Color(0xFF718096),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFilterChipsRow(isDark),
        ],
      ),
    );
  }

  Widget _buildFilterChipsRow(bool isDark) {
    final chips = <Widget>[
      _buildDateFilterChip(isDark),
      _buildTimeFilterChip(isDark),
      _buildRadiusChip(isDark),
      ..._popularLocations.map(
        (location) => _buildQuickFilterChip(location, isDark),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips
            .map(
              (chip) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: chip,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildQuickFilterChip(String location, bool isDark) {
    final isSelected = _selectedLocation == location;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLocation = isSelected ? '' : location;
          _searchQuery = isSelected ? '' : location;
          if (!isSelected) {
            _searchController.text = location;
          } else {
            _searchController.clear();
          }
        });
        _filterMUAs();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF15E66)
              : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
          ),
        ),
        child: Text(
          location,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white : Colors.black),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDateFilterChip(bool isDark) {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _selectedDate != null
              ? const Color(0xFFF15E66)
              : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _selectedDate != null
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today,
              size: 16,
              color: _selectedDate != null
                  ? Colors.white
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
            const SizedBox(width: 4),
            Text(
              _selectedDate != null
                  ? '${_selectedDate!.day}/${_selectedDate!.month}'
                  : 'Datum',
              style: TextStyle(
                color: _selectedDate != null
                    ? Colors.white
                    : (isDark ? Colors.white : Colors.black),
                fontWeight:
                    _selectedDate != null ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeFilterChip(bool isDark) {
    return GestureDetector(
      onTap: () {
        _showTimePicker(isDark);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _selectedTime.isNotEmpty
              ? const Color(0xFFF15E66)
              : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _selectedTime.isNotEmpty
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.access_time,
              size: 16,
              color: _selectedTime.isNotEmpty
                  ? Colors.white
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
            const SizedBox(width: 4),
            Text(
              _selectedTime.isNotEmpty ? _selectedTime : 'Tijd',
              style: TextStyle(
                color: _selectedTime.isNotEmpty
                    ? Colors.white
                    : (isDark ? Colors.white : Colors.black),
                fontWeight: _selectedTime.isNotEmpty
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusChip(bool isDark) {
    return GestureDetector(
      onTap: () {
        _showRadiusPicker(isDark);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF15E66),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF15E66).withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.radio_button_checked,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              _selectedRadius,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String availability, bool isDark) {
    if (availability.isEmpty) {
      return const SizedBox.shrink();
    }
    final normalized = availability.toLowerCase();
    final isAvailable = normalized == 'beschikbaar';
    final baseColor = isAvailable ? Colors.green : Colors.red;
    final badgeColor = baseColor.withOpacity(isDark ? 0.2 : 0.12);
    final borderColor = baseColor.withOpacity(isDark ? 0.7 : 0.5);
    final textColor = isDark
        ? Colors.white
        : Color.lerp(baseColor, Colors.black, 0.2) ?? baseColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: baseColor,
          ),
          const SizedBox(width: 4),
          Text(
            availability,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchModal() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Zoeken',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Search Fields
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // City Search with Dropdown
                    CitySearchDropdown(
                      label: 'Zoek stad (bijv. Amsterdam, Rotterdam, ams)...',
                      icon: Icons.location_on,
                      controller: _searchController,
                      isDark: isDark,
                      onCitySelected: (cityName) {
                        setState(() {
                          _searchQuery = cityName;
                        });
                        _filterMUAs();
                      },
                    ),

                    const SizedBox(height: 16),

                    // Inline Date Picker (full width)
                    _buildInlineDatePicker(isDark),

                    const SizedBox(height: 16),

                    // Radius selector
                    _buildModalInputField(
                      label: 'Radius:',
                      value: _selectedRadius,
                      icon: Icons.radio_button_checked,
                      isDark: isDark,
                      onTap: () {
                        _showRadiusPicker(isDark);
                      },
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextButton(
                        onPressed: () async {
                          setState(() {
                            _searchQuery = '';
                            _selectedDate = null;
                            _selectedLocation = '';
                            _selectedRadius = '20km';
                            _searchController.clear();
                          });
                          // Clear saved values
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.remove('selected_date');
                          await prefs.setString('selected_radius', '20km');
                          Navigator.pop(context);
                          _filterMUAs();
                        },
                        child: Text(
                          'Wis Filters',
                          style: TextStyle(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF15E66).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Zoeken',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  Widget _buildModalInputField({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[50],
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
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
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: value == 'Selecteer datum'
                          ? (isDark ? Colors.grey[400] : Colors.grey[600])
                          : (isDark ? Colors.white : Colors.black),
                      fontWeight: value == 'Selecteer datum'
                          ? FontWeight.normal
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  void _showRadiusPicker(bool isDark) {
    final radiusOptions = ['20km', '40km', '60km', '80km', '100km', '150km'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Selecteer radius',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            ...radiusOptions.map((radius) {
              final isSelected = _selectedRadius == radius;
              return ListTile(
                title: Text(
                  radius,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: Color(0xFFF15E66))
                    : null,
                onTap: () async {
                  print('📍 Radius selected: $radius');
                  setState(() {
                    _selectedRadius = radius;
                  });
                  await _saveSelectedRadius();
                  print('💾 Radius saved to SharedPreferences');
                  Navigator.pop(context);

                  // Force UI refresh after modal closes
                  if (mounted) {
                    setState(() {
                      // Trigger rebuild to show updated radius
                    });
                    _filterMUAs();
                  }
                },
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showTimePicker(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Selecteer tijd',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTimes.map((time) {
                final isSelected = _selectedTime == time;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTime = time;
                    });
                    Navigator.pop(context);
                    _filterMUAs();
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[800] : Colors.grey[100]),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFF15E66)
                            : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                      ),
                    ),
                    child: Text(
                      time,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white : Colors.black),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),

          // Price Range
          Text(
            'Prijs range: €${_minPrice.toInt()} - €${_maxPrice.toInt()}',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          RangeSlider(
            values: RangeValues(_minPrice, _maxPrice),
            min: 0,
            max: 200,
            divisions: 20,
            activeColor: const Color(0xFFF15E66),
            inactiveColor: isDark ? Colors.grey[700] : Colors.grey[300],
            onChanged: (values) {
              setState(() {
                _minPrice = values.start;
                _maxPrice = values.end;
              });
              _filterMUAs();
            },
          ),

          const SizedBox(height: 16),

          // Rating Filter
          Text(
            'Minimum rating: ${_minRating.toStringAsFixed(1)}',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          Slider(
            value: _minRating,
            min: 0,
            max: 5,
            divisions: 10,
            activeColor: const Color(0xFFF15E66),
            inactiveColor: isDark ? Colors.grey[700] : Colors.grey[300],
            onChanged: (value) {
              setState(() {
                _minRating = value;
              });
              _filterMUAs();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_filteredMUAs.length} MUA\'s gevonden',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          if (_selectedDate != null ||
              _selectedTime.isNotEmpty ||
              _selectedLocation.isNotEmpty)
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDate = null;
                  _selectedTime = '';
                  _selectedLocation = '';
                  _searchController.clear();
                  _searchQuery = '';
                });
                _filterMUAs();
              },
              child: Text(
                'Wis filters',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFFF15E66),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off,
              size: 40,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Geen MUA\'s gevonden',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Probeer je zoekcriteria aan te passen',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMUAsList(bool isDark) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFF15E66),
        ),
      );
    }

    if (_filteredMUAs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Geen MUAs gevonden'
                  : 'Geen MUAs beschikbaar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Probeer andere zoektermen of filters'
                  : 'Er zijn momenteel geen MUAs beschikbaar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredMUAs.length,
      itemBuilder: (context, index) {
        final mua = _filteredMUAs[index];
        return _buildMUACard(mua, isDark);
      },
    );
  }

  Widget _buildMUACard(Map<String, dynamic> mua, bool isDark) {
    final availability = (mua['availability'] ?? '').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey.withOpacity(0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.12 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Navigate to booking screen
          Navigator.pushNamed(
            context,
            '/booking',
            arguments: mua,
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      mua['avatar'],
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                mua['name'],
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            ),
                            if (availability.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              _buildStatusBadge(availability, isDark),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mua['specialization'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 16,
                              color:
                                  isDark ? Colors.grey[500] : Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mua['location'],
                              style: TextStyle(
                                fontSize: 12,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          mua['price'],
                          style: const TextStyle(
                            color: Color(0xFFF15E66),
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.amber.withOpacity(0.1)
                              : const Color(0xFFFFF4CC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${mua['rating']}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF744210),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...((mua['available_times'] as List<dynamic>?) ?? [])
                      .take(4)
                      .map(
                        (time) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.grey[800]
                                : const Color(0xFFF7FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[200]!,
                            ),
                          ),
                          child: Text(
                            time.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.grey[200]
                                  : const Color(0xFF4A5568),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

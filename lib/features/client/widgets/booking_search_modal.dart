import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/providers/theme_provider.dart';
import '../screens/booking_results_screen.dart';

class BookingSearchModal extends StatefulWidget {
  const BookingSearchModal({super.key});

  @override
  State<BookingSearchModal> createState() => _BookingSearchModalState();
}

class _BookingSearchModalState extends State<BookingSearchModal> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCountry = 'Netherlands';
  double selectedRadius = 10;
  DateTime? selectedDate;
  bool _showCitySuggestions = false;
  List<String> _filteredCities = [];

  final List<String> countries = [
    'Netherlands',
    'Belgium',
    'Germany',
    'France',
    'United Kingdom',
  ];

  final List<double> radiusOptions = [5, 10, 25, 50, 100];

  final List<String> _allCities = [
    'Amsterdam',
    'Rotterdam',
    'Den Haag',
    'Utrecht',
    'Eindhoven',
    'Groningen',
    'Tilburg',
    'Almere',
    'Breda',
    'Nijmegen',
    'Apeldoorn',
    'Haarlem',
    'Arnhem',
    'Enschede',
    'Amersfoort',
    'Zaanstad',
    'Haarlemmermeer',
    'Maastricht',
    'Leiden',
    'Dordrecht',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _getFilteredCities(String query) {
    if (query.isEmpty) return [];
    return _allCities
        .where((city) => city.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  void _performSearch() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingResultsScreen(
          searchQuery: _searchController.text.trim(),
          country: selectedCountry,
          radius: selectedRadius,
          selectedDate: selectedDate,
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        final isDark = themeProvider.isDarkMode(context);

        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFF15E66),
              onPrimary: Colors.white,
              onSurface: isDark ? Colors.white : Colors.black87,
              surface: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ).animate().fadeIn(duration: 200.ms).scale(delay: 100.ms),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Book a MUA',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideX(begin: -0.2, end: 0),
                const SizedBox(height: 8),
                Text(
                  'Search by name or location',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms, duration: 300.ms)
                    .slideX(begin: -0.2, end: 0),
              ],
            ),
          ),
          const SizedBox(height: 24),
            // Country dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                    const Icon(Icons.public,
                        color: Color(0xFFF15E66), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<String>(
                      value: selectedCountry,
                      isExpanded: true,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                      items: countries.map((String country) {
                        return DropdownMenuItem<String>(
                          value: country,
                          child: Text(country),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedCountry = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideY(begin: 0.3, end: 0),
          ),
          const SizedBox(height: 12),
            // City input with suggestions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: _searchController.text.isNotEmpty
                          ? Border.all(color: const Color(0xFFF15E66), width: 2)
                          : null,
                    ),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                        hintText: 'City',
                hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: const Icon(Icons.location_on,
                            color: Color(0xFFF15E66)),
                filled: true,
                        fillColor: Colors.transparent,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                      onChanged: (value) {
                        setState(() {
                          if (value.isNotEmpty) {
                            _filteredCities = _getFilteredCities(value);
                            _showCitySuggestions = _filteredCities.isNotEmpty;
                          } else {
                            _showCitySuggestions = false;
                            _filteredCities = [];
                          }
                        });
                      },
                    ),
                  ),
                  // City suggestions list
                  if (_showCitySuggestions && _filteredCities.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                ),
                        ],
                      ),
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        shrinkWrap: true,
                        itemCount: _filteredCities.length > 5
                            ? 5
                            : _filteredCities.length,
                        itemBuilder: (context, index) {
                          final city = _filteredCities[index];
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _searchController.text = city;
                                  _showCitySuggestions = false;
                                  _filteredCities = [];
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Color(0xFFF15E66),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      city,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 12),
            // Date picker
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: _selectDate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: selectedDate != null
                      ? Border.all(color: const Color(0xFFF15E66), width: 2)
                      : null,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFFF15E66), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      selectedDate != null
                          ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                          : 'Select date (optional)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: selectedDate != null
                            ? (isDark ? Colors.white : Colors.black87)
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                    ),
                    const Spacer(),
                    if (selectedDate != null)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedDate = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF15E66).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )
                .animate()
                  .fadeIn(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.3, end: 0),
          ),
          const SizedBox(height: 12),
            // Radius dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.social_distance,
                      color: Color(0xFFF15E66), size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Radius:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<double>(
                      value: selectedRadius,
                      isExpanded: true,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                      items: radiusOptions.map((double radius) {
                        return DropdownMenuItem<double>(
                          value: radius,
                          child: Text('${radius.toInt()} km'),
                        );
                      }).toList(),
                      onChanged: (double? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedRadius = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            )
                .animate()
                  .fadeIn(delay: 500.ms, duration: 400.ms)
                .slideY(begin: 0.3, end: 0),
          ),
          const SizedBox(height: 24),
            // Search button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _searchController.text.trim().isNotEmpty
                    ? _performSearch
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF15E66),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.search, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Search MUAs',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                    .fadeIn(delay: 600.ms, duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),
            ),
          ),
          const SizedBox(height: 24),
        ],
        ),
      ),
    );
  }
}

void showBookingSearchModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: const BookingSearchModal(),
    ),
  );
}

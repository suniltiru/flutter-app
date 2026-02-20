import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/models/mua_data.dart';
import '../../mua/screens/mua_profile_screen.dart';

class FeaturedMuasScreen extends StatefulWidget {
  const FeaturedMuasScreen({super.key});

  @override
  State<FeaturedMuasScreen> createState() => _FeaturedMuasScreenState();
}

class _FeaturedMuasScreenState extends State<FeaturedMuasScreen> {
  String sortBy = 'rating';
  late List<Map<String, dynamic>> muas;
  String? _selectedLocation;
  final List<String> _locations = [
    'All',
    'Amsterdam',
    'Rotterdam',
    'Den Haag',
    'Utrecht',
    'Eindhoven'
  ];

  @override
  void initState() {
    super.initState();
    // Load MUAs immediately - DIRECTLY, no callbacks
    final allMuas = MUAData.getMockMUAs();
    muas = List<Map<String, dynamic>>.from(allMuas);
    // Ensure data is sorted immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _filterAndSortMuas();
      }
    });
  }

  void _loadMuas() {
    _filterAndSortMuas();
  }

  void _filterAndSortMuas() {
    var results = List<Map<String, dynamic>>.from(MUAData.getMockMUAs());

    // Filter by location
    if (_selectedLocation != null && _selectedLocation != 'All') {
      results = results.where((mua) {
        final location = mua['location']?.toString().toLowerCase() ?? '';
        return location.contains(_selectedLocation!.toLowerCase());
      }).toList();
    }

    // Sort results
    switch (sortBy) {
      case 'rating':
        results.sort((a, b) {
          final ratingA = (a['rating'] ?? 0.0) as num;
          final ratingB = (b['rating'] ?? 0.0) as num;
          return ratingB.compareTo(ratingA);
        });
        break;
      case 'reviews':
        results.sort((a, b) {
          final reviewsA = (a['reviews'] ?? 0) as num;
          final reviewsB = (b['reviews'] ?? 0) as num;
          return reviewsB.compareTo(reviewsA);
        });
        break;
      case 'price_low':
        results.sort((a, b) {
          final priceA = double.tryParse(
                  a['price']?.toString().replaceAll('€', '') ?? '0') ??
              0;
          final priceB = double.tryParse(
                  b['price']?.toString().replaceAll('€', '') ?? '0') ??
              0;
          return priceA.compareTo(priceB);
        });
        break;
      case 'price_high':
        results.sort((a, b) {
          final priceA = double.tryParse(
                  a['price']?.toString().replaceAll('€', '') ?? '0') ??
              0;
          final priceB = double.tryParse(
                  b['price']?.toString().replaceAll('€', '') ?? '0') ??
              0;
          return priceB.compareTo(priceA);
        });
        break;
      case 'name':
        results.sort((a, b) {
          final nameA = a['name']?.toString() ?? '';
          final nameB = b['name']?.toString() ?? '';
          return nameA.compareTo(nameB);
        });
        break;
    }

    setState(() {
      muas = results;
    });
  }

  void _sortMuas() {
    _filterAndSortMuas();
  }

  void _showSortOptions(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sort_rounded,
                          color: Color(0xFFF15E66),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Sort By',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: 8),
                _buildSortOption(
                    'rating', 'Highest Rating', Icons.star_rounded, isDark),
                _buildSortOption('reviews', 'Most Reviews',
                    Icons.rate_review_rounded, isDark),
                _buildSortOption('price_low', 'Price: Low to High',
                    Icons.arrow_upward_rounded, isDark),
                _buildSortOption('price_high', 'Price: High to Low',
                    Icons.arrow_downward_rounded, isDark),
                _buildSortOption(
                    'name', 'Name (A-Z)', Icons.sort_by_alpha_rounded, isDark),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
      String value, String label, IconData icon, bool isDark) {
    final isSelected = sortBy == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              sortBy = value;
            });
            _sortMuas();
            Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFF15E66).withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : (isDark
                        ? const Color(0xFF404040)
                        : const Color(0xFFE5E7EB)),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF15E66)
                        : (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.grey[400] : const Color(0xFF6B7280)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.white : const Color(0xFF1A202C)),
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFFF15E66),
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommended MUAs'),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: false,
      ),
      body: Container(
        color: isDark ? const Color(0xFF121212) : Colors.white,
        child: Column(
          children: [
            // Header with Filters
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                children: [
                  // Top row - Count and Sort
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // MUA Count Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF15E66).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${muas.length} MUAs',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Sort Button
                      GestureDetector(
                        onTap: () => _showSortOptions(isDark),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                isDark ? const Color(0xFF2D2D2D) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF404040)
                                  : const Color(0xFFE5E7EB),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Sort',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1A202C),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Location Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _locations.length,
                      itemBuilder: (context, index) {
                        final location = _locations[index];
                        final isSelected =
                            (_selectedLocation == null && location == 'All') ||
                                _selectedLocation == location;
                        return Padding(
                          padding: EdgeInsets.only(
                              right: index < _locations.length - 1 ? 8 : 0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedLocation =
                                    location == 'All' ? null : location;
                              });
                              _filterAndSortMuas();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFF15E66)
                                    : (isDark
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.grey[100]),
                                borderRadius: BorderRadius.circular(18),
                                border: isSelected
                                    ? null
                                    : Border.all(
                                        color: isDark
                                            ? Colors.white.withOpacity(0.1)
                                            : Colors.grey[300]!,
                                        width: 1,
                                      ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (location != 'All') ...[
                                    Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600]),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    location,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.grey[300]
                                              : Colors.grey[700]),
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
            ),
            Expanded(
              child: muas.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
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
                              'No MUAs found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.grey[300] : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your filters',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.grey[500] : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: muas.length,
                      itemBuilder: (context, index) {
                        if (index >= muas.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildMuaCard(muas[index], isDark, index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSortLabel() {
    switch (sortBy) {
      case 'rating':
        return 'Sorted by rating';
      case 'reviews':
        return 'Sorted by reviews';
      case 'price_low':
        return 'Sorted by price (low to high)';
      case 'price_high':
        return 'Sorted by price (high to low)';
      case 'name':
        return 'Sorted by name';
      default:
        return 'Sorted by rating';
    }
  }

  Widget _buildMuaCard(Map<String, dynamic> mua, bool isDark, int index) {
    final name = mua['name'] ?? 'Unknown';
    final specialty = mua['specialization'] ?? 'Professional makeup artist';
    final rating = (mua['rating'] ?? 0.0).toDouble();
    final reviews = mua['reviews'] ?? 0;
    final location = mua['location'] ?? 'Location not set';
    final portfolio =
        mua['portfolio'] != null ? List<String>.from(mua['portfolio']) : null;
    final isNew = index < 2;
    final isPopular = index < 3 && !isNew;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MuaProfileScreen(muaData: mua),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF15E66).withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isDark
                ? const Color(0xFF404040)
                : const Color(0xFFF15E66).withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Portfolio Image
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                child: portfolio != null && portfolio.isNotEmpty
                    ? Image.asset(
                        portfolio[0],
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFFF15E66).withOpacity(0.2),
                                  const Color(0xFFF15E66).withOpacity(0.05),
                                ],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                name
                                    .split(' ')
                                    .map((e) => e.isNotEmpty ? e[0] : '')
                                    .join()
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFFF15E66),
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFFF15E66).withOpacity(0.2),
                              const Color(0xFFF15E66).withOpacity(0.05),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            name
                                .split(' ')
                                .map((e) => e.isNotEmpty ? e[0] : '')
                                .join()
                                .toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFFF15E66),
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            // MUA Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isNew)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.auto_awesome,
                                        color: Colors.white, size: 12),
                                    SizedBox(width: 4),
                                    Text(
                                      'NEW',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (isPopular && !isNew)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.local_fire_department,
                                        color: Colors.white, size: 12),
                                    SizedBox(width: 4),
                                    Text(
                                      'HOT',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          specialty,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '($reviews)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 12,
                              color: const Color(0xFFF15E66),
                            ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                location.split(',').first,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[500],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

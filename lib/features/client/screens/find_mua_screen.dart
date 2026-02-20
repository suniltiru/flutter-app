import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../mua/screens/mua_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedLocation = 'All Locations';
  String _selectedSpecialty = 'All Specialties';
  double _priceRange = 100;
  bool _showFilters = false;

  final List<String> _locations = [
    'All Locations',
    'Amsterdam',
    'Rotterdam',
    'Utrecht',
    'Den Haag',
    'Eindhoven',
  ];

  final List<String> _specialties = [
    'All Specialties',
    'Bridal',
    'Event',
    'Editorial',
    'Fashion',
    'Natural',
    'Glam',
  ];

  final List<Map<String, dynamic>> _muaList = [
    {
      'name': 'Emma Wilson',
      'specialty': 'Bridal & Event',
      'specialties': ['Bridal', 'Party', 'Photoshoot'],
      'rating': 4.9,
      'reviews': 127,
      'location': 'Amsterdam',
      'price': '€85',
      'bio':
          'Professional makeup artist with 5+ years of experience in bridal, party, and photoshoot makeup. Specializing in natural and glamorous looks.',
      'phone': '+31 6 12345678',
      'email': 'emma@muamatch.com',
      'isNew': true,
      'isAvailable': true,
      'image': 'https://via.placeholder.com/80x80/F15E66/FFFFFF?text=EW',
    },
    {
      'name': 'Sophie Chen',
      'specialty': 'Editorial & Fashion',
      'rating': 4.8,
      'reviews': 89,
      'location': 'Rotterdam',
      'price': '€95',
      'isPopular': true,
      'isAvailable': false,
      'image': 'https://via.placeholder.com/80x80/4CAF50/FFFFFF?text=SC',
    },
    {
      'name': 'Maria Rodriguez',
      'specialty': 'Natural & Glam',
      'rating': 4.9,
      'reviews': 156,
      'location': 'Utrecht',
      'price': '€75',
      'isAvailable': true,
      'image': 'https://via.placeholder.com/80x80/2196F3/FFFFFF?text=MR',
    },
    {
      'name': 'Lisa Martinez',
      'specialty': 'Bridal & Event',
      'rating': 4.7,
      'reviews': 203,
      'location': 'Den Haag',
      'price': '€90',
      'isPopular': true,
      'isAvailable': true,
      'image': 'https://via.placeholder.com/80x80/FF9800/FFFFFF?text=LM',
    },
    {
      'name': 'Anna Johnson',
      'specialty': 'Fashion & Editorial',
      'rating': 4.8,
      'reviews': 145,
      'location': 'Eindhoven',
      'price': '€88',
      'isNew': true,
      'isAvailable': true,
      'image': 'https://via.placeholder.com/80x80/9C27B0/FFFFFF?text=AJ',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find MUAs'),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
                _showFilters ? Icons.filter_list : Icons.filter_list_outlined),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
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
        child: Column(
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search MUAs, specialties, locations...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),

            // Filters (if shown)
            if (_showFilters) _buildFilters(isDark),

            // MUA List
            Expanded(
              child: _buildMUAList(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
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
          Text(
            'Filters',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Location Filter
          DropdownButtonFormField<String>(
            value: _selectedLocation,
            decoration: InputDecoration(
              labelText: 'Location',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _locations.map((String location) {
              return DropdownMenuItem<String>(
                value: location,
                child: Text(location),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedLocation = newValue!;
              });
            },
          ),

          const SizedBox(height: 16),

          // Specialty Filter
          DropdownButtonFormField<String>(
            value: _selectedSpecialty,
            decoration: InputDecoration(
              labelText: 'Specialty',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _specialties.map((String specialty) {
              return DropdownMenuItem<String>(
                value: specialty,
                child: Text(specialty),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedSpecialty = newValue!;
              });
            },
          ),

          const SizedBox(height: 16),

          // Price Range
          Text(
            'Max Price: €${_priceRange.toInt()}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          Slider(
            value: _priceRange,
            min: 50,
            max: 200,
            divisions: 15,
            activeColor: const Color(0xFFF15E66),
            onChanged: (double value) {
              setState(() {
                _priceRange = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMUAList(bool isDark) {
    final filteredMUAs = _muaList.where((mua) {
      final searchText = _searchController.text.toLowerCase();
      final matchesSearch = searchText.isEmpty ||
          mua['name'].toLowerCase().contains(searchText) ||
          mua['specialty'].toLowerCase().contains(searchText) ||
          mua['location'].toLowerCase().contains(searchText);

      final matchesLocation = _selectedLocation == 'All Locations' ||
          mua['location'] == _selectedLocation;

      final matchesSpecialty = _selectedSpecialty == 'All Specialties' ||
          mua['specialty']
              .toLowerCase()
              .contains(_selectedSpecialty.toLowerCase());

      final matchesPrice =
          double.parse(mua['price'].substring(1)) <= _priceRange;

      return matchesSearch &&
          matchesLocation &&
          matchesSpecialty &&
          matchesPrice;
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredMUAs.length,
      itemBuilder: (context, index) {
        final mua = filteredMUAs[index];
        return _buildMUACard(mua, isDark);
      },
    );
  }

  Widget _buildMUACard(Map<String, dynamic> mua, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            children: [
              // Profile Image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF15E66).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    mua['name'].split(' ').map((e) => e[0]).join(),
                    style: const TextStyle(
                      color: Color(0xFFF15E66),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mua['name'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (mua['isNew'] == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4CAF50),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'NEW',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        if (mua['isPopular'] == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9800),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'POPULAR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mua['specialty'],
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Color(0xFFFFD700),
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mua['rating'].toString(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${mua['reviews']} reviews)',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    mua['price'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFF15E66),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                      const SizedBox(width: 2),
                      Text(
                        mua['location'],
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: mua['isAvailable'] == true
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MuaProfileScreen(muaData: mua),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mua['isAvailable'] == true
                        ? const Color(0xFFF15E66)
                        : Colors.grey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    mua['isAvailable'] == true ? 'View Profile' : 'Unavailable',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {
                  // Navigate to profile
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: const Color(0xFFF15E66),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                child: const Text(
                  'View Profile',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF15E66),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

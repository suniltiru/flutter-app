import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/bottom_navigation.dart';
import '../../../core/providers/mua_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../mua/screens/mua_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _selectedDate = 'Select Date';
  String _selectedLocation = 'All Locations';
  String _selectedSpecialty = 'All Specialties';
  String _sortBy = 'rating';
  double _minPrice = 0;
  double _maxPrice = 200;
  double _minRating = 0;

  // Localization helper
  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'search':
        switch (lang) {
          case 'nl':
            return 'Zoeken';
          case 'de':
            return 'Suchen';
          case 'fr':
            return 'Rechercher';
          case 'es':
            return 'Buscar';
          default:
            return 'Search';
        }
      case 'select_date':
        switch (lang) {
          case 'nl':
            return 'Selecteer Datum';
          case 'de':
            return 'Datum Auswählen';
          case 'fr':
            return 'Sélectionner Date';
          case 'es':
            return 'Seleccionar Fecha';
          default:
            return 'Select Date';
        }
      case 'all_locations':
        switch (lang) {
          case 'nl':
            return 'Alle Locaties';
          case 'de':
            return 'Alle Standorte';
          case 'fr':
            return 'Tous les Lieux';
          case 'es':
            return 'Todas las Ubicaciones';
          default:
            return 'All Locations';
        }
      case 'all_specialties':
        switch (lang) {
          case 'nl':
            return 'Alle Specialiteiten';
          case 'de':
            return 'Alle Spezialitäten';
          case 'fr':
            return 'Toutes les Spécialités';
          case 'es':
            return 'Todas las Especialidades';
          default:
            return 'All Specialties';
        }
      case 'filter_results':
        switch (lang) {
          case 'nl':
            return 'Filter Resultaten';
          case 'de':
            return 'Ergebnisse Filtern';
          case 'fr':
            return 'Filtrer les Résultats';
          case 'es':
            return 'Filtrar Resultados';
          default:
            return 'Filter Results';
        }
      case 'price_range':
        switch (lang) {
          case 'nl':
            return 'Prijsklasse';
          case 'de':
            return 'Preisbereich';
          case 'fr':
            return 'Gamme de Prix';
          case 'es':
            return 'Rango de Precios';
          default:
            return 'Price Range';
        }
      case 'rating':
        switch (lang) {
          case 'nl':
            return 'Beoordeling';
          case 'de':
            return 'Bewertung';
          case 'fr':
            return 'Évaluation';
          case 'es':
            return 'Calificación';
          default:
            return 'Rating';
        }
      case 'clear_filters':
        switch (lang) {
          case 'nl':
            return 'Filters Wissen';
          case 'de':
            return 'Filter Löschen';
          case 'fr':
            return 'Effacer les Filtres';
          case 'es':
            return 'Limpiar Filtros';
          default:
            return 'Clear Filters';
        }
      case 'apply_filters':
        switch (lang) {
          case 'nl':
            return 'Filters Toepassen';
          case 'de':
            return 'Filter Anwenden';
          case 'fr':
            return 'Appliquer les Filtres';
          case 'es':
            return 'Aplicar Filtros';
          default:
            return 'Apply Filters';
        }
      default:
        return key;
    }
  }

  @override
  void initState() {
    super.initState();
    // Don't load any MUAs initially - let user search for real data
  }

  List<String> _getLocations(LanguageProvider languageProvider) {
    return [
      _getLocalizedText('all_locations', languageProvider),
      'Amsterdam',
      'Rotterdam',
      'Utrecht',
      'The Hague',
    ];
  }

  List<String> _getSpecialties(LanguageProvider languageProvider) {
    return [
      _getLocalizedText('all_specialties', languageProvider),
      'Bridal',
      'Party',
      'Editorial',
      'Special Effects',
    ];
  }

  void _performSearch() {
    final muaProvider = Provider.of<MuaProvider>(context, listen: false);

    // Update filters
    muaProvider.setFilters({
      'location':
          _selectedLocation == 'All Locations' ? null : _selectedLocation,
      'specialties':
          _selectedSpecialty == 'All Specialties' ? null : [_selectedSpecialty],
      'minRate': _minPrice,
      'maxRate': _maxPrice,
      'minRating': _minRating,
      'isAvailable': true,
    });

    muaProvider.setSortBy(_sortBy);
    muaProvider.searchMuas();
  }

  void _navigateToMuaProfile(Map<String, dynamic> mua) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MuaProfileScreen(muaData: mua),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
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
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                child: AppBar(
                  backgroundColor:
                      isDark ? const Color(0xFF1A1A1A) : Colors.white,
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
                  centerTitle: false,
                  title: Text(
                    'Find MUA',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back,
                        color: isDark ? Colors.white : Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.black87),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // Filter Bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          // Filter Icon
                          GestureDetector(
                            onTap: () => _showFilterPopup(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF15E66),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.filter_list,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Date Selector
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectDate(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF2D2D2D)
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      _selectedDate,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.calendar_today,
                                        size: 16, color: Colors.grey),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Sort Button
                          GestureDetector(
                            onTap: () => _showSortOptions(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.sort,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Results
                    Expanded(
                      child: Consumer<MuaProvider>(
                        builder: (context, muaProvider, child) {
                          if (muaProvider.isLoading) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFF15E66),
                              ),
                            );
                          }

                          if (muaProvider.muas.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No MUAs found yet',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Search for MUAs or create a MUA account to get started',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: muaProvider.muas.length,
                            itemBuilder: (context, index) {
                              final mua = muaProvider.muas[index];
                              return _buildMUACard(mua, isDark);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  Widget _buildMUACard(Map<String, dynamic> mua, bool isDark) {
    return GestureDetector(
      onTap: () => _navigateToMuaProfile(mua),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MUA Header
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF15E66),
                    ),
                    child: Center(
                      child: Text(
                        (mua['name'] ?? 'MUA')[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // MUA Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mua['name'] ?? 'MUA Name',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mua['specialty'] ?? 'Makeup Artist',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              mua['location'] ?? 'Location',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Rating
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            (mua['rating'] ?? 0.0).toString(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${mua['reviews'] ?? 0} reviews',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Price and Distance
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '€${mua['price'] ?? 0}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF15E66),
                    ),
                  ),
                  Text(
                    '${mua['distance'] ?? 0} km away',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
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

  void _selectDate() {
    // Implement date selection
  }

  void _showSortOptions() {
    // Implement sort options
  }

  void _showFilterPopup() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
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
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),

            // Filter Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Filter
                    const Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _getLocations(Provider.of<LanguageProvider>(
                              context,
                              listen: false))
                          .map((location) {
                        final isSelected = _selectedLocation == location;
                        return FilterChip(
                          label: Text(location),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedLocation = location;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Specialty Filter
                    const Text(
                      'Specialty',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _getSpecialties(Provider.of<LanguageProvider>(
                              context,
                              listen: false))
                          .map((specialty) {
                        final isSelected = _selectedSpecialty == specialty;
                        return FilterChip(
                          label: Text(specialty),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedSpecialty = specialty;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Price Range
                    const Text(
                      'Price Range',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RangeSlider(
                      values: RangeValues(_minPrice, _maxPrice),
                      min: 0,
                      max: 300,
                      divisions: 30,
                      labels: RangeLabels(
                        '€${_minPrice.toInt()}',
                        '€${_maxPrice.toInt()}',
                      ),
                      onChanged: (values) {
                        setState(() {
                          _minPrice = values.start;
                          _maxPrice = values.end;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Rating Filter
                    const Text(
                      'Minimum Rating',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: _minRating,
                      min: 0,
                      max: 5,
                      divisions: 10,
                      label: _minRating.toStringAsFixed(1),
                      onChanged: (value) {
                        setState(() {
                          _minRating = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Apply Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () {
                    _performSearch();
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

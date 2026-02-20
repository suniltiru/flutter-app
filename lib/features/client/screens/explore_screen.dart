import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/mua_provider.dart';
import '../../mua/screens/mua_profile_screen.dart';
import '../../../shared/widgets/settings_screen.dart';
import '../../../shared/widgets/notifications_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  // Filter state
  int _selectedRating = 0;
  String _selectedDistance = '25 km';
  bool _hasActiveFilters = false;
  Set<String> _selectedSpecializations = {};

  List<String> _getCategories(LanguageProvider languageProvider) {
    return [
      _getLocalizedText('all', languageProvider),
      _getLocalizedText('most_popular', languageProvider),
      _getLocalizedText('top_rated', languageProvider),
    ];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final muaProvider = Provider.of<MuaProvider>(context, listen: false);
      muaProvider.searchMuas();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _formatLocationShort(String? country) {
    // Only show country code, no city
    if (country != null && country.isNotEmpty) {
      return country.toUpperCase();
    }

    return 'N/A';
  }

  void _showFilterModal() {
    // Create temporary state for modal
    int tempRating = _selectedRating;
    String tempDistance = _selectedDistance;
    Set<String> tempSpecializations = Set.from(_selectedSpecializations);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempRating = 0;
                          tempDistance = '25 km';
                          tempSpecializations.clear();
                        });
                      },
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: Color(0xFFF15E66),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Filter content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Specializations
                      Text(
                        'Specializations',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSpecializationFilter(tempSpecializations,
                          (specializations) {
                        setModalState(() {
                          tempSpecializations = specializations;
                        });
                      }),

                      const SizedBox(height: 24),

                      // Rating
                      Text(
                        'Minimum Rating',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildRatingFilterModal(tempRating, (rating) {
                        setModalState(() {
                          tempRating = rating;
                        });
                      }),

                      const SizedBox(height: 24),

                      // Distance
                      Text(
                        'Distance',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDistanceFilterModal(tempDistance, (distance) {
                        setModalState(() {
                          tempDistance = distance;
                        });
                      }),
                    ],
                  ),
                ),
              ),
              // Apply button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedRating = tempRating;
                      _selectedDistance = tempDistance;
                      _selectedSpecializations = tempSpecializations;
                      _hasActiveFilters = tempRating > 0 ||
                          tempDistance != '25 km' ||
                          tempSpecializations.isNotEmpty;

                      // Apply filters to MUA provider
                      final muaProvider =
                          Provider.of<MuaProvider>(context, listen: false);
                      muaProvider.filterMuas(
                        minRating: tempRating.toDouble(),
                        maxDistance: _parseDistance(tempDistance),
                        specializations: tempSpecializations.toList(),
                      );
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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

  Widget _buildSpecializationFilter(Set<String> selectedSpecializations,
      Function(Set<String>) onSpecializationsChanged) {
    final specializations = [
      'bridal_makeup',
      'soft_glam',
      'natural_look',
      'photoshoot',
      'full_beat',
      'color_pop',
      'editorial',
      'evening_glam',
      'special_effects',
      'hairstyling',
      'on_location_services',
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: specializations.map((specialization) {
        final isSelected = selectedSpecializations.contains(specialization);
        return GestureDetector(
          onTap: () {
            final newSpecializations =
                Set<String>.from(selectedSpecializations);
            if (isSelected) {
              newSpecializations.remove(specialization);
            } else {
              newSpecializations.add(specialization);
            }
            onSpecializationsChanged(newSpecializations);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFF15E66) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Text(
              _getLocalizedText(specialization,
                  Provider.of<LanguageProvider>(context, listen: false)),
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1A202C),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  double _parseDistance(String distance) {
    if (distance.contains('100+')) return 100;
    return double.parse(distance.replaceAll(' km', ''));
  }

  Widget _buildRatingFilterModal(
      int selectedRating, Function(int) onRatingChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final rating = index + 1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: index == 0 || index == 4 ? 0 : 4),
            child: GestureDetector(
              onTap: () {
                onRatingChanged(rating);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: rating == selectedRating
                      ? const Color(0xFFF15E66)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: rating == selectedRating
                        ? const Color(0xFFF15E66)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      color: rating == selectedRating
                          ? Colors.white
                          : const Color(0xFFFFB300),
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$rating+',
                      style: TextStyle(
                        fontSize: 12,
                        color: rating == selectedRating
                            ? Colors.white
                            : const Color(0xFF1A202C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDistanceFilterModal(
      String selectedDistance, Function(String) onDistanceChanged) {
    final distances = ['5 km', '10 km', '25 km', '50 km', '100+ km'];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: distances.map((distance) {
        final isSelected = distance == selectedDistance;
        return GestureDetector(
          onTap: () {
            onDistanceChanged(distance);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFF15E66) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Text(
              distance,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1A202C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRatingFilter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final rating = index + 1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: index == 0 || index == 4 ? 0 : 4),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:
                      rating == 4 ? const Color(0xFFF15E66) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: rating == 4
                        ? const Color(0xFFF15E66)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      color:
                          rating == 4 ? Colors.white : const Color(0xFFFFB300),
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$rating+',
                      style: TextStyle(
                        fontSize: 12,
                        color: rating == 4
                            ? Colors.white
                            : const Color(0xFF1A202C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDistanceFilter() {
    final distances = ['5 km', '10 km', '25 km', '50 km', '100+ km'];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: distances.map((distance) {
        final isSelected = distance == '25 km';
        return GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFF15E66) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFF15E66)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Text(
              distance,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1A202C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Localization helper
  String _getLocalizedText(String key, LanguageProvider languageProvider) {
    final lang = languageProvider.locale.languageCode;

    switch (key) {
      case 'explore':
        switch (lang) {
          case 'nl':
            return 'Ontdekken';
          case 'de':
            return 'Entdecken';
          case 'fr':
            return 'Explorer';
          case 'es':
            return 'Explorar';
          default:
            return 'Explore';
        }
      case 'search_mua':
        switch (lang) {
          case 'nl':
            return 'Zoek MUA...';
          case 'de':
            return 'MUA Suchen...';
          case 'fr':
            return 'Rechercher MUA...';
          case 'es':
            return 'Buscar MUA...';
          default:
            return 'Search MUA...';
        }
      case 'all':
        switch (lang) {
          case 'nl':
            return 'Alles';
          case 'de':
            return 'Alle';
          case 'fr':
            return 'Tout';
          case 'es':
            return 'Todo';
          default:
            return 'All';
        }
      case 'most_popular':
        switch (lang) {
          case 'nl':
            return 'Meest Populair';
          case 'de':
            return 'Beliebteste';
          case 'fr':
            return 'Plus Populaires';
          case 'es':
            return 'Más Populares';
          default:
            return 'Most Popular';
        }
      case 'best_rated':
        switch (lang) {
          case 'nl':
            return 'Beste Beoordeeld';
          case 'de':
            return 'Bestbewertete';
          case 'fr':
            return 'Mieux Notés';
          case 'es':
            return 'Mejor Valorados';
          default:
            return 'Best Rated';
        }
      case 'top_rated':
        switch (lang) {
          case 'nl':
            return 'Top Beoordeeld';
          case 'de':
            return 'Top Bewertet';
          case 'fr':
            return 'Top Notés';
          case 'es':
            return 'Top Valorados';
          default:
            return 'Top Rated';
        }
      case 'new_muas':
        switch (lang) {
          case 'nl':
            return 'Nieuwste';
          case 'de':
            return 'Neueste';
          case 'fr':
            return 'Plus récents';
          case 'es':
            return 'Más recientes';
          default:
            return 'Newest';
        }
      case 'hairstylist':
        switch (lang) {
          case 'nl':
            return 'Haarstylist';
          case 'de':
            return 'Friseur';
          case 'fr':
            return 'Coiffeur';
          case 'es':
            return 'Peluquero';
          default:
            return 'Hairstylist';
        }
      case 'hairstyling':
        switch (lang) {
          case 'nl':
            return 'Hairstyling';
          case 'de':
            return 'Hairstyling';
          case 'fr':
            return 'Coiffure';
          case 'es':
            return 'Peinado';
          default:
            return 'Hairstyling';
        }
      case 'bridal_makeup':
        switch (lang) {
          case 'nl':
            return 'Bruids Make-up';
          case 'de':
            return 'Braut Make-up';
          case 'fr':
            return 'Maquillage Mariée';
          case 'es':
            return 'Maquillaje de Novia';
          default:
            return 'Bridal Makeup';
        }
      case 'soft_glam':
        switch (lang) {
          case 'nl':
            return 'Soft Glam';
          case 'de':
            return 'Sanfter Glam';
          case 'fr':
            return 'Glam Doux';
          case 'es':
            return 'Glam Suave';
          default:
            return 'Soft Glam';
        }
      case 'natural_look':
        switch (lang) {
          case 'nl':
            return 'Natuurlijke Look';
          case 'de':
            return 'Natürlicher Look';
          case 'fr':
            return 'Look Naturel';
          case 'es':
            return 'Look Natural';
          default:
            return 'Natural Look';
        }
      case 'full_beat':
        switch (lang) {
          case 'nl':
            return 'Full Beat';
          case 'de':
            return 'Vollständiger Beat';
          case 'fr':
            return 'Beat Complet';
          case 'es':
            return 'Beat Completo';
          default:
            return 'Full Beat';
        }
      case 'color_pop':
        switch (lang) {
          case 'nl':
            return 'Color Pop';
          case 'de':
            return 'Farben Pop';
          case 'fr':
            return 'Pop de Couleur';
          case 'es':
            return 'Pop de Color';
          default:
            return 'Color Pop';
        }
      case 'editorial':
        switch (lang) {
          case 'nl':
            return 'Editorial';
          case 'de':
            return 'Editorial';
          case 'fr':
            return 'Éditorial';
          case 'es':
            return 'Editorial';
          default:
            return 'Editorial';
        }
      case 'evening_glam':
        switch (lang) {
          case 'nl':
            return 'Avond Glam';
          case 'de':
            return 'Abend Glam';
          case 'fr':
            return 'Glam Soirée';
          case 'es':
            return 'Glam Nocturno';
          default:
            return 'Evening Glam';
        }
      case 'on_location_services':
        switch (lang) {
          case 'nl':
            return 'Ter Plaatse Diensten';
          case 'de':
            return 'Vor-Ort-Services';
          case 'fr':
            return 'Services sur Site';
          case 'es':
            return 'Servicios en el Lugar';
          default:
            return 'On-Location Services';
        }
      case 'ziana':
        switch (lang) {
          case 'nl':
            return 'Ziana';
          case 'de':
            return 'Ziana';
          case 'fr':
            return 'Ziana';
          case 'es':
            return 'Ziana';
          default:
            return 'Ziana';
        }
      case 'full_glam':
        switch (lang) {
          case 'nl':
            return 'Full Glam';
          case 'de':
            return 'Vollständiger Glam';
          case 'fr':
            return 'Glam Complet';
          case 'es':
            return 'Glam Completo';
          default:
            return 'Full Glam';
        }
      case 'bridal':
        switch (lang) {
          case 'nl':
            return 'Bruids';
          case 'de':
            return 'Braut';
          case 'fr':
            return 'Mariée';
          case 'es':
            return 'Novia';
          default:
            return 'Bridal';
        }
      case 'natural_soft_glam':
        switch (lang) {
          case 'nl':
            return 'Natuurlijk/Zacht Glam';
          case 'de':
            return 'Natürlich/Weicher Glam';
          case 'fr':
            return 'Naturel/Doux Glam';
          case 'es':
            return 'Natural/Suave Glam';
          default:
            return 'Natural/Soft Glam';
        }
      case 'dark_skin':
        switch (lang) {
          case 'nl':
            return 'Donkere Huid';
          case 'de':
            return 'Dunkle Haut';
          case 'fr':
            return 'Peau Sombre';
          case 'es':
            return 'Piel Oscura';
          default:
            return 'Dark Skin';
        }
      case 'festival_looks':
        switch (lang) {
          case 'nl':
            return 'Festival Looks';
          case 'de':
            return 'Festival Looks';
          case 'fr':
            return 'Looks Festival';
          case 'es':
            return 'Looks de Festival';
          default:
            return 'Festival Looks';
        }
      case 'special_effects':
        switch (lang) {
          case 'nl':
            return 'Speciale Effecten';
          case 'de':
            return 'Spezialeffekte';
          case 'fr':
            return 'Effets Spéciaux';
          case 'es':
            return 'Efectos Especiales';
          default:
            return 'Special Effects';
        }
      case 'photoshoot':
        switch (lang) {
          case 'nl':
            return 'Fotoshoot';
          case 'de':
            return 'Fotoshooting';
          case 'fr':
            return 'Séance Photo';
          case 'es':
            return 'Sesión de Fotos';
          default:
            return 'Photoshoot';
        }
      case 'no_mua_found':
        switch (lang) {
          case 'nl':
            return 'Geen MUA gevonden';
          case 'de':
            return 'Keine MUA gefunden';
          case 'fr':
            return 'Aucun MUA trouvé';
          case 'es':
            return 'No se encontró MUA';
          default:
            return 'No MUA found';
        }
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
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
              // Status bar spacer
              SizedBox(height: MediaQuery.of(context).padding.top),
              _buildSearchBar(isDark),
              _buildCategoryTabs(isDark, languageProvider),
              Expanded(
                child: _buildMuaGrid(isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: isDark ? Colors.grey[800]! : const Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A202C),
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  hintText: 'Search makeup artists...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                    fontSize: 16,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    size: 24,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            // Clear search results
                            final muaProvider = Provider.of<MuaProvider>(context, listen: false);
                            muaProvider.searchMuas();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Filter Button - Less prominent
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      _showFilterModal();
                    },
                    child: Icon(
                      Icons.tune_rounded,
                      color: isDark ? Colors.grey[300] : Colors.grey[600],
                      size: 20,
                    ),
                  ),
                ),
              ),
              if (_hasActiveFilters)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF121212) : Colors.white,
                        width: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(bool isDark, LanguageProvider languageProvider) {
    final categories = _getCategories(languageProvider);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = _tabController.index == index;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: index > 0 ? 6 : 0,
                right: index < categories.length - 1 ? 6 : 0,
              ),
              child: GestureDetector(
                onTap: () {
                  _tabController.animateTo(index);
                  setState(() {});
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? const Color(0xFFF15E66) 
                        : (isDark ? const Color(0xFF1C1C20) : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFF15E66)
                          : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      categories[index],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        letterSpacing: -0.2,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? Colors.grey[300]
                                : const Color(0xFF6A6A72)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMuaGrid(bool isDark) {
    return Consumer<MuaProvider>(
      builder: (context, muaProvider, child) {
        if (muaProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
            ),
          );
        }

        if (muaProvider.muas.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.face_retouching_natural,
                  size: 64,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No makeup artists found',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[300] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your search or filters',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.88,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: muaProvider.muas.length,
          itemBuilder: (context, index) {
            final mua = muaProvider.muas[index];
            return _buildMuaCard(mua, isDark);
          },
        );
      },
    );
  }

  Widget _buildMuaCard(Map<String, dynamic> mua, bool isDark) {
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
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                mua['profileImage'] ?? 'assets/images/placeholders/avatar1.jpg',
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                    return Container(
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Center(
                      child: Text(
                        mua['full_name']?.toString().substring(0, 1) ?? 'M',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mua['full_name'] ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 32,
                    child: Text(
                      mua['shortBio'] ?? 'Professional makeup artist',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            (mua['rating'] ?? 0.0).toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${mua['review_count'] ?? 0})',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 12,
                            color: const Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _formatLocationShort(mua['country']),
                            style: TextStyle(
                              fontSize: 10,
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
          ],
        ),
      ),
    );
  }
}

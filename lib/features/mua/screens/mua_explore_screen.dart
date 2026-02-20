import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/mua_provider.dart';
import 'mua_profile_screen.dart';

class MuaExploreScreen extends StatefulWidget {
  const MuaExploreScreen({super.key});

  @override
  State<MuaExploreScreen> createState() => _MuaExploreScreenState();
}

class _MuaExploreScreenState extends State<MuaExploreScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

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

  String _formatLocation(String? location, String? country) {
    if (location == null || location.isEmpty) {
      return 'Location not set';
    }

    // If location already contains a comma, use it as is
    if (location.contains(',')) {
      return location;
    }

    // Otherwise, combine location with country if available
    if (country != null && country.isNotEmpty) {
      // Map country codes to full names
      final countryName = _getCountryName(country);
      return '$location, $countryName';
    }

    return location;
  }

  String _formatLocationShort(String? location, String? country) {
    // Only show country code, no city
    if (country != null && country.isNotEmpty) {
      return country.toUpperCase();
    }

    return 'N/A';
  }

  String _getCountryName(String countryCode) {
    final countryMap = {
      'NL': 'Netherlands',
      'BE': 'Belgium',
      'DE': 'Germany',
      'FR': 'France',
      'GB': 'United Kingdom',
      'UK': 'United Kingdom',
      'US': 'United States',
      'ES': 'Spain',
      'IT': 'Italy',
      'CH': 'Switzerland',
      'DK': 'Denmark',
      'SE': 'Sweden',
      'NO': 'Norway',
      'FI': 'Finland',
      'TR': 'Turkey',
      'MA': 'Morocco',
    };

    return countryMap[countryCode.toUpperCase()] ?? countryCode;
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
              // Header with back button and title
              _buildHeader(isDark),
              // Tabs
              _buildCategoryTabs(isDark),
              Expanded(
                child: _buildTabContent(isDark),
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
          // Back button - compact
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_back_ios,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
          ),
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
                  hintText: 'Search for looks, techniques, styles...',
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
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Back button - Clean and subtle
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_back_ios,
                  color: isDark
                      ? Colors.white.withOpacity(0.7)
                      : Colors.black87.withOpacity(0.6),
                  size: 20,
                ),
              ),
            ),
          ),
          // Page title - exactly centered
          Text(
            'Ontdekken',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(bool isDark) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.1 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: false,
            indicator: BoxDecoration(
              color: const Color(0xFFFF6F7E), // Softer pink at 85%
              borderRadius: BorderRadius.circular(10), // Soft border radius
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6F7E).withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor:
                isDark ? Colors.white.withOpacity(0.7) : Colors.black87,
            labelPadding: const EdgeInsets.symmetric(horizontal: 0),
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: isDark ? Colors.white.withOpacity(0.7) : Colors.black87,
            ),
            tabs: const [
              Tab(text: 'Most Booked'),
              Tab(text: 'Top Rated'),
              Tab(text: 'Most Popular'),
            ],
            onTap: (index) {
              setState(() {});
            },
          ),
        ),
        // Subtle divider line under tabs
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : const Color(0xFFE5E7EB),
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(bool isDark) {
    return Consumer<MuaProvider>(
      builder: (context, muaProvider, child) {
        if (muaProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
            ),
          );
        }

        final muas = muaProvider.muas;
        if (muas.isEmpty) {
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
                  'No looks found',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[300] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your search',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return TabBarView(
          controller: _tabController,
          children: [
            _buildMuaGrid(muas, isDark, 'booked'),
            _buildMuaGrid(muas, isDark, 'rated'),
            _buildMuaGrid(muas, isDark, 'popular'),
          ],
        );
      },
    );
  }

  Widget _buildMuaGrid(
    List<Map<String, dynamic>> muas,
    bool isDark,
    String cardType,
  ) {
    // Limit to 6 items per category
    final limitedMuas = muas.take(6).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.82,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: limitedMuas.length,
      itemBuilder: (context, index) {
        final mua = limitedMuas[index];
        return _buildMuaCard(mua, isDark, cardType);
      },
    );
  }

  Widget _buildMuaCard(
    Map<String, dynamic> mua,
    bool isDark,
    String cardType,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MuaProfileScreen(
              muaData: mua,
              readOnly: true,
            ),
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
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                mua['profileImage'] ?? 'assets/images/placeholders/avatar1.jpg',
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 130,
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
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mua['full_name'] ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mua['shortBio'] ?? 'Professional makeup artist',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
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
                            '(${mua['review_count'] ?? mua['reviews'] ?? 0})',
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
                            _formatLocationShort(
                                mua['location'], mua['country']),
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

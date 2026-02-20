import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../chat/screens/chat_screen.dart';
import 'salon_info_screen.dart';
import 'review_booking_screen.dart';
import 'all_reviews_screen.dart';
import '../widgets/ratings_header.dart';
import '../widgets/ratings_overview_card.dart';
import '../widgets/review_card.dart';

class MuaProfileScreen extends StatefulWidget {
  final Map<String, dynamic> muaData;
  final int? initialTabIndex;
  final String? highlightReviewId;
  final bool readOnly; // If true, hide booking functionality
  final bool hideBackButton; // If true, hide the back button in SliverAppBar

  const MuaProfileScreen({
    super.key,
    required this.muaData,
    this.initialTabIndex,
    this.highlightReviewId,
    this.readOnly = false,
    this.hideBackButton = false,
  });

  @override
  State<MuaProfileScreen> createState() => _MuaProfileScreenState();
}

class _MuaProfileScreenState extends State<MuaProfileScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  final ScrollController _reviewsScrollController = ScrollController();
  final GlobalKey _highlightedReviewKey = GlobalKey();
  int _currentImageIndex = 0;
  bool _isPopularServicesExpanded = true;
  bool _isOtherServicesExpanded = false;
  String _selectedRatingFilter = 'All Ratings';
  String _selectedSortOption = 'Most Recent';

  // Mock services data with prices, durations and popularity
  final Map<String, Map<String, dynamic>> services = {
    'Bridal Makeup': {'price': 120, 'duration': '120 min', 'isPopular': true},
    'Natural Glam': {'price': 80, 'duration': '60 min', 'isPopular': true},
    'Evening Makeup': {'price': 90, 'duration': '90 min', 'isPopular': true},
    'Hair Styling': {'price': 75, 'duration': '90 min', 'isPopular': true},
    'On-Location Services': {
      'price': 95,
      'duration': '120 min',
      'isPopular': true
    },
    'Ziana': {'price': 110, 'duration': '150 min', 'isPopular': true},
    'Photo Shoot': {'price': 100, 'duration': '120 min', 'isPopular': false},
    'Special Events': {'price': 110, 'duration': '90 min', 'isPopular': false},
    'K-Beauty': {'price': 85, 'duration': '60 min', 'isPopular': false},
    'Asian make-up': {'price': 80, 'duration': '90 min', 'isPopular': false},
    'Full Beat': {'price': 90, 'duration': '120 min', 'isPopular': false},
  };

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.initialTabIndex ?? 0;
    _tabController =
        TabController(length: 3, vsync: this, initialIndex: initialIndex);
    _pageController = PageController(initialPage: initialIndex);

    // If we need to highlight a review, wait for the tab to be built
    if (widget.highlightReviewId != null && initialIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToReview();
        });
      });
    }
  }

  void _scrollToReview() {
    if (_highlightedReviewKey.currentContext != null) {
      Scrollable.ensureVisible(
        _highlightedReviewKey.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.1, // Scroll to show the review near the top
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    _reviewsScrollController.dispose();
    super.dispose();
  }

  void _showFullScreenImage(
      BuildContext context, String imagePath, int initialIndex) {
    final portfolio = widget.muaData['portfolio'] as List?;
    if (portfolio == null || portfolio.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullScreenImageViewer(
          images: portfolio.cast<String>(),
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _showBookingDialog(String service, int price, String duration) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _BookingScreen(
          initialService: service,
          services: services,
        ),
      ),
    );
  }

  void _startChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          chatId: 'chat_${widget.muaData['id']}',
          muaId: widget.muaData['id'],
          muaName: widget.muaData['full_name'],
          muaImage: widget.muaData['profileImage'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            foregroundColor: isDark ? Colors.white : Colors.black87,
            elevation: isDark ? 0 : 0,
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
                : null,
            automaticallyImplyLeading: !widget.hideBackButton,
            leading: widget.hideBackButton
                ? null
                : IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFF15E66).withOpacity(0.8),
                      const Color(0xFFF15E66),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Full Screen Portfolio Images
                    Positioned.fill(
                      child: widget.muaData['portfolio'] != null &&
                              (widget.muaData['portfolio'] as List).isNotEmpty
                          ? PageView.builder(
                              controller: _pageController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentImageIndex = index;
                                });
                              },
                              itemCount:
                                  (widget.muaData['portfolio'] as List).length,
                              itemBuilder: (context, index) {
                                final portfolioImage = (widget
                                    .muaData['portfolio'] as List)[index];
                                return Container(
                                  color: Colors.white,
                                  child: Image.asset(
                                    portfolioImage,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.white,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.image_not_supported,
                                                size: 64,
                                                color: Color(0xFFF15E66),
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                'Portfolio foto ${index + 1}',
                                                style: const TextStyle(
                                                  color: Color(0xFFF15E66),
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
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
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.photo_library_outlined,
                                      size: 64,
                                      color: Color(0xFFF15E66),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Geen portfolio beschikbaar',
                                      style: const TextStyle(
                                        color: Color(0xFFF15E66),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                    // Photo Indicator Dots
                    if (widget.muaData['portfolio'] != null &&
                        (widget.muaData['portfolio'] as List).isNotEmpty)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            (widget.muaData['portfolio'] as List).length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentImageIndex == index
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.3),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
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
          ),
          SliverToBoxAdapter(
            child: Container(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // MUA Info Section
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and Rating
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.muaData['full_name'] ?? 'Unknown MUA',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Available',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Rating
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.muaData['rating'] ?? 4.5} (${widget.muaData['review_count'] ?? 0} reviews)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey[300]
                                    : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Bio
                        if (widget.muaData['shortBio'] != null)
                          Text(
                            widget.muaData['shortBio'],
                            style: TextStyle(
                              fontSize: 16,
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[700],
                              height: 1.4,
                            ),
                          ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SalonInfoScreen(muaData: widget.muaData),
                              ),
                            );
                          },
                          child: Text(
                            'Bekijk salon informatie',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFF15E66),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Location and Experience
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.muaData['location'] ??
                                    'Location not specified',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.work,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.muaData['experience'] ??
                                    'Experience not specified',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Special Services
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildSpecialtyButton('Hair Styling', isDark),
                            _buildSpecialtyButton(
                                'On-Location Services', isDark),
                            _buildSpecialtyButton('Ziana', isDark),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Tab Bar
                  Container(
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
                    child: TabBar(
                      controller: _tabController,
                      labelColor: const Color(0xFFF15E66),
                      unselectedLabelColor:
                          isDark ? Colors.grey[400] : Colors.grey[600],
                      indicatorColor: const Color(0xFFF15E66),
                      indicatorWeight: 3,
                      tabs: const [
                        Tab(text: 'Services'),
                        Tab(text: 'Reviews'),
                        Tab(text: 'Portfolio'),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildServicesTab(isDark),
                        _buildReviewsTab(isDark),
                        _buildPortfolioTab(isDark),
                      ],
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

  Widget _buildServicesTab(bool isDark) {
    final popularServices = services.entries
        .where((service) => service.value['isPopular'] == true)
        .toList();
    final otherServices = services.entries
        .where((service) => service.value['isPopular'] == false)
        .toList();

    // Rating distribution data - EXACT zoals screenshot
    final ratingDistribution = {
      5: 245,
      4: 28,
      3: 5,
      2: 1,
      1: 1,
    };
    final totalReviews = ratingDistribution.values.reduce((a, b) => a + b);
    final averageRating = 4.9;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Most Popular Services Section (always visible, max 4)
        Text(
          'Most Popular Services',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...popularServices.take(4).map((service) => _buildServiceCard(
              service.key,
              service.value['price'],
              service.value['duration'],
              isDark,
            )),
        // Other Services Dropdown
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          shape: Border(),
          collapsedShape: Border(),
          title: Text(
            'Other Services',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          initiallyExpanded: _isOtherServicesExpanded,
          onExpansionChanged: (expanded) {
            setState(() {
              _isOtherServicesExpanded = expanded;
            });
          },
          children: [
            ...otherServices.map((service) => _buildServiceCard(
                  service.key,
                  service.value['price'],
                  service.value['duration'],
                  isDark,
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildSpecialtyButton(String specialty, bool isDark) {
    return GestureDetector(
      onTap: () {
        // Handle specialty button tap
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$specialty service selected'),
            backgroundColor: const Color(0xFFF15E66),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF15E66).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFF15E66).withOpacity(0.3),
          ),
        ),
        child: Text(
          specialty,
          style: const TextStyle(
            color: Color(0xFFF15E66),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(
      String service, int price, String duration, bool isDark) {
    return GestureDetector(
      onTap: widget.readOnly
          ? null
          : () => _showBookingDialog(service, price, duration),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFF15E66),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        duration,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              '€$price',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFFF15E66),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab(bool isDark) {
    // Rating distribution data
    final ratingDistribution = {
      5: 245,
      4: 28,
      3: 5,
      2: 1,
      1: 1,
    };
    final totalReviews = ratingDistribution.values.reduce((a, b) => a + b);
    final averageRating = 4.9;

    // Sample reviews data
    final List<Map<String, dynamic>> reviews = [
      {
        'id': 'review_1',
        'name': 'Sarah Mitchell',
        'review':
            'Absolutely stunning work! Cecilia made me feel like a queen on my wedding day. The attention to detail was incredible and I felt so confident.',
        'rating': 5,
        'date': '2 days ago',
        'imageUrl': 'https://i.pravatar.cc/150?img=12',
        'service': 'Bridal Makeup',
      },
      {
        'id': 'review_2',
        'name': 'Emma Thompson',
        'review':
            'Professional and talented. Highly recommend! The makeup lasted all day and looked flawless in photos.',
        'rating': 5,
        'date': '1 week ago',
        'imageUrl': 'https://i.pravatar.cc/150?img=5',
        'service': 'Evening Makeup',
      },
      {
        'id': 'review_3',
        'name': 'Jessica Martinez',
        'review':
            'Great attention to detail and very friendly. Made me feel comfortable throughout the entire process.',
        'rating': 5,
        'date': '2 weeks ago',
        'imageUrl': 'https://i.pravatar.cc/150?img=8',
        'service': 'Natural Glam',
      },
      {
        'id': 'review_4',
        'name': 'Olivia Brown',
        'review':
            'Amazing experience! The makeup artist was punctual and the results exceeded my expectations.',
        'rating': 5,
        'date': '3 weeks ago',
        'imageUrl': 'https://i.pravatar.cc/150?img=10',
        'service': 'Hair Styling',
      },
      {
        'id': 'review_5',
        'name': 'Sophie Wilson',
        'review':
            'Beautiful work! The colors matched perfectly with my dress and the overall look was elegant.',
        'rating': 4,
        'date': '1 month ago',
        'imageUrl': 'https://i.pravatar.cc/150?img=15',
        'service': 'Bridal Makeup',
      },
    ];

    return ListView(
      controller: _reviewsScrollController,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
      children: [
        // Header - EXACT zoals screenshot
        RatingsHeader(
          onViewAll: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AllReviewsScreen(
                  muaData: widget.muaData,
                  reviews: reviews,
                  averageRating: averageRating,
                  totalReviews: totalReviews,
                  ratingDistribution: ratingDistribution,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        // Overview Card - EXACT zoals screenshot
        RatingsOverviewCard(
          averageRating: averageRating,
          totalReviews: totalReviews,
          ratingDistribution: ratingDistribution,
        ),
        const SizedBox(height: 28),
        // Filter/Sort Section - Klikbaar
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _showRatingFilterDialog(isDark),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      Text(
                        _selectedRatingFilter,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const Spacer(),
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
              onTap: () => _showSortDialog(isDark),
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
        const SizedBox(height: 24),
        // Review Cards - Modern en overzichtelijk
        ...reviews.map((review) {
          final reviewId = review['id'] as String?;
          final isHighlighted = reviewId == widget.highlightReviewId;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              key: isHighlighted ? _highlightedReviewKey : null,
              decoration: isHighlighted
                  ? BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFF15E66),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    )
                  : null,
              padding:
                  isHighlighted ? const EdgeInsets.all(2) : EdgeInsets.zero,
              child: _buildModernReviewCard(
                review['name'] as String,
                review['review'] as String,
                review['rating'] as int,
                review['date'] as String,
                review['imageUrl'] as String?,
                review['service'] as String?,
                isDark,
              ),
            ),
          );
        }),
        const SizedBox(height: 80),
      ],
    );
  }

  void _showRatingFilterDialog(bool isDark) {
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
                    'All Ratings',
                    '5 Stars',
                    '4 Stars',
                    '3 Stars',
                    '2 Stars',
                    '1 Star',
                  ].map((option) => GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedRatingFilter = option;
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
                              if (_selectedRatingFilter == option)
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

  void _showSortDialog(bool isDark) {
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
                            _selectedSortOption = option;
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
                              if (_selectedSortOption == option)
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

  Widget _buildModernReviewCard(
    String name,
    String review,
    int rating,
    String date,
    String? imageUrl,
    String? service,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? (Colors.grey[800] ?? Colors.grey[700]!)
              : (Colors.grey[200] ?? Colors.grey[300]!),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Profile + Name + Date
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: (imageUrl != null && imageUrl.isNotEmpty)
                    ? Image.network(
                        imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildFallbackAvatar(name, 28);
                        },
                      )
                    : _buildFallbackAvatar(name, 28),
              ),
              const SizedBox(width: 16),
              // Name and Date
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
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Stars
                        ...List.generate(
                          5,
                          (index) => Padding(
                            padding: EdgeInsets.only(right: index < 4 ? 2 : 0),
                            child: Icon(
                              index < rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: const Color(0xFFFFD700),
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '($rating.0)',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    if (service != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF15E66).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          service,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFF15E66),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Review Text
          Text(
            review,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey[300] : Colors.black87,
              height: 1.5,
              fontWeight: FontWeight.normal,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 16),
          // Helpful Button
          Row(
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: Icon(
                  Icons.thumb_up_outlined,
                  size: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                label: Text(
                  'Helpful',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackAvatar(String name, double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF15E66).withOpacity(0.1),
      child: Text(
        name.split(' ').map((e) => e[0]).join(),
        style: const TextStyle(
          color: Color(0xFFF15E66),
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildPortfolioTab(bool isDark) {
    final portfolio = widget.muaData['portfolio'] as List?;

    if (portfolio == null || portfolio.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Geen portfolio beschikbaar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Deze MUA heeft nog geen portfolio foto\'s geüpload',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[500] : Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: portfolio.length,
            itemBuilder: (context, index) {
              final imagePath = portfolio[index];
              return GestureDetector(
                onTap: () => _showFullScreenImage(context, imagePath, index),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        Container(
                          color: Colors.white,
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.white,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.image_not_supported,
                                        size: 32,
                                        color: Color(0xFFF15E66),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Foto ${index + 1}',
                                        style: const TextStyle(
                                          color: Color(0xFFF15E66),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // Like and Share Icons Overlay
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Share Icon (left)
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Foto ${index + 1} geëxporteerd! ➡️'),
                                          backgroundColor:
                                              const Color(0xFFF15E66),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    child: SvgPicture.asset(
                                      'assets/images/upload.svg',
                                      width: 16,
                                      height: 16,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // Like Icon (right)
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Foto ${index + 1} geliked! ❤️'),
                                          backgroundColor: Colors.red,
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    child: const Icon(
                                      Icons.favorite_border,
                                      color: Colors.white,
                                      size: 16,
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAboutTab(bool isDark) {
    String businessAddress = '';
    if (widget.muaData['businessName'] != null) {
      businessAddress += '${widget.muaData['businessName']}\n';
    }
    if (widget.muaData['businessAddress'] != null) {
      businessAddress += '${widget.muaData['businessAddress']}\n';
    }
    String cityCountry = '';
    if (widget.muaData['city'] != null || widget.muaData['location'] != null) {
      cityCountry += widget.muaData['city'] ?? widget.muaData['location'] ?? '';
    }
    if (widget.muaData['country'] != null) {
      if (cityCountry.isNotEmpty) cityCountry += ', ';
      cityCountry += widget.muaData['country'];
    }
    if (cityCountry.isNotEmpty) {
      businessAddress += cityCountry;
    }
    if (businessAddress.isEmpty) {
      businessAddress = 'Not provided';
    }

    String openingHours = '';
    if (widget.muaData['weekdayHours'] != null) {
      openingHours += 'Ma - Vr: ${widget.muaData['weekdayHours']}\n';
    }
    if (widget.muaData['saturdayHours'] != null) {
      openingHours += 'Za: ${widget.muaData['saturdayHours']}\n';
    }
    if (widget.muaData['sundayHours'] != null) {
      openingHours += 'Zo: ${widget.muaData['sundayHours']}';
    }
    if (openingHours.isEmpty) {
      openingHours = 'Not provided';
    }

    String contactInfo = '';
    if (widget.muaData['phone'] != null) {
      contactInfo += '${widget.muaData['phone']}\n';
    }
    if (widget.muaData['email'] != null) {
      contactInfo += '${widget.muaData['email']}\n';
    }
    if (widget.muaData['instagram'] != null) {
      contactInfo += widget.muaData['instagram'];
    }
    if (contactInfo.isEmpty) {
      contactInfo = 'Not provided';
    }

    String professionalInfo = '';
    if (widget.muaData['experience'] != null) {
      professionalInfo += 'Ervaring: ${widget.muaData['experience']}\n';
    }
    if (widget.muaData['languages'] != null) {
      professionalInfo +=
          'Talen: ${(widget.muaData['languages'] as List).join(', ')}';
    }
    if (professionalInfo.isEmpty) {
      professionalInfo = 'Not provided';
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildInfoCard(
          isDark: isDark,
          title: 'Over mij',
          content: widget.muaData['bio'] ?? 'No bio available',
        ),
        _buildInfoCard(
          isDark: isDark,
          title: 'Contact',
          content: contactInfo,
        ),
        _buildInfoCard(
          isDark: isDark,
          title: 'Adres',
          content: businessAddress,
        ),
        _buildInfoCard(
          isDark: isDark,
          title: 'Openingstijden',
          content: openingHours,
        ),
        _buildInfoCard(
          isDark: isDark,
          title: 'Professionele informatie',
          content: professionalInfo,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required bool isDark,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class FullScreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullScreenImageViewer({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.close, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: TextStyle(color: isDark ? Colors.white : Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Center(
                      child: Image.asset(
                        widget.images[index],
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.image_not_supported,
                                  size: 64,
                                  color: Colors.white54,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Image not found',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Like and Share Icons Overlay for Fullscreen
                  Positioned(
                    bottom: 50,
                    right: 20,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Share Icon (left)
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Foto ${index + 1} gedeeld! 📤'),
                                    backgroundColor: const Color(0xFFF15E66),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: SvgPicture.asset(
                                'assets/images/upload.svg',
                                width: 24,
                                height: 24,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Like Icon (right)
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Foto ${index + 1} geliked! ❤️'),
                                    backgroundColor: Colors.red,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.favorite_border,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (widget.images.length > 1)
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingScreen extends StatefulWidget {
  final String initialService;
  final Map<String, Map<String, dynamic>> services;

  const _BookingScreen({
    required this.initialService,
    required this.services,
  });

  @override
  State<_BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<_BookingScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  Set<String> selectedServices = {};
  String? locationType; // 'salon' or 'on-location'
  String locationAddress = '';
  final TextEditingController _locationController = TextEditingController();
  final PageController _calendarPageController =
      PageController(initialPage: 1000);
  int _currentMonthOffset = 0;

  // Available time slots
  final List<String> availableTimes = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00'
  ];

  @override
  void initState() {
    super.initState();
    selectedServices.add(widget.initialService);
  }

  @override
  void dispose() {
    _calendarPageController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  int get totalPrice {
    return selectedServices.fold<int>(0, (sum, serviceName) {
      return sum + ((widget.services[serviceName]?['price'] as int?) ?? 0);
    });
  }

  DateTime get currentMonth {
    final now = DateTime.now();
    return DateTime(now.year, now.month + _currentMonthOffset, 1);
  }

  List<DateTime> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;

    // Get the weekday of the first day (1 = Monday, 7 = Sunday)
    final firstWeekday = firstDay.weekday;

    // Calculate leading empty days
    final leadingEmptyDays = firstWeekday - 1;

    final days = <DateTime>[];

    // Add leading empty days
    for (int i = 0; i < leadingEmptyDays; i++) {
      days.add(DateTime(0)); // Use year 0 to indicate empty
    }

    // Add actual days
    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    return days;
  }

  String _getMonthName(int month) {
    const monthNames = [
      'Januari',
      'Februari',
      'Maart',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Augustus',
      'September',
      'Oktober',
      'November',
      'December'
    ];
    return monthNames[month - 1];
  }

  void _showAddServiceDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Selecteer service',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.services.length,
                itemBuilder: (context, index) {
                  final entry = widget.services.entries.elementAt(index);
                  final isAlreadySelected =
                      selectedServices.contains(entry.key);

                  return GestureDetector(
                    onTap: isAlreadySelected
                        ? null
                        : () {
                            setState(() {
                              selectedServices.add(entry.key);
                            });
                            Navigator.pop(context);
                          },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isAlreadySelected
                            ? (isDark
                                ? const Color(0xFF404040)
                                : Colors.grey[300])
                            : (isDark
                                ? const Color(0xFF404040)
                                : Colors.grey[100]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF606060)
                              : Colors.grey[300]!,
                        ),
                      ),
                      child: Opacity(
                        opacity: isAlreadySelected ? 0.5 : 1.0,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.value['duration'],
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
                            Text(
                              '€${entry.value['price']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF15E66),
                              ),
                            ),
                            if (isAlreadySelected) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.check_circle,
                                  color: Color(0xFFF15E66)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
        shape: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.grey.withOpacity(0.2),
            width: 0.5,
          ),
        ),
        title: Text(
          'Boek afspraak',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Calendar Section
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Month Header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() {
                              _currentMonthOffset--;
                            });
                          },
                          color: const Color(0xFFF15E66),
                        ),
                        Text(
                          '${_getMonthName(currentMonth.month)} ${currentMonth.year}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() {
                              _currentMonthOffset++;
                            });
                          },
                          color: const Color(0xFFF15E66),
                        ),
                      ],
                    ),
                  ),
                  // Weekday headers
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['Ma', 'Di', 'Wo', 'Do', 'Vr', 'Za', 'Zo']
                          .map((day) => SizedBox(
                                width: 40,
                                child: Center(
                                  child: Text(
                                    day,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Swipeable Calendar Grid
                  Container(
                    height: 240,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: PageView.builder(
                      controller: _calendarPageController,
                      onPageChanged: (page) {
                        setState(() {
                          _currentMonthOffset = page - 1000;
                        });
                      },
                      itemBuilder: (context, pageIndex) {
                        final monthOffset = pageIndex - 1000;
                        final month = DateTime(
                          DateTime.now().year,
                          DateTime.now().month + monthOffset,
                          1,
                        );
                        final days = _getDaysInMonth(month);
                        final today = DateTime.now();

                        return GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            childAspectRatio: 1,
                          ),
                          itemCount: days.length,
                          itemBuilder: (context, index) {
                            final date = days[index];

                            // Empty cell
                            if (date.year == 0) {
                              return const SizedBox();
                            }

                            final isSelected = selectedDate != null &&
                                selectedDate!.day == date.day &&
                                selectedDate!.month == date.month &&
                                selectedDate!.year == date.year;
                            final isToday = date.day == today.day &&
                                date.month == today.month &&
                                date.year == today.year;
                            final isPast = date.isBefore(
                                DateTime(today.year, today.month, today.day));

                            return GestureDetector(
                              onTap: isPast
                                  ? null
                                  : () {
                                      setState(() {
                                        selectedDate = date;
                                      });
                                    },
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFF15E66)
                                      : isToday
                                          ? const Color(0xFFF15E66)
                                              .withOpacity(0.3)
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isToday && !isSelected
                                      ? Border.all(
                                          color: const Color(0xFFF15E66),
                                          width: 2)
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    '${date.day}',
                                    style: TextStyle(
                                      color: isPast
                                          ? (isDark
                                              ? Colors.grey[700]
                                              : Colors.grey[400])
                                          : isSelected
                                              ? Colors.white
                                              : isToday
                                                  ? const Color(0xFFF15E66)
                                                  : (isDark
                                                      ? Colors.white
                                                      : Colors.black87),
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // Available Times Section
            if (selectedDate != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Beschikbare tijden',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      height: 100,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: availableTimes.length,
                        itemBuilder: (context, index) {
                          final time = availableTimes[index];
                          final isSelected = selectedTime != null &&
                              '${selectedTime!.hour}:${selectedTime!.minute.toString().padLeft(2, '0')}' ==
                                  time;

                          return GestureDetector(
                            onTap: () {
                              final timeParts = time.split(':');
                              setState(() {
                                selectedTime = TimeOfDay(
                                  hour: int.parse(timeParts[0]),
                                  minute: int.parse(timeParts[1]),
                                );
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFF15E66)
                                    : (isDark
                                        ? const Color(0xFF404040)
                                        : Colors.grey[100]),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? const Color(0xFF606060)
                                          : Colors.grey[300]!),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  time,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white
                                            : Colors.black87),
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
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
            ],

            // Location Selection Section
            if (selectedDate != null && selectedTime != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Locatie',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  locationType = 'salon';
                                  locationAddress = '';
                                  _locationController.clear();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: locationType == 'salon'
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? const Color(0xFF404040)
                                          : Colors.grey[100]),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: locationType == 'salon'
                                        ? const Color(0xFFF15E66)
                                        : (isDark
                                            ? const Color(0xFF606060)
                                            : Colors.grey[300]!),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.store,
                                      color: locationType == 'salon'
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.white
                                              : Colors.black87),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Salon',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: locationType == 'salon'
                                            ? Colors.white
                                            : (isDark
                                                ? Colors.white
                                                : Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  locationType = 'on-location';
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: locationType == 'on-location'
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? const Color(0xFF404040)
                                          : Colors.grey[100]),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: locationType == 'on-location'
                                        ? const Color(0xFFF15E66)
                                        : (isDark
                                            ? const Color(0xFF606060)
                                            : Colors.grey[300]!),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: locationType == 'on-location'
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.white
                                              : Colors.black87),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Op locatie',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: locationType == 'on-location'
                                            ? Colors.white
                                            : (isDark
                                                ? Colors.white
                                                : Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Location input field for on-location
                    if (locationType == 'on-location') ...[
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: _locationController,
                          onChanged: (value) {
                            setState(() {
                              locationAddress = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Voer het adres in',
                            hintStyle: TextStyle(
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            filled: true,
                            fillColor: isDark
                                ? const Color(0xFF404040)
                                : Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],

            // Services Section
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Services',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          '€$totalPrice',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Selected services list
                  ...selectedServices.map((serviceName) {
                    final serviceData = widget.services[serviceName];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF15E66).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF15E66),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  serviceName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  serviceData?['duration'] ?? '',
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
                          Text(
                            '€${serviceData?['price']}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF15E66),
                            ),
                          ),
                          if (selectedServices.length > 1) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedServices.remove(serviceName);
                                });
                              },
                              child: const Icon(
                                Icons.close,
                                color: Color(0xFFF15E66),
                                size: 20,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                  // Add service button
                  GestureDetector(
                    onTap: _showAddServiceDialog,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          '+ Voeg nog een service toe',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFF15E66),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Confirm Button
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: selectedDate != null &&
                          selectedTime != null &&
                          selectedServices.isNotEmpty &&
                          locationType != null &&
                          (locationType == 'salon' ||
                              (locationType == 'on-location' &&
                                  locationAddress.isNotEmpty))
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReviewBookingScreen(
                                selectedServices:
                                    selectedServices.map((serviceId) {
                                  final service = widget.services[serviceId]!;
                                  return {
                                    'id': service['id'],
                                    'name': service['name'],
                                    'price': service['price'],
                                    'duration': service['duration'],
                                  };
                                }).toList(),
                                selectedDate: selectedDate!,
                                selectedTime: selectedTime!,
                                locationType: locationType!,
                                locationAddress: locationAddress,
                                services: widget.services.values.toList(),
                                totalPrice: totalPrice.toDouble(),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    disabledBackgroundColor: Colors.grey[400],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                    shadowColor: const Color(0xFFF15E66).withOpacity(0.3),
                  ),
                  child: const Text(
                    'Ga verder',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
}

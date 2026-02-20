import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';

class AllReviewsScreen extends StatefulWidget {
  final Map<String, dynamic> muaData;
  final List<Map<String, dynamic>> reviews;
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;
  final bool allowReplies;

  const AllReviewsScreen({
    super.key,
    required this.muaData,
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
    this.allowReplies = false,
  });

  @override
  State<AllReviewsScreen> createState() => _AllReviewsScreenState();
}

class _AllReviewsScreenState extends State<AllReviewsScreen> {
  String _selectedRatingFilter = 'All Ratings';
  String _selectedSortOption = 'Most Recent';
  int? _highlightedReviewIndex;
  Map<String, String> _reviewReplies = {};

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    // Filter reviews based on selected filter
    List<Map<String, dynamic>> filteredReviews = List.from(widget.reviews);
    if (_selectedRatingFilter == '5 Stars') {
      filteredReviews = filteredReviews.where((r) => r['rating'] == 5).toList();
    } else if (_selectedRatingFilter == '4 Stars') {
      filteredReviews = filteredReviews.where((r) => r['rating'] == 4).toList();
    } else if (_selectedRatingFilter == '3 Stars') {
      filteredReviews = filteredReviews.where((r) => r['rating'] == 3).toList();
    } else if (_selectedRatingFilter == '2 Stars') {
      filteredReviews = filteredReviews.where((r) => r['rating'] == 2).toList();
    } else if (_selectedRatingFilter == '1 Star') {
      filteredReviews = filteredReviews.where((r) => r['rating'] == 1).toList();
    }

    // Sort reviews
    if (_selectedSortOption == 'Most Recent') {
      // Already sorted by date (newest first)
    } else if (_selectedSortOption == 'Oldest First') {
      filteredReviews = filteredReviews.reversed.toList();
    } else if (_selectedSortOption == 'Highest Rated') {
      filteredReviews
          .sort((a, b) => (b['rating'] as int).compareTo(a['rating'] as int));
    } else if (_selectedSortOption == 'Lowest Rated') {
      filteredReviews
          .sort((a, b) => (a['rating'] as int).compareTo(b['rating'] as int));
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        title: Text(
          'All Reviews',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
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
            // Filter/Sort Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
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
            ),
            // Reviews List
            Expanded(
              child: filteredReviews.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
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
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                      itemCount: filteredReviews.length,
                      itemBuilder: (context, index) {
                        final review = filteredReviews[index];
                        final isHighlighted =
                            _highlightedReviewIndex != null &&
                                widget.reviews.indexOf(review) ==
                                    _highlightedReviewIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildModernReviewCard(
                            review['id'] as String? ?? '',
                            review['name'] as String,
                            review['review'] as String,
                            review['rating'] as int,
                            review['date'] as String,
                            review['imageUrl'] as String?,
                            review['service'] as String?,
                            isDark,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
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
    String reviewId,
    String name,
    String review,
    int rating,
    String date,
    String? imageUrl,
    String? service,
    bool isDark,
  ) {
    final existingReply = _reviewReplies[reviewId];
    final hasReply = existingReply != null && existingReply.isNotEmpty;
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
          // Reply Section (only if allowReplies is true)
          if (widget.allowReplies) ...[
            if (hasReply) ...[
              Container(
                margin: const EdgeInsets.only(left: 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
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
                            color: isDark ? Colors.grey[300] : Colors.grey[700],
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
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showReplyDialog(isDark, reviewId, existingReply),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      existingReply,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => _showReplyDialog(isDark, reviewId, null),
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
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ],
          ] else ...[
            // Helpful Button (only if replies are not allowed)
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
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../mua/screens/mua_profile_screen.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    // Sample reviews data - in production this would come from an API
    final List<Map<String, dynamic>> reviews = [
      {
        'id': '1',
        'muaId': 'mua_emma_johnson',
        'muaName': 'Emma Johnson',
        'muaImage': null,
        'service': 'Bridal Makeup',
        'rating': 5,
        'comment':
            'Amazing service! Emma was professional and created the perfect bridal look. Highly recommend!',
        'date': '2024-01-15',
        'muaReply':
            'Thank you so much! It was a pleasure working with you on your special day. Wishing you all the happiness!',
        'muaReplyDate': '2024-01-16',
      },
      {
        'id': '2',
        'muaId': 'mua_sarah_williams',
        'muaName': 'Sarah Williams',
        'muaImage': null,
        'service': 'Evening Makeup',
        'rating': 4,
        'comment':
            'Great makeup artist, very talented. The look was perfect for the event.',
        'date': '2024-01-10',
        'muaReply': null,
      },
      {
        'id': '3',
        'muaId': 'mua_lisa_anderson',
        'muaName': 'Lisa Anderson',
        'muaImage': null,
        'service': 'Editorial Makeup',
        'rating': 5,
        'comment':
            'Absolutely stunning work! Lisa is incredibly skilled and made me feel beautiful.',
        'date': '2024-01-05',
        'muaReply':
            'Thank you for your kind words! You were a joy to work with.',
        'muaReplyDate': '2024-01-06',
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Reviews',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: reviews.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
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
                      'No Reviews Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your reviews will appear here after you book and complete appointments',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...reviews.map((review) => Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _buildReviewCard(context, review, isDark),
                      )),
                ],
              ),
            ),
    );
  }

  Widget _buildReviewCard(
      BuildContext context, Map<String, dynamic> review, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          // Navigate to MUA profile
          final muaData = {
            'id': review['muaId'] ??
                'mua_${review['muaName'].toString().toLowerCase().replaceAll(' ', '_')}',
            'full_name': review['muaName'],
            'profileImage': review['muaImage'],
            'phoneNumber': '+31 6 12345678',
            'email':
                '${review['muaName'].toString().toLowerCase().replaceAll(' ', '.')}@muamatch.com',
            'location': 'Amsterdam',
            'rating': (review['rating'] as int).toDouble(),
            'totalReviews': 24,
            'specialties': [review['service']],
            'portfolio': [],
            'services': [
              {
                'name': review['service'],
                'price': '€85',
                'duration': '2 hours',
              }
            ],
          };

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MuaProfileScreen(
                muaData: muaData,
                initialTabIndex: 1, // Reviews tab
                highlightReviewId: review['id'] as String?,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF404040) : const Color(0xFFE5E7EB),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // MUA Header
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        review['muaName'][0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review['muaName'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : const Color(0xFF1A1A1A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          review['service'],
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Rating
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    Icons.star,
                    size: 20,
                    color: index < review['rating']
                        ? const Color(0xFFFFD700) // Yellow/Gold
                        : Colors.grey[300]!,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Review Comment
              Text(
                review['comment'],
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? Colors.grey[300] : const Color(0xFF1A1A1A),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              // Date
              Text(
                review['date'],
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[500] : Colors.grey[500],
                ),
              ),
              // MUA Reply
              if (review['muaReply'] != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E1E1E)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF404040)
                          : const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.reply,
                            size: 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            review['muaName'],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        review['muaReply'],
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? Colors.grey[300]
                              : const Color(0xFF1A1A1A),
                          height: 1.5,
                        ),
                      ),
                      if (review['muaReplyDate'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          review['muaReplyDate'],
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey[500] : Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

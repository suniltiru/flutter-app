import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/theme_provider.dart';

class BookingsHistoryScreen extends StatefulWidget {
  const BookingsHistoryScreen({super.key});

  @override
  State<BookingsHistoryScreen> createState() => _BookingsHistoryScreenState();
}

class _BookingsHistoryScreenState extends State<BookingsHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock booking data
  final List<Map<String, dynamic>> _upcomingBookings = [
    {
      'id': '1',
      'muaName': 'Emma Wilson',
      'muaImage': 'https://via.placeholder.com/60x60/F15E66/FFFFFF?text=EW',
      'service': 'Bridal Makeup',
      'date': '2024-02-15',
      'time': '10:00 AM',
      'timezone': 'CET',
      'location': 'Kalverstraat 123, 1012 PA Amsterdam, Netherlands',
      'price': '€85',
      'status': 'confirmed',
      'notes': 'Wedding day makeup',
    },
    {
      'id': '2',
      'muaName': 'Sophie Chen',
      'muaImage': 'https://via.placeholder.com/60x60/4CAF50/FFFFFF?text=SC',
      'service': 'Event Makeup',
      'date': '2024-02-20',
      'time': '2:00 PM',
      'timezone': 'CET',
      'location': 'Damrak 42, 1012 LK Amsterdam, Netherlands',
      'price': '€95',
      'status': 'pending',
      'notes': 'Birthday party',
    },
  ];

  final List<Map<String, dynamic>> _pastBookings = [
    {
      'id': '3',
      'muaName': 'Maria Rodriguez',
      'muaImage': 'https://via.placeholder.com/60x60/2196F3/FFFFFF?text=MR',
      'service': 'Natural Look',
      'date': '2024-01-10',
      'time': '11:00 AM',
      'timezone': 'CET',
      'location': 'Leidsestraat 15, 1017 PA Amsterdam, Netherlands',
      'price': '€75',
      'status': 'completed',
      'notes': 'Job interview makeup',
      'rating': 5,
      'review':
          'Amazing experience! Very professional and the makeup looked perfect.',
    },
    {
      'id': '4',
      'muaName': 'Lisa Martinez',
      'muaImage': 'https://via.placeholder.com/60x60/FF9800/FFFFFF?text=LM',
      'service': 'Glam Look',
      'date': '2024-01-05',
      'time': '3:00 PM',
      'timezone': 'CET',
      'location': 'Rokin 78, 1012 KW Amsterdam, Netherlands',
      'price': '€90',
      'status': 'completed',
      'notes': 'New Year party',
      'rating': 4,
      'review': 'Great service, would book again!',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(
          'Bookings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFFF15E66),
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor:
                  isDark ? Colors.grey[400] : const Color(0xFF666666),
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUpcomingBookings(isDark),
          _buildPastBookings(isDark),
        ],
      ),
    );
  }

  Widget _buildUpcomingBookings(bool isDark) {
    if (_upcomingBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.calendar_today,
        title: 'No Upcoming Bookings',
        subtitle: 'You don\'t have any upcoming appointments',
        isDark: isDark,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _upcomingBookings.length,
      itemBuilder: (context, index) {
        final booking = _upcomingBookings[index];
        return _buildBookingCard(booking, isUpcoming: true, isDark: isDark);
      },
    );
  }

  Widget _buildPastBookings(bool isDark) {
    if (_pastBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'No Past Bookings',
        subtitle: 'You haven\'t completed any appointments yet',
        isDark: isDark,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _pastBookings.length,
      itemBuilder: (context, index) {
        final booking = _pastBookings[index];
        return _buildBookingCard(booking, isUpcoming: false, isDark: isDark);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF15E66).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 40,
              color: const Color(0xFFF15E66),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking,
      {required bool isUpcoming, required bool isDark}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF404040) : const Color(0xFFE0E0E0),
        ),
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
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFF15E66).withOpacity(0.1),
                child: Text(
                  booking['muaName'].split(' ').map((e) => e[0]).join(),
                  style: const TextStyle(
                    color: Color(0xFFF15E66),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking['muaName'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking['service'],
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(booking['status']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking['status'].toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(booking['status']),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoItem(Icons.calendar_today, booking['date'], isDark),
              const SizedBox(width: 16),
              _buildInfoItem(
                Icons.access_time,
                '${booking['time']} · ${booking['timezone'] ?? 'CET'}',
                isDark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLocationItem(booking['location']),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                booking['price'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF15E66),
                ),
              ),
              const Spacer(),
              if (isUpcoming) ...[
                OutlinedButton(
                  onPressed: () => _cancelBooking(booking),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _rescheduleBooking(booking),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF15E66),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Reschedule'),
                ),
              ] else ...[
                if (booking['rating'] == null)
                  ElevatedButton(
                    onPressed: () => _rateBooking(booking),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Rate & Review'),
                  )
                else
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < booking['rating']
                            ? Icons.star
                            : Icons.star_border,
                        size: 16,
                        color: Colors.amber,
                      );
                    }),
                  ),
              ],
            ],
          ),
          if (booking['notes'] != null && booking['notes'].isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      booking['notes'],
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (booking['review'] != null && booking['review'].isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF15E66).withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFF15E66).withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Review:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF15E66),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking['review'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationItem(String location) {
    return GestureDetector(
      onTap: () async {
        // Open Google Maps with the location
        final encodedLocation = Uri.encodeComponent(location);
        final googleMapsUrl = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$encodedLocation',
        );

        if (await canLaunchUrl(googleMapsUrl)) {
          await launchUrl(
            googleMapsUrl,
            mode: LaunchMode.externalApplication,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 16,
            color: Color(0xFFF15E66),
          ),
          const SizedBox(width: 8),
          const Text(
            'Location',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF15E66),
                      decoration: TextDecoration.underline,
                      decorationColor: Color(0xFFF15E66),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _cancelBooking(Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: Text(
            'Are you sure you want to cancel your appointment with ${booking['muaName']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking cancelled successfully'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _rescheduleBooking(Map<String, dynamic> booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reschedule functionality coming soon!'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _rateBooking(Map<String, dynamic> booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rating functionality coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

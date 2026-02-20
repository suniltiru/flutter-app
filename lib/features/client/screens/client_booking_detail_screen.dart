import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/models/booking_model.dart';
import '../../../shared/utils/date_formatter.dart';
import '../../mua/screens/mua_profile_screen.dart';
import '../widgets/client_chat_screen.dart';
import 'review_screen.dart';

class ClientBookingDetailScreen extends StatefulWidget {
  final BookingModel booking;

  const ClientBookingDetailScreen({
    super.key,
    required this.booking,
  });

  @override
  State<ClientBookingDetailScreen> createState() =>
      _ClientBookingDetailScreenState();
}

class _ClientBookingDetailScreenState extends State<ClientBookingDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    final booking = widget.booking;
    final muaName = booking.muaName;
    final service = booking.service;
    final time = booking.time;
    final date = booking.date;
    final price = booking.price;
    final location = booking.location;
    final status = booking.status;
    final timezone = DateFormatter.formatTimezone(booking.timezone);
    
    // Determine if booking is on-location or at salon
    // If location contains "Salon" or "Studio" or is empty, it's at salon
    // Otherwise, it's on-location (client's address)
    final isOnLocation = location.isNotEmpty && 
                         !location.toLowerCase().contains('salon') && 
                         !location.toLowerCase().contains('studio') &&
                         location.toLowerCase() != 'thuis' &&
                         location.toLowerCase() != 'hotel';
    
    // Determine display address: for salon bookings don't show address (it's the MUA's own location)
    // For on-location bookings, use the location field which contains client's full address
    final String? displayAddress;
    if (isOnLocation) {
      // For on-location bookings, use the client's address from location field
      displayAddress = location.isNotEmpty ? location : null;
    } else {
      // For salon bookings, don't show service address - it's the MUA's own location
      displayAddress = null;
    }

    // Parse time string and create full DateTime for booking
    DateTime? bookingDateTime;
    try {
      // Remove any existing AM/PM from the time string
      String cleanTime = time
          .replaceAll(RegExp(r'\s*(AM|PM)', caseSensitive: false), '')
          .trim();

      final parts = cleanTime.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts.length > 1 ? parts[1] : '0');

      // Check if original time string had PM (after 12:00)
      bool isPM = time.toUpperCase().contains('PM');
      if (isPM && hour != 12) {
        hour += 12;
      } else if (!isPM && hour == 12) {
        hour = 0;
      }

      bookingDateTime = DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      // If parsing fails, use date only (midnight)
      bookingDateTime = DateTime(date.year, date.month, date.day);
    }

    // Check if booking is more than 24 hours away
    final now = DateTime.now();
    final duration = bookingDateTime.difference(now);
    final hoursUntilBooking = duration.inHours;
    // Can cancel if more than 24 hours away (not in the past and more than 24 hours)
    final canCancel = duration.inMilliseconds > 0 && hoursUntilBooking > 24;

    // Format date
    final weekday =
        ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][date.weekday % 7];
    final month = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][date.month - 1];
    final formattedDate = DateFormatter.formatDate(date);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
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
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Booking Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MUA Header Card - Light pink background
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : const Color(0xFFFFF0F0), // Light pink
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // MUA Name Row
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF15E66), // Red circle
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            muaName.isNotEmpty
                                ? muaName.substring(0, 1).toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              muaName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getStatusLabel(booking),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getStatusColor(booking),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Date Row
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Color(0xFFF15E66),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Date',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[400] : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Time Row
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Color(0xFFF15E66),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Time',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[400] : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$time · $timezone',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Location Type Row - compact, no badge
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Color(0xFFF15E66),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Type afspraak:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isOnLocation ? 'Op Locatie' : 'Salon',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  // Address Row - show appropriate address based on location type
                  // Only show address if it's available (null means don't show for salon bookings without address)
                  if (displayAddress != null && displayAddress.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        if (displayAddress == null) return;
                        final encodedLocation = Uri.encodeComponent(displayAddress);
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isOnLocation ? Icons.home : Icons.store,
                            size: 16,
                            color: const Color(0xFFF15E66),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Service address',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              displayAddress,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF15E66),
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFFF15E66),
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Contact MUA Section
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ClientChatScreen(chatId: muaName),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD), // Light blue background
                        border: Border.all(
                          color: const Color(0xFF2196F3), // Blue border
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            color: const Color(0xFF2196F3), // Blue icon
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Chat',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2196F3), // Blue text
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _showCallDialog(muaName, isDark);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFFE8F5E9), // Light green background
                        border: Border.all(
                          color: const Color(0xFF4CAF50), // Green border
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.call_outlined,
                            color: const Color(0xFF4CAF50), // Green icon
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Call',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF4CAF50), // Green text
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // View MUA Profile Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MuaProfileScreen(muaData: {
                        'name': muaName,
                        'id': booking.muaId,
                      }),
                    ),
                  );
                },
                icon: const Icon(Icons.account_circle_outlined),
                label: const Text(
                  'View MUA Profile',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFF15E66),
                  side: const BorderSide(color: Color(0xFFF15E66)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Services Section
            Text(
              'Services',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : const Color(0xFFFFF0F0), // Light pink
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '90 min',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '€${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF15E66),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment Summary Section
            Text(
              'Payment Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
                'Services Subtotal', '€${price.toStringAsFixed(0)}', isDark),
            const SizedBox(height: 8),
            _buildSummaryRow('Service Fee', '€2.50', isDark, isSubtle: true),
            const SizedBox(height: 12),
            Divider(
              color: isDark ? Colors.grey[700] : Colors.grey,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Grand Total',
              '€${(price + 2.50).toStringAsFixed(2)}',
              isDark,
              isBold: true,
            ),
            // Show deposit paid for confirmed, upcoming, and completed bookings
            if (status == 'confirmed' || status == 'upcoming' || status == 'completed') ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: const Color(0xFF4CAF50),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Deposit paid',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '€${((price + 2.50) * 0.2).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Show refund info for cancelled bookings only
            if (status == 'cancelled') ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF2A2A2A),
                            const Color(0xFF1E1E1E),
                          ]
                        : [
                            const Color(0xFFF8F9FA),
                            Colors.white,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF15E66).withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF15E66).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.payment,
                            size: 20,
                            color: Color(0xFFF15E66),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Payment Processing',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Payment will be processed within 3–5 business days',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),

            // Action Buttons
            if (booking.isAwaitingPayment)
              // Awaiting Payment - Show Pay Deposit button
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _handleDepositPayment(booking, isDark);
                      },
                      icon: const Icon(Icons.payment),
                      label: Text(
                        'Pay Deposit (€${((price + 2.50) * 0.2).toStringAsFixed(2)})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF15E66),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Less prominent cancel button - text button style
                  TextButton(
                    onPressed: () {
                      _showCancelDialog(muaName, isDark, isRequest: false);
                    },
                    child: Text(
                      'Cancel Booking',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark 
                            ? Colors.grey[400] 
                            : Colors.grey[600],
                        decoration: TextDecoration.underline,
                        decorationColor: isDark 
                            ? Colors.grey[400] 
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              )
            else if (status == 'pending' ||
                status == 'upcoming' ||
                (status == 'confirmed' && canCancel))
              // Waiting for MUA or other cancellable states
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final isRequest = status == 'pending' || booking.isWaitingForMua;
                        _showCancelDialog(muaName, isDark, isRequest: isRequest);
                      },
                      icon: const Icon(Icons.close),
                      label: Text(
                        (status == 'pending' || booking.isWaitingForMua) 
                            ? 'Cancel Request' 
                            : 'Cancel Booking',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              )
            else if (status == 'confirmed' && !canCancel)
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.orange.withOpacity(0.15)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange[700],
                          size: 24,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Annuleren niet meer mogelijk',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Je kunt deze boeking niet meer annuleren omdat deze binnen 24 uur plaatsvindt. Neem direct contact op met $muaName via de chat of bel functie hierboven.',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white.withOpacity(0.7)
                                : Colors.black87.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              )
            else if (status == 'completed')
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              booking: booking,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.rate_review_outlined),
                      label: const Text(
                        'Write Review',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF35C17E),
                        side: const BorderSide(color: Color(0xFF35C17E)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              )
            else if (status == 'refused')
              Column(
                children: [
                  Text(
                    'This booking is refused.',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              )
            else
              SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(BookingModel booking) {
    if (booking.status == 'confirmed') {
      return 'CONFIRMED';
    } else if (booking.status == 'completed') {
      return 'COMPLETED';
    } else if (booking.isAwaitingPayment) {
      return 'AWAITING PAYMENT';
    } else if (booking.isWaitingForMua) {
      return 'WAITING FOR MUA';
    } else if (booking.status == 'pending') {
      return 'PENDING';
    } else {
      return booking.status.toUpperCase();
    }
  }

  Color _getStatusColor(BookingModel booking) {
    if (booking.status == 'confirmed' || booking.status == 'upcoming') {
      return const Color(0xFF4CAF50);
    } else if (booking.status == 'completed') {
      return const Color(0xFF2196F3);
    } else if (booking.isAwaitingPayment) {
      return const Color(0xFFFF6B35);
    } else if (booking.isWaitingForMua) {
      return const Color(0xFFFF9F1C);
    } else {
      return Colors.grey;
    }
  }

  void _handleDepositPayment(BookingModel booking, bool isDark) {
    // Calculate grand total (service + service fee)
    const serviceFee = 2.50;
    final grandTotal = booking.price + serviceFee;
    final depositAmount = grandTotal * 0.2;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
        title: Text(
          'Pay Deposit',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deposit Amount:',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '€${depositAmount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '20% of grand total (€${grandTotal.toStringAsFixed(2)})',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showPaymentMethodSelection(booking, depositAmount, grandTotal, serviceFee, isDark);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF15E66),
            ),
            child: const Text(
              'Continue',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethodSelection(BookingModel booking, double depositAmount, double grandTotal, double serviceFee, bool isDark) {
    String? selectedPaymentMethod;
    String? selectedBank;
    final cardNumberController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          bool isFormValid() {
            if (selectedPaymentMethod == null) return false;
            if (selectedPaymentMethod == 'apple_pay') return true;
            if (selectedPaymentMethod == 'card') {
              return cardNumberController.text.isNotEmpty &&
                     nameController.text.isNotEmpty &&
                     expiryController.text.isNotEmpty &&
                     cvvController.text.isNotEmpty;
            }
            if (selectedPaymentMethod == 'ideal') {
              return selectedBank != null;
            }
            return false;
          }
          
          return PopScope(
            canPop: false,
            child: Dialog(
              backgroundColor: Colors.transparent,
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose Payment Method',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select your preferred payment method',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Payment Methods
                      _buildPaymentMethodOption(
                        context,
                        setState,
                        'Card',
                        Icons.credit_card,
                        selectedPaymentMethod == 'card',
                        () => setState(() => selectedPaymentMethod = 'card'),
                        isDark,
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentMethodOption(
                        context,
                        setState,
                        'Apple Pay',
                        Icons.apple,
                        selectedPaymentMethod == 'apple_pay',
                        () => setState(() => selectedPaymentMethod = 'apple_pay'),
                        isDark,
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentMethodOption(
                        context,
                        setState,
                        'iDEAL',
                        Icons.account_balance,
                        selectedPaymentMethod == 'ideal',
                        () => setState(() => selectedPaymentMethod = 'ideal'),
                        isDark,
                      ),
                      // Show payment form when method is selected
                      if (selectedPaymentMethod != null) ...[
                        const SizedBox(height: 24),
                        if (selectedPaymentMethod == 'card')
                          _buildCardPaymentForm(cardNumberController, nameController, expiryController, cvvController, setState, isDark)
                        else if (selectedPaymentMethod == 'ideal')
                          _buildIdealPaymentForm(selectedBank, (bank) => setState(() => selectedBank = bank), isDark),
                      ],
                      const SizedBox(height: 24),
                      // Deposit Summary
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Deposit Amount:',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.grey[400] : Colors.grey[700],
                              ),
                            ),
                            Text(
                              '€${depositAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                cardNumberController.dispose();
                                nameController.dispose();
                                expiryController.dispose();
                                cvvController.dispose();
                                Navigator.pop(context);
                              },
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: isFormValid()
                                  ? () {
                                      if (selectedPaymentMethod == 'ideal' && selectedBank != null) {
                                        // For iDEAL, show bank redirect screen
                                        cardNumberController.dispose();
                                        nameController.dispose();
                                        expiryController.dispose();
                                        cvvController.dispose();
                                        Navigator.pop(context);
                                        _showIdealBankRedirect(booking, depositAmount, grandTotal, serviceFee, selectedBank!, isDark);
                                      } else {
                                        // For Card and Apple Pay, go directly to processing
                                        cardNumberController.dispose();
                                        nameController.dispose();
                                        expiryController.dispose();
                                        cvvController.dispose();
                                        Navigator.pop(context);
                                        _showPaymentProcessing(booking, depositAmount, grandTotal, serviceFee, selectedPaymentMethod!, isDark);
                                      }
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF15E66),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Text(
                                'Pay Now',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardPaymentForm(TextEditingController cardNumberController, TextEditingController nameController, TextEditingController expiryController, TextEditingController cvvController, StateSetter setState, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Card Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        // Card Number
        TextField(
          controller: cardNumberController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Card Number',
            hintText: '1234 5678 9012 3456',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
            labelStyle: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
          ),
          keyboardType: TextInputType.number,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        const SizedBox(height: 12),
        // Name on Card
        TextField(
          controller: nameController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Name on Card',
            hintText: 'John Doe',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
            labelStyle: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
          ),
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        const SizedBox(height: 12),
        // Expiry and CVV
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: expiryController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Expiry Date',
                  hintText: 'MM/YY',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                  labelStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                  ),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: cvvController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'CVV',
                  hintText: '123',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                  labelStyle: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                  ),
                ),
                keyboardType: TextInputType.number,
                obscureText: true,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIdealPaymentForm(String? selectedBank, Function(String) onBankSelected, bool isDark) {
    final banks = [
      'ABN AMRO',
      'ING',
      'Rabobank',
      'SNS Bank',
      'ASN Bank',
      'Triodos Bank',
      'bunq',
      'Knab',
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Bank',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...banks.map((bank) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () => onBankSelected(bank),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selectedBank == bank
                    ? (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100])
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selectedBank == bank
                      ? const Color(0xFFF15E66)
                      : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                  width: selectedBank == bank ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance,
                    color: selectedBank == bank
                        ? const Color(0xFFF15E66)
                        : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      bank,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: selectedBank == bank ? FontWeight.w600 : FontWeight.normal,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  if (selectedBank == bank)
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFFF15E66),
                      size: 24,
                    ),
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildPaymentMethodOption(
    BuildContext context,
    StateSetter setState,
    String title,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF2D2D2D) : Colors.grey[100])
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFFF15E66)
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFF15E66),
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _showIdealBankRedirect(BookingModel booking, double depositAmount, double grandTotal, double serviceFee, String selectedBank, bool isDark) {
    // Show iDEAL bank redirect screen
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Bank Logo/Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.account_balance,
                    size: 40,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Redirecting to $selectedBank',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'You will be redirected to your bank\'s secure payment page to complete the payment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Deposit Amount:',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[700],
                            ),
                          ),
                          Text(
                            '€${depositAmount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Simulate redirect to bank
                      _showPaymentProcessing(booking, depositAmount, grandTotal, serviceFee, 'ideal', isDark);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Continue to $selectedBank',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPaymentProcessing(BookingModel booking, double depositAmount, double grandTotal, double serviceFee, String paymentMethod, bool isDark) {
    // Show payment processing screen
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false, // Prevent back button during processing
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
                ),
                const SizedBox(height: 24),
                Text(
                  'Processing Payment...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Processing payment via ${paymentMethod == 'card' ? 'Card' : paymentMethod == 'apple_pay' ? 'Apple Pay' : 'iDEAL'}...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Simulate payment processing (2 seconds)
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close processing dialog
      _showPaymentSuccess(booking, depositAmount, grandTotal, serviceFee, paymentMethod, isDark);
    });
  }

  void _showPaymentSuccess(BookingModel booking, double depositAmount, double grandTotal, double serviceFee, String paymentMethod, bool isDark) {
    // Show payment success screen
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false, // Prevent back button
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C20) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Payment Successful!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Payment Method:',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          Text(
                            paymentMethod == 'card' ? 'Card' : paymentMethod == 'apple_pay' ? 'Apple Pay' : 'iDEAL',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Deposit Paid:',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          Text(
                            '€${depositAmount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Grand Total:',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          Text(
                            '€${grandTotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Booking Status:',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF35C17E).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFF35C17E).withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'CONFIRMED',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF35C17E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Your booking has been confirmed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close success dialog
                      _processDepositPayment(booking);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF15E66),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'View Booking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _processDepositPayment(BookingModel booking) {
    // Update booking status to confirmed
    // In a real app, this would call a payment service and update the backend
    // For now, we'll update the local state and navigate back
    
    // Create updated booking with confirmed status
    final updatedBooking = BookingModel(
      id: booking.id,
      muaId: booking.muaId,
      muaName: booking.muaName,
      userId: booking.userId,
      service: booking.service,
      date: booking.date,
      time: booking.time,
      timezone: booking.timezone,
      location: booking.location,
      price: booking.price,
      status: 'confirmed', // Change to confirmed
      pendingSubstatus: null, // Clear pending substatus
      createdAt: booking.createdAt,
    );
    
    // Navigate back to booking detail with updated status
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ClientBookingDetailScreen(booking: updatedBooking),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    bool isDark, {
    bool isBold = false,
    bool isSubtle = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSubtle ? 12 : (isBold ? 14 : 13),
            fontWeight: isSubtle
                ? FontWeight.w400
                : (isBold ? FontWeight.w600 : FontWeight.w500),
            color: isSubtle
                ? (isDark ? Colors.grey[500] : Colors.grey[500])
                : (isDark ? Colors.white : Colors.black),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isSubtle ? 12 : (isBold ? 16 : 13),
            fontWeight: isSubtle
                ? FontWeight.w500
                : (isBold ? FontWeight.bold : FontWeight.w600),
            color: isSubtle
                ? (isDark ? Colors.grey[400] : Colors.grey[600])
                : (isDark ? Colors.white : Colors.black),
          ),
        ),
      ],
    );
  }

  void _showCallDialog(String muaName, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
        title: Text(
          'Call $muaName',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF34C759).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.call,
                color: Color(0xFF34C759),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Call $muaName',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '+31 6 12345678',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              final Uri launchUri = Uri(
                scheme: 'tel',
                path: '+31612345678',
              );
              if (await canLaunchUrl(launchUri)) {
                await launchUrl(launchUri);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not launch call'),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            icon: const Icon(Icons.call, color: Colors.white),
            label: const Text(
              'Call',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF34C759),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(String muaName, bool isDark, {bool isRequest = false}) {
    String? selectedReason;
    final reasons = [
      'Change of plans',
      'Found another MUA',
      'Date no longer available',
      'Other',
    ];

    final title = isRequest ? 'Cancel Request' : 'Cancel Booking';
    final contentText = isRequest 
        ? 'Please select a reason for cancelling your request:'
        : 'Please select a reason for cancelling:';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1C1C20) : Colors.white,
          title: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contentText,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selectedReason != null
                        ? const Color(0xFFF15E66)
                        : Colors.transparent,
                  ),
                ),
                child: DropdownButton<String>(
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  value: selectedReason,
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Select reason',
                      style: TextStyle(
                        color: isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                  ),
                  items: reasons.map((reason) {
                    return DropdownMenuItem<String>(
                      value: reason,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          reason,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedReason = value);
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: selectedReason != null
                  ? () {
                      final message = isRequest
                          ? 'Request cancelled - Reason: $selectedReason'
                          : 'Booking cancelled - Reason: $selectedReason';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                      Navigator.pop(context);
                      Navigator.pop(context);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                disabledBackgroundColor: Colors.grey[400],
              ),
              child: Text(
                isRequest ? 'Cancel Request' : 'Cancel Booking',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

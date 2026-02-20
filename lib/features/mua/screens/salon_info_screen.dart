import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/language_provider.dart';

class SalonInfoScreen extends StatelessWidget {
  final Map<String, dynamic> muaData;

  const SalonInfoScreen({
    super.key,
    required this.muaData,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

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
        title: Text(
          _getLocalizedText(context, 'salon_info', 'Salon Info'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium Salon Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.04)
                      : const Color(0xFFF0E0E3).withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.2)
                        : Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Salon Name
                    Text(
                      muaData['salonName'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Address and Map in Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Address Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : const Color(0xFF6A6A72),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${muaData['address'] ?? 'Straatnaam 123'}, ${muaData['postalCode'] ?? '1234 AB'} ${muaData['city'] ?? 'Amsterdam'}, ${muaData['country'] ?? 'Nederland'}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: isDark
                                          ? Colors.grey[300]
                                          : const Color(0xFF4A4755),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Compact Map Preview
                      _buildCompactMapPreview(context, isDark),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Premium Description Section
            _buildMinimalSectionHeader(
                context,
                _getLocalizedText(context, 'about_salon', 'Over de Salon'),
                isDark,
                showAccent: true),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.04)
                      : const Color(0xFFF0F0F0),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.2)
                        : Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                muaData['description'] ??
                    'Welkom bij onze professionele salon! Wij bieden een breed scala aan beauty diensten aan in een luxe en ontspannen omgeving. Ons team van ervaren specialisten staat klaar om u te helpen met al uw beauty behoeften. Van bruidsmake-up tot dagelijkse looks, wij zorgen ervoor dat u er op uw best uitziet.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.75,
                  letterSpacing: 0.05,
                  color: isDark ? Colors.grey[300] : const Color(0xFF4A4755),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Premium Opening Hours Section
            _buildMinimalSectionHeader(
                context,
                _getLocalizedText(context, 'opening_hours', 'Opening Hours'),
                isDark,
                showAccent: true),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C20) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.04)
                      : const Color(0xFFF0F0F0),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.2)
                        : Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ..._getOpeningHours().entries.map((entry) {
                    final isToday = _isToday(entry.key);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 10),
                      decoration: BoxDecoration(
                        color: isToday
                            ? (isDark
                                ? const Color(0xFFF15E66).withOpacity(0.08)
                                : const Color(0xFFF15E66).withOpacity(0.04))
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                entry.key,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isToday
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  color: isToday
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? Colors.grey[300]
                                          : const Color(0xFF4A4755)),
                                ),
                              ),
                              if (isToday) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF15E66).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: const Color(0xFFF15E66).withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    'Vandaag',
                                    style: TextStyle(
                                      color: const Color(0xFFF15E66),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            entry.value,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: isToday
                                  ? const Color(0xFFF15E66)
                                  : (isDark
                                      ? Colors.white
                                      : const Color(0xFF1A202C)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 36),

            // Premium Contact Section
            _buildMinimalSectionHeader(
                context,
                _getLocalizedText(context, 'contact', 'Contact'),
                isDark,
                showAccent: false),
            const SizedBox(height: 20),
            _buildPremiumContactRow(
                context,
                muaData['phone'] ?? '+31 20 123 4567',
                Icons.phone_outlined,
                'Bellen',
                isDark,
                () => SalonInfoScreen._makePhoneCall(
                    context, 
                    muaData['phone'] ?? muaData['phoneNumber'] ?? '+31 20 123 4567',
                    muaData['full_name'] ?? muaData['name'] ?? 'MUA')),
            const SizedBox(height: 10),
            _buildPremiumContactRow(
                context,
                muaData['email'] ?? 'info@salon.nl',
                Icons.email_outlined,
                'E-mailen',
                isDark,
                () => SalonInfoScreen._sendEmail(context, muaData['email'] ?? 'info@salon.nl')),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMapPreview(BuildContext context, bool isDark) {
    return InkWell(
      onTap: () {
        // Safely open Maps - fire and forget to prevent blocking
        if (context.mounted) {
          _openMaps(context); // This is async but we don't await it
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 120,
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : const Color(0xFFD0D0D0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Use realistic map pattern (safe fallback)
              // Google Maps requires API key configuration, so we use a styled placeholder
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFF5F5F0),
                ),
                child: CustomPaint(
                  painter: RealisticMapPainter(isDark: isDark),
                ),
              ),
              // Label above pin (like "Salongegevens")
              Positioned(
                top: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.2),
                        width: 0.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      muaData['salonName'] ?? 'Salon',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFF1A1A1A)
                            : const Color(0xFF2A2A2A),
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              // Pin marker (Apple Maps style)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    CustomPaint(
                      size: const Size(24, 32),
                      painter: AppleMapsPinPainter(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1A202C),
      ),
    );
  }

  Widget _buildPremiumSectionHeader(
      BuildContext context, String title, bool isDark) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF15E66),
                Color(0xFFFF8A95),
              ],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: isDark ? Colors.white : const Color(0xFF1A202C),
          ),
        ),
      ],
    );
  }

  Widget _buildMinimalSectionHeader(
      BuildContext context, String title, bool isDark,
      {bool showAccent = false}) {
    return Row(
      children: [
        if (showAccent) ...[
          Container(
            width: 2,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFFF15E66).withOpacity(0.4),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : const Color(0xFF1A202C),
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumContactRow(BuildContext context, String value,
      IconData icon, String actionLabel, bool isDark, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C20) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.04)
                : const Color(0xFFF0F0F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.15)
                  : Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getIconColor(icon).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: _getIconColor(icon),
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : const Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey[400]
                          : const Color(0xFF6A6A72),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: isDark ? Colors.grey[500] : Colors.grey[400],
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(String dayName) {
    final now = DateTime.now();
    final today = now.weekday;
    final dayMap = {
      'Monday': 1,
      'Tuesday': 2,
      'Wednesday': 3,
      'Thursday': 4,
      'Friday': 5,
      'Saturday': 6,
      'Sunday': 7,
    };
    return dayMap[dayName] == today;
  }

  static Future<void> _makePhoneCall(BuildContext context, String phoneNumber, String muaName) async {
    if (!context.mounted) return;

    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode(context);

    // Show confirmation dialog (consistent with other screens)
    final shouldCall = await showDialog<bool>(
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
              'Ready to call $muaName?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              phoneNumber,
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
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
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

    if (shouldCall != true || !context.mounted) return;

    try {
      // Remove any spaces or special characters except + and digits
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final phoneUrl = Uri.parse('tel:$cleanPhone');

      if (await canLaunchUrl(phoneUrl)) {
        await launchUrl(phoneUrl);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kan telefoon niet openen'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij bellen: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  static Future<void> _sendEmail(BuildContext context, String email) async {
    if (!context.mounted) return;

    try {
      final emailUrl = Uri.parse('mailto:$email');

      if (await canLaunchUrl(emailUrl)) {
        await launchUrl(emailUrl);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kan email app niet openen'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij emailen: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _openMaps(BuildContext context) async {
    // Check if context is still mounted
    if (!context.mounted) return;

    try {
      // Check for valid coordinates first (latitude/longitude)
      final lat = muaData['latitude'];
      final lng = muaData['longitude'];
      final hasValidCoordinates = lat != null && 
                                  lng != null && 
                                  lat is num && 
                                  lng is num &&
                                  lat >= -90 && lat <= 90 &&
                                  lng >= -180 && lng <= 180;

      // Build address string safely, checking each part
      final addressParts = <String>[];
      
      final street = muaData['address'];
      if (street != null && street.toString().trim().isNotEmpty) {
        addressParts.add(street.toString().trim());
      }
      
      final postalCode = muaData['postalCode'];
      if (postalCode != null && postalCode.toString().trim().isNotEmpty) {
        addressParts.add(postalCode.toString().trim());
      }
      
      final city = muaData['city'];
      if (city != null && city.toString().trim().isNotEmpty) {
        addressParts.add(city.toString().trim());
      }
      
      final country = muaData['country'];
      if (country != null && country.toString().trim().isNotEmpty) {
        addressParts.add(country.toString().trim());
      }

      final addressString = addressParts.join(', ');
      final hasValidAddress = addressString.trim().isNotEmpty;

      // If no valid coordinates or address, show unavailable message
      if (!hasValidCoordinates && !hasValidAddress) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location unavailable'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // Build URL safely
      Uri? appleMapsUrl;
      Uri? googleMapsUrl;

      if (hasValidCoordinates) {
        // Use coordinates if available (more accurate)
        try {
          appleMapsUrl = Uri.parse('https://maps.apple.com/?ll=${lat},${lng}&q=${Uri.encodeComponent(addressString.isNotEmpty ? addressString : 'Location')}');
          googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=${lat},${lng}');
        } catch (e) {
          print('Error creating coordinate URLs: $e');
        }
      }

      // Fallback to address if coordinates not available or URL creation failed
      if (appleMapsUrl == null && hasValidAddress) {
        try {
          final encodedAddress = Uri.encodeComponent(addressString);
          appleMapsUrl = Uri.parse('https://maps.apple.com/?q=$encodedAddress');
          googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedAddress');
        } catch (e) {
          print('Error creating address URLs: $e');
        }
      }

      // Try to open maps if we have valid URLs
      if (appleMapsUrl != null || googleMapsUrl != null) {
        bool opened = false;

        // Try Apple Maps first (iOS)
        if (appleMapsUrl != null) {
          try {
            if (await canLaunchUrl(appleMapsUrl)) {
              await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
              opened = true;
            }
          } catch (e) {
            print('Error launching Apple Maps: $e');
          }
        }

        // Fallback to Google Maps if Apple Maps didn't work
        if (!opened && googleMapsUrl != null) {
          try {
            if (await canLaunchUrl(googleMapsUrl)) {
              await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
              opened = true;
            }
          } catch (e) {
            print('Error launching Google Maps: $e');
          }
        }

        // Show message if no maps app could be opened
        if (!opened && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kan Maps niet openen. Controleer of Maps geïnstalleerd is.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Should not reach here, but safety check
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location unavailable'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Catch any unexpected errors
      print('Error in _openMaps: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location unavailable'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Widget _buildInfoRow(BuildContext context, String title, String value,
      IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF15E66), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(BuildContext context, String value, IconData icon,
      bool isDark, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFF15E66), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF1A202C),
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  color: isDark ? Colors.grey[500] : Colors.grey[400],
                  size: 16),
            ],
          ),
        ),
      ),
    );
  }

  bool _isOpenNow() {
    final now = DateTime.now();
    final today = now.weekday;

    String? hoursToday;
    switch (today) {
      case 1:
        hoursToday = '09:00 - 18:00';
        break;
      case 2:
        hoursToday = '09:00 - 18:00';
        break;
      case 3:
        hoursToday = '09:00 - 18:00';
        break;
      case 4:
        hoursToday = '09:00 - 20:00';
        break;
      case 5:
        hoursToday = '09:00 - 20:00';
        break;
      case 6:
        hoursToday = '10:00 - 17:00';
        break;
      case 7:
        hoursToday = 'Closed';
        break;
    }

    if (hoursToday == null || hoursToday == 'Closed') {
      return false;
    }

    try {
      final parts = hoursToday.split(' - ');
      final openTimeParts = parts[0].split(':');
      final closeTimeParts = parts[1].split(':');

      final openHour = int.parse(openTimeParts[0]);
      final openMinute = int.parse(openTimeParts[1]);
      final closeHour = int.parse(closeTimeParts[0]);
      final closeMinute = int.parse(closeTimeParts[1]);

      final openingTime =
          DateTime(now.year, now.month, now.day, openHour, openMinute);
      final closingTime =
          DateTime(now.year, now.month, now.day, closeHour, closeMinute);

      return now.isAfter(openingTime) && now.isBefore(closingTime);
    } catch (e) {
      return false;
    }
  }

  Map<String, String> _getOpeningHours() {
    return {
      'Monday': '09:00 - 18:00',
      'Tuesday': '09:00 - 18:00',
      'Wednesday': '09:00 - 18:00',
      'Thursday': '09:00 - 20:00',
      'Friday': '09:00 - 20:00',
      'Saturday': '10:00 - 17:00',
      'Sunday': 'Closed',
    };
  }

  List<String> _getFacilities() {
    return (muaData['facilities'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        ['WiFi', 'Parking', 'Wheelchair Accessible'];
  }

  String _getLocalizedText(
      BuildContext context, String key, String defaultValue) {
    final lang = Provider.of<LanguageProvider>(context, listen: false)
        .locale
        .languageCode;

    switch (key) {
      case 'salon_info':
        switch (lang) {
          case 'nl':
            return 'Salon Informatie';
          case 'de':
            return 'Salon Informationen';
          case 'fr':
            return 'Informations sur le Salon';
          case 'es':
            return 'Información del Salón';
          default:
            return defaultValue;
        }
      case 'about_salon':
        switch (lang) {
          case 'nl':
            return 'Over de Salon';
          case 'de':
            return 'Über den Salon';
          case 'fr':
            return 'À propos du Salon';
          case 'es':
            return 'Sobre el Salón';
          default:
            return defaultValue;
        }
      case 'salon_type':
        switch (lang) {
          case 'nl':
            return 'Salon Type';
          case 'de':
            return 'Salon Typ';
          case 'fr':
            return 'Type de Salon';
          case 'es':
            return 'Tipo de Salón';
          default:
            return defaultValue;
        }
      case 'capacity':
        switch (lang) {
          case 'nl':
            return 'Capaciteit';
          case 'de':
            return 'Kapazität';
          case 'fr':
            return 'Capacité';
          case 'es':
            return 'Capacidad';
          default:
            return defaultValue;
        }
      case 'established':
        switch (lang) {
          case 'nl':
            return 'Opgericht';
          case 'de':
            return 'Gegründet';
          case 'fr':
            return 'Établi';
          case 'es':
            return 'Establecido';
          default:
            return defaultValue;
        }
      case 'location':
        switch (lang) {
          case 'nl':
            return 'Locatie';
          case 'de':
            return 'Standort';
          case 'fr':
            return 'Emplacement';
          case 'es':
            return 'Ubicación';
          default:
            return defaultValue;
        }
      case 'contact':
        switch (lang) {
          case 'nl':
            return 'Contact';
          case 'de':
            return 'Kontakt';
          case 'fr':
            return 'Contact';
          case 'es':
            return 'Contacto';
          default:
            return defaultValue;
        }
      case 'opening_hours':
        switch (lang) {
          case 'nl':
            return 'Openingstijden';
          case 'de':
            return 'Öffnungszeiten';
          case 'fr':
            return 'Heures d\'ouverture';
          case 'es':
            return 'Horario de Apertura';
          default:
            return defaultValue;
        }
      case 'facilities':
        switch (lang) {
          case 'nl':
            return 'Faciliteiten';
          case 'de':
            return 'Ausstattung';
          case 'fr':
            return 'Équipements';
          case 'es':
            return 'Comodidades';
          default:
            return defaultValue;
        }
      case 'open_now':
        switch (lang) {
          case 'nl':
            return 'Nu Open';
          case 'de':
            return 'Jetzt geöffnet';
          case 'fr':
            return 'Ouvert maintenant';
          case 'es':
            return 'Abierto ahora';
          default:
            return defaultValue;
        }
      case 'closed':
        switch (lang) {
          case 'nl':
            return 'Gesloten';
          case 'de':
            return 'Geschlossen';
          case 'fr':
            return 'Fermé';
          case 'es':
            return 'Cerrado';
          default:
            return defaultValue;
        }
      case 'view_on_map':
        switch (lang) {
          case 'nl':
            return 'Bekijk op Kaart';
          case 'de':
            return 'Auf Karte ansehen';
          case 'fr':
            return 'Voir sur la carte';
          case 'es':
            return 'Ver en el mapa';
          default:
            return defaultValue;
        }
      case 'open_in_maps':
        switch (lang) {
          case 'nl':
            return 'Open in Maps';
          case 'de':
            return 'In Karten öffnen';
          case 'fr':
            return 'Ouvrir dans Maps';
          case 'es':
            return 'Abrir en Mapas';
          default:
            return defaultValue;
        }
      default:
        return defaultValue;
    }
  }

  Color _getIconColor(IconData icon) {
    if (icon == Icons.phone_outlined) {
      return const Color(0xFF34C759); // Green for phone
    } else if (icon == Icons.email_outlined) {
      return const Color(0xFF007AFF); // Blue for email
    } else if (icon == Icons.language_outlined) {
      return const Color(0xFFFF9500); // Orange for website
    }
    return const Color(0xFFF15E66); // Default accent color
  }
}

// Custom painter for map pattern
class MapPatternPainter extends CustomPainter {
  final bool isDark;

  MapPatternPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.03)
          : Colors.black.withOpacity(0.04)
      ..strokeWidth = 1;

    // Draw grid lines to simulate map tiles
    const gridSize = 35.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // Draw road-like lines
    final roadPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06)
      ..strokeWidth = 2.5;

    // Horizontal road
    canvas.drawLine(
      Offset(0, size.height * 0.55),
      Offset(size.width, size.height * 0.55),
      roadPaint,
    );

    // Vertical road
    canvas.drawLine(
      Offset(size.width * 0.45, 0),
      Offset(size.width * 0.45, size.height),
      roadPaint,
    );

    // Secondary road (diagonal)
    final secondaryRoadPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.04)
          : Colors.black.withOpacity(0.04)
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.3),
      Offset(size.width * 0.8, size.height * 0.7),
      secondaryRoadPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Realistic map painter (Apple Maps style)
class RealisticMapPainter extends CustomPainter {
  final bool isDark;

  RealisticMapPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // Base background color (light beige/grey like Apple Maps)
    final backgroundPaint = Paint()
      ..color = isDark
          ? const Color(0xFF2A2A2A)
          : const Color(0xFFF5F5F0);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    // Draw green areas (parks) - more visible
    final greenPaint = Paint()
      ..color = isDark
          ? const Color(0xFF2A3A2A)
          : const Color(0xFFD4E8D4);

    // Top-right green area (like industrial park)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.55, 0, size.width * 0.45, size.height * 0.35),
        const Radius.circular(3),
      ),
      greenPaint,
    );

    // Bottom-left green area
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.6, size.width * 0.3, size.height * 0.4),
        const Radius.circular(3),
      ),
      greenPaint,
    );

    // Draw buildings (white/grey rectangles with outlines)
    final buildingPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.12)
          : Colors.white;

    final buildingOutlinePaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.08)
          : Colors.grey.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Building 1 (left)
    final building1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.05, size.height * 0.15, size.width * 0.22, size.height * 0.18),
      const Radius.circular(1),
    );
    canvas.drawRRect(building1, buildingPaint);
    canvas.drawRRect(building1, buildingOutlinePaint);

    // Building 2 (center-left)
    final building2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.3, size.height * 0.25, size.width * 0.18, size.height * 0.22),
      const Radius.circular(1),
    );
    canvas.drawRRect(building2, buildingPaint);
    canvas.drawRRect(building2, buildingOutlinePaint);

    // Building 3 (center-right)
    final building3 = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.52, size.height * 0.4, size.width * 0.2, size.height * 0.25),
      const Radius.circular(1),
    );
    canvas.drawRRect(building3, buildingPaint);
    canvas.drawRRect(building3, buildingOutlinePaint);

    // Building 4 (right)
    final building4 = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.75, size.height * 0.5, size.width * 0.2, size.height * 0.3),
      const Radius.circular(1),
    );
    canvas.drawRRect(building4, buildingPaint);
    canvas.drawRRect(building4, buildingOutlinePaint);

    // Draw roads (white/grey lines with grey outlines)
    final roadPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.2)
          : Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final roadOutlinePaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.08)
          : Colors.grey.withOpacity(0.25)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Main horizontal road (center)
    final roadY = size.height * 0.5;
    canvas.drawLine(
      Offset(0, roadY),
      Offset(size.width, roadY),
      roadOutlinePaint,
    );
    canvas.drawLine(
      Offset(0, roadY),
      Offset(size.width, roadY),
      roadPaint,
    );

    // Main vertical road (center)
    final roadX = size.width * 0.5;
    canvas.drawLine(
      Offset(roadX, 0),
      Offset(roadX, size.height),
      roadOutlinePaint,
    );
    canvas.drawLine(
      Offset(roadX, 0),
      Offset(roadX, size.height),
      roadPaint,
    );

    // Secondary roads (thinner, diagonal)
    final secondaryRoadPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.12)
          : Colors.grey.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Diagonal road (top-left to bottom-right)
    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.85, size.height * 0.75),
      secondaryRoadPaint,
    );

    // Horizontal secondary road (bottom)
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      secondaryRoadPaint,
    );

    // Draw water/canals (light blue lines)
    final waterPaint = Paint()
      ..color = isDark
          ? Colors.blue.withOpacity(0.15)
          : const Color(0xFFB8D4E8)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Water feature (left side)
    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.3),
      Offset(size.width * 0.1, size.height * 0.6),
      waterPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Apple Maps style pin painter (red teardrop)
class AppleMapsPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF3B30) // Apple Maps red pin color
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // Draw teardrop shape (pin)
    final path = Path();
    final centerX = size.width / 2;
    final pinRadius = size.width / 2 - 2;
    final pinBottom = size.height - 2;

    // Teardrop shape: circle on top, point at bottom
    path.addOval(Rect.fromCircle(
      center: Offset(centerX, pinRadius + 2),
      radius: pinRadius,
    ));

    // Point at bottom
    path.lineTo(centerX, pinBottom);
    path.close();

    // Draw shadow first
    canvas.save();
    canvas.translate(1, 1);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Draw pin
    canvas.drawPath(path, paint);

    // White dot in center
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(centerX, pinRadius + 2),
      pinRadius * 0.35,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

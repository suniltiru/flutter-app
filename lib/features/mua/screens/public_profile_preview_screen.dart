import 'package:flutter/material.dart';
import 'dart:io';
import 'mua_profile_screen.dart';

// Public Profile Preview Screen - Shows what clients see (exact same as MuaProfileScreen)
class PublicProfilePreviewScreen extends StatelessWidget {
  final String businessName;
  final String businessDescription;
  final File? profileImageFile;
  final String? profileImagePath;
  final String yearsOfExperience;
  final String specialization;
  final String address;
  final String phone;
  final String email;
  final String instagram;
  final Map<String, Map<String, String>> businessHours;
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> portfolioItems;
  final List<String> specializations;

  const PublicProfilePreviewScreen({
    super.key,
    required this.businessName,
    required this.businessDescription,
    this.profileImageFile,
    this.profileImagePath,
    required this.yearsOfExperience,
    required this.specialization,
    required this.address,
    required this.phone,
    required this.email,
    required this.instagram,
    required this.businessHours,
    required this.services,
    required this.portfolioItems,
    required this.specializations,
  });

  Map<String, dynamic> _buildMuaData() {
    // Convert business data to MuaProfileScreen format
    final portfolio = portfolioItems.map((item) {
      final imagePath = item['imagePath'] ?? '';
      return imagePath.startsWith('http')
          ? imagePath
          : 'assets/images/placeholders/${imagePath.split('/').last}';
    }).toList();

    return {
      'id': 'preview',
      'full_name': businessName,
      'profileImage': profileImagePath,
      'shortBio': businessDescription,
      'location': address,
      'experience': '$yearsOfExperience years',
      'rating': 4.9,
      'review_count': 280,
      'portfolio': portfolio.isNotEmpty
          ? portfolio
          : ['assets/images/placeholders/placeholder1.jpg'],
      'specialties': specializations,
      'phoneNumber': phone,
      'email': email,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Use the exact same screen as clients see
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
          'Public Profile Preview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: MuaProfileScreen(
        muaData: _buildMuaData(),
        hideBackButton: true, // Hide back button since we have one in AppBar
      ),
    );
  }
}

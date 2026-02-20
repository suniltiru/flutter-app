import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+31'; // Default to Netherlands
  File? _selectedImage;
  String? _profileImageUrl;
  final ImagePicker _picker = ImagePicker();

  // Track original values to detect changes
  String _originalName = '';
  String _originalEmail = '';
  String _originalPhone = '';
  String _originalCountryCode = '+31';
  String? _originalProfileImageUrl;

  final List<Map<String, String>> _countryCodes = [
    {'code': '+31', 'country': 'Netherlands', 'flag': '🇳🇱'},
    {'code': '+32', 'country': 'Belgium', 'flag': '🇧🇪'},
    {'code': '+49', 'country': 'Germany', 'flag': '🇩🇪'},
    {'code': '+33', 'country': 'France', 'flag': '🇫🇷'},
    {'code': '+44', 'country': 'United Kingdom', 'flag': '🇬🇧'},
    {'code': '+1', 'country': 'United States', 'flag': '🇺🇸'},
    {'code': '+34', 'country': 'Spain', 'flag': '🇪🇸'},
    {'code': '+39', 'country': 'Italy', 'flag': '🇮🇹'},
    {'code': '+41', 'country': 'Switzerland', 'flag': '🇨🇭'},
    {'code': '+45', 'country': 'Denmark', 'flag': '🇩🇰'},
    {'code': '+46', 'country': 'Sweden', 'flag': '🇸🇪'},
    {'code': '+47', 'country': 'Norway', 'flag': '🇳🇴'},
    {'code': '+358', 'country': 'Finland', 'flag': '🇫🇮'},
    {'code': '+90', 'country': 'Turkey', 'flag': '🇹🇷'},
    {'code': '+212', 'country': 'Morocco', 'flag': '🇲🇦'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = authProvider.userName;
    _emailController.text = authProvider.userEmail;

    // Store original values
    _originalName = authProvider.userName;
    _originalEmail = authProvider.userEmail;

    // Load additional data using AuthProvider getters
    final phone = authProvider.phone;
    if (phone.isNotEmpty) {
      // Check if phone starts with a country code
      for (final country in _countryCodes) {
        if (phone.startsWith(country['code']!)) {
          _selectedCountryCode = country['code']!;
          _phoneController.text = phone.substring(country['code']!.length);
          break;
        }
      }
      // If no country code found, use as is
      if (!phone.startsWith('+')) {
        _phoneController.text = phone;
      }
    }

    // Load profile image URL
    _profileImageUrl = authProvider.profileImageUrl;

    // Store all original values after loading
    _originalPhone = _phoneController.text;
    _originalCountryCode = _selectedCountryCode;
    _originalProfileImageUrl = _profileImageUrl;
  }

  // Check if there are unsaved changes
  bool _hasUnsavedChanges() {
    final hasChanges = _nameController.text != _originalName ||
        _emailController.text != _originalEmail ||
        _phoneController.text != _originalPhone ||
        _selectedCountryCode != _originalCountryCode ||
        _selectedImage != null ||
        _profileImageUrl != _originalProfileImageUrl;

    return hasChanges;
  }

  // Show unsaved changes dialog
  Future<bool> _showUnsavedChangesDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;

            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              title: Text(
                'Unsaved Changes',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A202C),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                'You have unsaved changes. Do you want to save them before leaving?',
                style: TextStyle(
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false); // Don't save
                  },
                  child: Text(
                    'Discard',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(true); // Save
                  },
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: const Color(0xFFF15E66),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Widget _buildPhoneField(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phone Number',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(12),
              color: isDark ? Colors.grey[800] : Colors.grey[50],
            ),
            child: Row(
              children: [
                // Country code dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                      ),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCountryCode,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        size: 20,
                      ),
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1A202C),
                        fontSize: 15,
                      ),
                      dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                      items: _countryCodes.map((country) {
                        return DropdownMenuItem<String>(
                          value: country['code'],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(country['flag']!,
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              Text(country['code']!),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedCountryCode = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ),
                // Phone number input
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1A202C),
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: '123456789',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final hasChanges = _hasUnsavedChanges();

        if (hasChanges) {
          final shouldSave = await _showUnsavedChangesDialog();
          if (shouldSave) {
            _saveProfile();
          } else {
            Navigator.of(context).pop();
          }
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          elevation: 0,
          centerTitle: false,
          title: Text(
            'Edit Profile',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: isDark ? Colors.white : const Color(0xFF1A202C)),
            onPressed: () async {
              final hasChanges = _hasUnsavedChanges();

              if (hasChanges) {
                final shouldSave = await _showUnsavedChangesDialog();
                if (shouldSave) {
                  _saveProfile();
                } else {
                  Navigator.of(context).pop();
                }
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Personal Information', isDark),
                _buildPersonalInfoSection(isDark),
                const SizedBox(height: 30),
                _buildSectionHeader('Contact Information', isDark),
                _buildContactInfoSection(isDark),
                const SizedBox(height: 40),
                _buildSaveButton(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : const Color(0xFF1A202C),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          // Profile Photo Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFFF15E66), width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : _profileImageUrl != null &&
                                _profileImageUrl!.isNotEmpty
                            ? NetworkImage(_profileImageUrl!)
                            : null,
                    child: _selectedImage == null &&
                            (_profileImageUrl == null ||
                                _profileImageUrl!.isEmpty)
                        ? const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile Photo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to change photo',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _changeProfilePhoto,
                  icon: Icon(
                    Icons.camera_alt,
                    color: const Color(0xFFF15E66),
                  ),
                ),
              ],
            ),
          ),
          _buildDivider(isDark),
          _buildTextField('Full Name', _nameController,
              isRequired: true, isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildTextField('Email Address', _emailController,
              isRequired: true, isEmail: true, isDark: isDark),
          _buildDivider(isDark),
          _buildPhoneField(isDark),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isRequired = false,
    bool isEmail = false,
    bool isPhone = false,
    bool isDark = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextFormField(
        controller: controller,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A202C),
          fontSize: 16,
        ),
        decoration: InputDecoration(
          labelText: label + (isRequired ? ' *' : ''),
          labelStyle: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            fontSize: 14,
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0),
              width: 1,
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: const Color(0xFFF15E66),
              width: 2,
            ),
          ),
          border: UnderlineInputBorder(
            borderSide: BorderSide(
              color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0),
              width: 1,
            ),
          ),
          contentPadding: const EdgeInsets.only(bottom: 8),
          hintStyle: TextStyle(
            color: isDark ? Colors.grey[500] : Colors.grey[400],
          ),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'This field is required';
          }
          if (isEmail && value != null && value.isNotEmpty) {
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
          }
          if (isPhone && value != null && value.isNotEmpty) {
            if (!RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(value)) {
              return 'Please enter a valid phone number';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _buildActionTile(
      String title, IconData icon, VoidCallback onTap, bool isDark) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(0xFFF15E66),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A202C),
          fontSize: 16,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: isDark ? Colors.grey[400] : Colors.grey[500],
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildSaveButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF15E66),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Save Changes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _changeProfilePhoto() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFFF15E66)),
              title: Text(
                'Take Photo',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A202C),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: Color(0xFFF15E66)),
              title: Text(
                'Choose from Gallery',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A202C),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  'Remove Photo',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                  });
                },
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Photo selected successfully!'),
            backgroundColor: const Color(0xFFF15E66),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting photo: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  void _showChangePasswordDialog(bool isDark) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          title: Text(
            'Change Password',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1A202C)),
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1A202C)),
                decoration: InputDecoration(
                  labelText: 'New Password',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1A202C)),
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  labelStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.grey[300] : const Color(0xFF666666),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (newPasswordController.text ==
                    confirmPasswordController.text) {
                  // Change password logic
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Password changed successfully!'),
                      backgroundColor: const Color(0xFFF15E66),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Passwords do not match!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text(
                'Change',
                style: TextStyle(
                  color: Color(0xFFF15E66),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF15E66)),
          ),
        ),
      );

      try {
        print('🔧 Starting profile save process...');

        // Save profile data
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Check if user is authenticated
        if (!authProvider.isLoggedIn) {
          throw Exception('No authenticated user found. Please log in again.');
        }

        print('👤 User authenticated: ${authProvider.userId}');

        // Combine phone number with country code
        final fullPhoneNumber = _phoneController.text.isNotEmpty
            ? '${_selectedCountryCode}${_phoneController.text}'
            : '';

        print('📞 Phone number: $fullPhoneNumber');

        // Profile image is stored locally
        String? profileImageUrl = _profileImageUrl;
        if (_selectedImage != null) {
          profileImageUrl = _selectedImage!.path;
        }

        print('💾 Updating user profile...');

        await authProvider.updateProfile(
          userName: _nameController.text,
          phone: fullPhoneNumber,
          profileImageUrl: profileImageUrl,
        );

        print('✅ Profile updated successfully!');

        // Close loading dialog
        Navigator.of(context).pop();

        // Reload user data to reflect changes
        _loadUserData();

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully!'),
            backgroundColor: const Color(0xFFF15E66),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        // Navigate back
        Navigator.of(context).pop();
      } catch (e) {
        print('❌ Profile save error: $e');

        // Close loading dialog
        Navigator.of(context).pop();

        // Show specific error message
        String errorMessage = 'Error updating profile';
        if (e.toString().contains('Network error')) {
          errorMessage = 'Network error: Please check your internet connection';
        } else if (e.toString().contains('Authentication error')) {
          errorMessage = 'Session expired: Please log in again';
        } else if (e.toString().contains('Permission denied')) {
          errorMessage = 'Permission denied: Unable to update profile';
        } else if (e.toString().contains('Email already in use')) {
          errorMessage =
              'Email already in use: Please choose a different email';
        } else if (e.toString().contains('Invalid data')) {
          errorMessage = 'Invalid data: Please check your input';
        } else {
          errorMessage = 'Failed to update profile: ${e.toString()}';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}

import 'package:flutter/material.dart';
import '../../core/services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  String _userName = '';
  String _userEmail = '';
  String _accountType = '';
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String _userId = '';

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get accountType => _accountType;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get userId => _userId;

  String _phone = '';
  String _address = '';
  String _houseNumber = '';
  String _city = '';
  String _postalCode = '';
  String _birthDate = '';
  String _gender = '';
  String _profileImageUrl = '';

  String get phone => _phone;
  String get address => _address;
  String get houseNumber => _houseNumber;
  String get city => _city;
  String get postalCode => _postalCode;
  String get birthDate => _birthDate;
  String get gender => _gender;
  String get profileImageUrl => _profileImageUrl;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _loadPersistentState();
  }

  Future<void> _loadPersistentState() async {
    final isLoggedIn = await StorageService.getBool('isLoggedIn') ?? false;
    if (isLoggedIn) {
      _isLoggedIn = true;
      _userName = await StorageService.getString('userName') ?? '';
      _userEmail = await StorageService.getString('userEmail') ?? '';
      _accountType = await StorageService.getString('accountType') ?? '';
      _userId = await StorageService.getString('userId') ?? '';
      _phone = await StorageService.getString('phone') ?? '';
      _address = await StorageService.getString('address') ?? '';
      _houseNumber = await StorageService.getString('houseNumber') ?? '';
      _city = await StorageService.getString('city') ?? '';
      _postalCode = await StorageService.getString('postalCode') ?? '';
      _birthDate = await StorageService.getString('birthDate') ?? '';
      _gender = await StorageService.getString('gender') ?? '';
      _profileImageUrl =
          await StorageService.getString('profileImageUrl') ?? '';
      notifyListeners();
    }
  }

  void _saveAuthState() {
    StorageService.setBool('isLoggedIn', _isLoggedIn);
    StorageService.setString('userName', _userName);
    StorageService.setString('userEmail', _userEmail);
    StorageService.setString('accountType', _accountType);
    StorageService.setString('userId', _userId);
    StorageService.setString('phone', _phone);
    StorageService.setString('address', _address);
    StorageService.setString('houseNumber', _houseNumber);
    StorageService.setString('city', _city);
    StorageService.setString('postalCode', _postalCode);
    StorageService.setString('birthDate', _birthDate);
    StorageService.setString('gender', _gender);
    StorageService.setString('profileImageUrl', _profileImageUrl);
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isLoggedIn = true;
    _userEmail = email;
    _userName = email.split('@')[0];
    _userId = DateTime.now().millisecondsSinceEpoch.toString();

    _saveAuthState();
    _isLoading = false;
    notifyListeners();

    return true;
  }

  Future<bool> signup(String email, String password, String username) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isLoggedIn = true;
    _userEmail = email;
    _userName = username;
    _userId = DateTime.now().millisecondsSinceEpoch.toString();
    _phone = ''; // Phone will be set during onboarding

    _saveAuthState();
    _isLoading = false;
    notifyListeners();

    return true;
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isLoggedIn = true;
    _userEmail = 'google.user@gmail.com';
    _userName = 'Google User';
    _userId = DateTime.now().millisecondsSinceEpoch.toString();

    _saveAuthState();
    _isLoading = false;
    notifyListeners();

    return true;
  }

  Future<bool> signInWithApple() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isLoggedIn = true;
    _userEmail = 'apple.user@icloud.com';
    _userName = 'Apple User';
    _userId = DateTime.now().millisecondsSinceEpoch.toString();

    _saveAuthState();
    _isLoading = false;
    notifyListeners();

    return true;
  }

  Future<void> updateUserType(String userType) async {
    _accountType = userType;
    _saveAuthState();
    notifyListeners();
  }

  Future<String?> getUserType() async {
    return _accountType.isNotEmpty ? _accountType : null;
  }

  Future<bool> hasCompletedOnboarding() async {
    final completed =
        await StorageService.getBool('onboardingCompleted') ?? false;
    return completed;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await StorageService.setBool('onboardingCompleted', completed);
  }

  Future<void> updateProfile({
    String? userName,
    String? phone,
    String? address,
    String? houseNumber,
    String? city,
    String? postalCode,
    String? birthDate,
    String? gender,
    String? profileImageUrl,
  }) async {
    if (userName != null) _userName = userName;
    if (phone != null) _phone = phone;
    if (address != null) _address = address;
    if (houseNumber != null) _houseNumber = houseNumber;
    if (city != null) _city = city;
    if (postalCode != null) _postalCode = postalCode;
    if (birthDate != null) _birthDate = birthDate;
    if (gender != null) _gender = gender;
    if (profileImageUrl != null) _profileImageUrl = profileImageUrl;

    _saveAuthState();
    notifyListeners();
  }

  Future<void> logout() async {
    _clearAuthState();
    notifyListeners();
  }

  void _clearAuthState() {
    _userName = '';
    _userEmail = '';
    _accountType = '';
    _isLoggedIn = false;
    _userId = '';
    _phone = '';
    _address = '';
    _houseNumber = '';
    _city = '';
    _postalCode = '';
    _birthDate = '';
    _gender = '';
    _profileImageUrl = '';

    StorageService.remove('isLoggedIn');
    StorageService.remove('userName');
    StorageService.remove('userEmail');
    StorageService.remove('accountType');
    StorageService.remove('userId');
    StorageService.remove('phone');
    StorageService.remove('address');
    StorageService.remove('houseNumber');
    StorageService.remove('city');
    StorageService.remove('postalCode');
    StorageService.remove('birthDate');
    StorageService.remove('gender');
    StorageService.remove('profileImageUrl');
    StorageService.remove('onboardingCompleted');
  }
}

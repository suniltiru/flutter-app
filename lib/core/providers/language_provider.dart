import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en', ''); // Default to English

  Locale get locale => _locale;

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguageCode = prefs.getString('language_code');

    if (savedLanguageCode != null) {
      // Use saved language if available
      _locale = Locale(savedLanguageCode, '');
    } else {
      // Use system language if no saved preference
      final systemLocale = ui.PlatformDispatcher.instance.locale;
      final systemLanguageCode = systemLocale.languageCode;

      // Check if system language is supported
      if (systemLanguageCode == 'nl' ||
          systemLanguageCode == 'en' ||
          systemLanguageCode == 'de' ||
          systemLanguageCode == 'fr' ||
          systemLanguageCode == 'es') {
        _locale = Locale(systemLanguageCode, '');
      } else {
        // Default to English if system language not supported
        _locale = const Locale('en', '');
      }
    }
    notifyListeners();
  }

  Future<void> setLanguage(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
    notifyListeners();
  }

  String get currentLanguageName {
    switch (_locale.languageCode) {
      case 'en':
        return 'English';
      case 'nl':
        return 'Nederlands';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      case 'es':
        return 'Español';
      default:
        return 'English';
    }
  }
}

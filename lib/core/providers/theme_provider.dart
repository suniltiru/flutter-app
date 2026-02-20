import 'package:flutter/material.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/logger_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider() {
    _loadThemeSettings();
  }

  ThemeMode get themeMode => _themeMode;

  // Check if dark mode is currently active
  // This works correctly with ThemeMode.system, ThemeMode.light, and ThemeMode.dark
  // ALWAYS use this method instead of checking themeMode == ThemeMode.dark
  bool isDarkMode(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark;
  }

  // Load theme settings from storage
  void _loadThemeSettings() async {
    try {
      final themeString = await StorageService.getString('theme_mode');
      if (themeString != null) {
        _themeMode = switch (themeString) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        notifyListeners();
        LoggerService.info('Theme settings loaded from storage',
            tag: 'ThemeProvider');
      }
    } catch (e) {
      LoggerService.error('Error loading theme settings',
          error: e, tag: 'ThemeProvider');
    }
  }

  // Save theme settings to storage
  void _saveThemeSettings() {
    try {
      final themeString = switch (_themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        _ => 'system',
      };

      StorageService.setString('theme_mode', themeString);

      LoggerService.info('Theme settings saved to storage',
          tag: 'ThemeProvider');
    } catch (e) {
      LoggerService.error('Error saving theme settings',
          error: e, tag: 'ThemeProvider');
    }
  }

  // Set theme mode and save to storage
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _saveThemeSettings();
    notifyListeners();
  }

  // Toggle between light and dark theme
  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _saveThemeSettings();
    notifyListeners();
  }
}

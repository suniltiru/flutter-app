import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';

/// Utility class for UI-related helpers
class UiUtils {
  /// Get SystemUiOverlayStyle for both iOS and Android
  /// Ensures proper dark mode support on both platforms
  static SystemUiOverlayStyle getSystemUiOverlayStyle(bool isDark) {
    if (Platform.isAndroid) {
      // Android: Set both status bar and navigation bar
      return SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        // Android navigation bar (bottom)
        systemNavigationBarColor: isDark ? const Color(0xFF121212) : Colors.white,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      );
    } else {
      // iOS: Only status bar (no navigation bar)
      return SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      );
    }
  }
}


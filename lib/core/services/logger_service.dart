import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

class LoggerService {
  static bool get _isDebugMode => kDebugMode;
  
  static void debug(String message, {String? tag}) {
    if (_isDebugMode) {
      developer.log(
        message,
        name: tag ?? 'DEBUG',
        level: 500, // Debug level
      );
    }
  }
  
  static void info(String message, {String? tag}) {
    developer.log(
      message,
      name: tag ?? 'INFO',
      level: 800, // Info level
    );
  }
  
  static void warning(String message, {String? tag}) {
    developer.log(
      message,
      name: tag ?? 'WARNING',
      level: 900, // Warning level
    );
  }
  
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    developer.log(
      message,
      name: tag ?? 'ERROR',
      level: 1000, // Error level
      error: error,
      stackTrace: stackTrace,
    );
  }
  
  // For production builds, this will be a no-op
  static void productionLog(String message) {
    // In production, you might want to send logs to a service like Crashlytics
    // For now, we'll just use developer.log which is safe for production
    developer.log(message, name: 'PRODUCTION');
  }
}

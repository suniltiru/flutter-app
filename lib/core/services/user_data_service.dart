import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'logger_service.dart';

class UserDataService {
  static const String _userPreferencesKey = 'user_preferences';
  static const String _favoritesKey = 'user_favorites';
  static const String _searchHistoryKey = 'search_history';
  static const String _bookingHistoryKey = 'booking_history';
  static const String _chatHistoryKey = 'chat_history';
  static const String _notificationSettingsKey = 'notification_settings';
  static const String _appUsageStatsKey = 'app_usage_stats';
  
  static SharedPreferences? _prefs;
  
  // Initialize the service
  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      LoggerService.info('UserDataService initialized successfully', tag: 'UserDataService');
    } catch (e) {
      LoggerService.error('Failed to initialize UserDataService', error: e, tag: 'UserDataService');
    }
  }
  
  // User Preferences Management
  static Future<void> saveUserPreferences(Map<String, dynamic> preferences) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_userPreferencesKey, jsonEncode(preferences));
        LoggerService.info('User preferences saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save user preferences', error: e, tag: 'UserDataService');
    }
  }
  
  static Map<String, dynamic>? getUserPreferences() {
    try {
      if (_prefs != null) {
        final preferencesString = _prefs!.getString(_userPreferencesKey);
        if (preferencesString != null) {
          return jsonDecode(preferencesString) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get user preferences', error: e, tag: 'UserDataService');
    }
    return null;
  }
  
  // Favorites Management
  static Future<void> saveFavorites(List<Map<String, dynamic>> favorites) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_favoritesKey, jsonEncode(favorites));
        LoggerService.info('Favorites saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save favorites', error: e, tag: 'UserDataService');
    }
  }
  
  static List<Map<String, dynamic>> getFavorites() {
    try {
      if (_prefs != null) {
        final favoritesString = _prefs!.getString(_favoritesKey);
        if (favoritesString != null) {
          final List<dynamic> favoritesList = jsonDecode(favoritesString);
          return favoritesList.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get favorites', error: e, tag: 'UserDataService');
    }
    return [];
  }
  
  // Search History Management
  static Future<void> saveSearchHistory(List<String> searchHistory) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_searchHistoryKey, jsonEncode(searchHistory));
        LoggerService.info('Search history saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save search history', error: e, tag: 'UserDataService');
    }
  }
  
  static List<String> getSearchHistory() {
    try {
      if (_prefs != null) {
        final historyString = _prefs!.getString(_searchHistoryKey);
        if (historyString != null) {
          final List<dynamic> historyList = jsonDecode(historyString);
          return historyList.cast<String>();
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get search history', error: e, tag: 'UserDataService');
    }
    return [];
  }
  
  // Add search term to history
  static Future<void> addSearchTerm(String term) async {
    try {
      final history = getSearchHistory();
      history.remove(term); // Remove if already exists
      history.insert(0, term); // Add to beginning
      
      // Keep only last 20 searches
      if (history.length > 20) {
        history.removeRange(20, history.length);
      }
      
      await saveSearchHistory(history);
    } catch (e) {
      LoggerService.error('Failed to add search term', error: e, tag: 'UserDataService');
    }
  }
  
  // Booking History Management
  static Future<void> saveBookingHistory(List<Map<String, dynamic>> bookings) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_bookingHistoryKey, jsonEncode(bookings));
        LoggerService.info('Booking history saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save booking history', error: e, tag: 'UserDataService');
    }
  }
  
  static List<Map<String, dynamic>> getBookingHistory() {
    try {
      if (_prefs != null) {
        final bookingsString = _prefs!.getString(_bookingHistoryKey);
        if (bookingsString != null) {
          final List<dynamic> bookingsList = jsonDecode(bookingsString);
          return bookingsList.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get booking history', error: e, tag: 'UserDataService');
    }
    return [];
  }
  
  // Chat History Management
  static Future<void> saveChatHistory(List<Map<String, dynamic>> chats) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_chatHistoryKey, jsonEncode(chats));
        LoggerService.info('Chat history saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save chat history', error: e, tag: 'UserDataService');
    }
  }
  
  static List<Map<String, dynamic>> getChatHistory() {
    try {
      if (_prefs != null) {
        final chatsString = _prefs!.getString(_chatHistoryKey);
        if (chatsString != null) {
          final List<dynamic> chatsList = jsonDecode(chatsString);
          return chatsList.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get chat history', error: e, tag: 'UserDataService');
    }
    return [];
  }
  
  // Notification Settings Management
  static Future<void> saveNotificationSettings(Map<String, dynamic> settings) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_notificationSettingsKey, jsonEncode(settings));
        LoggerService.info('Notification settings saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save notification settings', error: e, tag: 'UserDataService');
    }
  }
  
  static Map<String, dynamic> getNotificationSettings() {
    try {
      if (_prefs != null) {
        final settingsString = _prefs!.getString(_notificationSettingsKey);
        if (settingsString != null) {
          return jsonDecode(settingsString) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get notification settings', error: e, tag: 'UserDataService');
    }
    return {
      'push_notifications': true,
      'email_notifications': true,
      'booking_reminders': true,
      'chat_notifications': true,
      'marketing_notifications': false,
    };
  }
  
  // App Usage Stats Management
  static Future<void> saveAppUsageStats(Map<String, dynamic> stats) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(_appUsageStatsKey, jsonEncode(stats));
        LoggerService.info('App usage stats saved successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to save app usage stats', error: e, tag: 'UserDataService');
    }
  }
  
  static Map<String, dynamic> getAppUsageStats() {
    try {
      if (_prefs != null) {
        final statsString = _prefs!.getString(_appUsageStatsKey);
        if (statsString != null) {
          return jsonDecode(statsString) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      LoggerService.error('Failed to get app usage stats', error: e, tag: 'UserDataService');
    }
    return {
      'total_sessions': 0,
      'total_time_spent': 0,
      'last_session_date': null,
      'favorite_features': [],
      'most_used_filters': [],
    };
  }
  
  // Update usage stats
  static Future<void> updateUsageStats({
    int? sessionDuration,
    String? featureUsed,
    String? filterUsed,
  }) async {
    try {
      final stats = getAppUsageStats();
      
      if (sessionDuration != null) {
        stats['total_sessions'] = (stats['total_sessions'] as int) + 1;
        stats['total_time_spent'] = (stats['total_time_spent'] as int) + sessionDuration;
        stats['last_session_date'] = DateTime.now().toIso8601String();
      }
      
      if (featureUsed != null) {
        final favoriteFeatures = List<String>.from(stats['favorite_features'] ?? []);
        favoriteFeatures.remove(featureUsed);
        favoriteFeatures.insert(0, featureUsed);
        if (favoriteFeatures.length > 10) {
          favoriteFeatures.removeRange(10, favoriteFeatures.length);
        }
        stats['favorite_features'] = favoriteFeatures;
      }
      
      if (filterUsed != null) {
        final mostUsedFilters = List<String>.from(stats['most_used_filters'] ?? []);
        mostUsedFilters.remove(filterUsed);
        mostUsedFilters.insert(0, filterUsed);
        if (mostUsedFilters.length > 5) {
          mostUsedFilters.removeRange(5, mostUsedFilters.length);
        }
        stats['most_used_filters'] = mostUsedFilters;
      }
      
      await saveAppUsageStats(stats);
    } catch (e) {
      LoggerService.error('Failed to update usage stats', error: e, tag: 'UserDataService');
    }
  }
  
  // Clear all user data (for logout)
  static Future<void> clearAllUserData() async {
    try {
      if (_prefs != null) {
        await _prefs!.remove(_userPreferencesKey);
        await _prefs!.remove(_favoritesKey);
        await _prefs!.remove(_searchHistoryKey);
        await _prefs!.remove(_bookingHistoryKey);
        await _prefs!.remove(_chatHistoryKey);
        await _prefs!.remove(_notificationSettingsKey);
        // Keep app usage stats for analytics
        LoggerService.info('All user data cleared successfully', tag: 'UserDataService');
      }
    } catch (e) {
      LoggerService.error('Failed to clear user data', error: e, tag: 'UserDataService');
    }
  }
  
  // Get all user data summary
  static Map<String, dynamic> getUserDataSummary() {
    return {
      'preferences': getUserPreferences(),
      'favorites_count': getFavorites().length,
      'search_history_count': getSearchHistory().length,
      'booking_history_count': getBookingHistory().length,
      'chat_history_count': getChatHistory().length,
      'notification_settings': getNotificationSettings(),
      'usage_stats': getAppUsageStats(),
    };
  }
}






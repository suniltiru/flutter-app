class DateFormatter {
  /// Format DateTime to DD-MM-YYYY string
  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day-$month-$year';
  }

  /// Parse DD-MM-YYYY string to DateTime
  static DateTime? parseDate(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length == 3) {
        // Check if it's ISO format (YYYY-MM-DD) or DD-MM-YYYY
        final firstPart = int.tryParse(parts[0]);
        final thirdPart = int.tryParse(parts[2]);
        
        if (firstPart != null && thirdPart != null) {
          // If first part is > 31, it's likely YYYY-MM-DD (ISO format)
          if (firstPart > 31) {
            // ISO format: YYYY-MM-DD
            final year = firstPart;
            final month = int.parse(parts[1]);
            final day = thirdPart;
            return DateTime(year, month, day);
          } else {
            // DD-MM-YYYY format
            final day = firstPart;
            final month = int.parse(parts[1]);
            final year = thirdPart;
            return DateTime(year, month, day);
          }
        }
      }
    } catch (e) {
      // If parsing fails, try ISO format as fallback
      try {
        return DateTime.parse(dateString);
      } catch (e2) {
        return null;
      }
    }
    return null;
  }

  /// Format timezone: remove UTC part, keep only timezone name
  static String formatTimezone(String? timezone) {
    if (timezone == null || timezone.isEmpty) {
      return 'CET';
    }
    // Remove (UTC+1) or similar parts, keep only the timezone name
    if (timezone.contains('(')) {
      return timezone.split('(')[0].trim();
    }
    return timezone.trim();
  }
}


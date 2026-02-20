import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/notification_provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // Basic notification settings
  bool _pushNotifications = true;
  bool _emailNotifications = true;

  // Notification types
  bool _bookingUpdates = true;
  bool _chatMessages = true;
  bool _reviewNotifications = true;
  bool _promotionNotifications = true;
  bool _systemUpdates = true;

  // Timing settings
  bool _quietHoursEnabled = false;
  TimeOfDay _quietStartTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEndTime = const TimeOfDay(hour: 8, minute: 0);
  bool _weekendMode = false;
  String _frequency = 'Direct';

  // Filtering settings
  String _priorityLevel = 'All';
  bool _groupNotifications = true;
  String _sortOrder = 'Newest First';

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        elevation: 0,
        title: Text(
          'Notification Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1A202C),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? Colors.white : const Color(0xFF1A202C)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _resetToDefaults();
            },
            child: Text(
              'Reset',
              style: TextStyle(
                color: isDark ? Colors.grey[300] : const Color(0xFF666666),
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Basic Settings', isDark),
            _buildBasicSettings(isDark),
            const SizedBox(height: 30),
            _buildSectionHeader('Notification Types', isDark),
            _buildNotificationTypes(isDark),
            const SizedBox(height: 40),
            _buildSaveButton(isDark),
          ],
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

  Widget _buildBasicSettings(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildSwitchTile('Push Notifications', _pushNotifications, (value) {
            setState(() => _pushNotifications = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('Email Notifications', _emailNotifications, (value) {
            setState(() => _emailNotifications = value);
          }, isDark),
        ],
      ),
    );
  }

  Widget _buildNotificationTypes(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildSwitchTile('Booking Updates', _bookingUpdates, (value) {
            setState(() => _bookingUpdates = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('Chat Messages', _chatMessages, (value) {
            setState(() => _chatMessages = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('Review Notifications', _reviewNotifications,
              (value) {
            setState(() => _reviewNotifications = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('Promotion Notifications', _promotionNotifications,
              (value) {
            setState(() => _promotionNotifications = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('System Updates', _systemUpdates, (value) {
            setState(() => _systemUpdates = value);
          }, isDark),
        ],
      ),
    );
  }

  Widget _buildTimingSettings(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildSwitchTile('Quiet Hours', _quietHoursEnabled, (value) {
            setState(() => _quietHoursEnabled = value);
          }, isDark),
          if (_quietHoursEnabled) ...[
            _buildDivider(isDark),
            _buildTimeTile('Start Time', _quietStartTime, (time) {
              setState(() => _quietStartTime = time);
            }, isDark),
            _buildDivider(isDark),
            _buildTimeTile('End Time', _quietEndTime, (time) {
              setState(() => _quietEndTime = time);
            }, isDark),
          ],
          _buildDivider(isDark),
          _buildSwitchTile('Weekend Mode', _weekendMode, (value) {
            setState(() => _weekendMode = value);
          }, isDark),
          _buildDivider(isDark),
          _buildDropdownTile('Frequency', _frequency,
              ['Direct', 'Daily Summary', 'Weekly Summary'], (value) {
            setState(() => _frequency = value);
          }, isDark),
        ],
      ),
    );
  }

  Widget _buildFilteringSettings(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildDropdownTile('Priority Level', _priorityLevel,
              ['All', 'High Only', 'Medium & High'], (value) {
            setState(() => _priorityLevel = value);
          }, isDark),
          _buildDivider(isDark),
          _buildSwitchTile('Group Notifications', _groupNotifications, (value) {
            setState(() => _groupNotifications = value);
          }, isDark),
          _buildDivider(isDark),
          _buildDropdownTile('Sort Order', _sortOrder,
              ['Newest First', 'Oldest First', 'Priority'], (value) {
            setState(() => _sortOrder = value);
          }, isDark),
        ],
      ),
    );
  }

  Widget _buildManagementActions(
      bool isDark, NotificationProvider notificationProvider) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? const Color(0xFF4D4D4D) : const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          _buildActionTile(
            'Mark All as Read',
            Icons.mark_email_read,
            () async {
              await notificationProvider.markAllAsRead();
              _showSnackBar('All notifications marked as read', isDark);
            },
            isDark,
          ),
          _buildDivider(isDark),
          _buildActionTile(
            'Clear All Notifications',
            Icons.clear_all,
            () {
              _showClearAllDialog(isDark, notificationProvider);
            },
            isDark,
          ),
          _buildDivider(isDark),
          _buildActionTile(
            'Export Notifications',
            Icons.download,
            () {
              _showSnackBar('Export feature coming soon!', isDark);
            },
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, bool value, Function(bool) onChanged, bool isDark) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A202C),
          fontSize: 16,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFFF15E66),
      inactiveThumbColor: isDark ? Colors.grey[600] : Colors.grey[400],
      inactiveTrackColor: isDark ? Colors.grey[700] : Colors.grey[300],
    );
  }

  Widget _buildTimeTile(String title, TimeOfDay time,
      Function(TimeOfDay) onChanged, bool isDark) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A202C),
          fontSize: 16,
        ),
      ),
      trailing: Text(
        time.format(context),
        style: TextStyle(
          color: isDark ? Colors.grey[300] : const Color(0xFF666666),
          fontSize: 16,
        ),
      ),
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: time,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: const Color(0xFFF15E66),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
    );
  }

  Widget _buildDropdownTile(String title, String value, List<String> options,
      Function(String) onChanged, bool isDark) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A202C),
          fontSize: 16,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        items: options.map<DropdownMenuItem<String>>((String option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(
              option,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1A202C),
              ),
            ),
          );
        }).toList(),
        underline: Container(),
        dropdownColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        icon: Icon(
          Icons.arrow_drop_down,
          color: isDark ? Colors.grey[300] : const Color(0xFF666666),
        ),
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
        color: isDark ? Colors.grey[400] : const Color(0xFF999999),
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
        onPressed: () {
          _saveSettings();
          _showSnackBar('Settings saved successfully!', isDark);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF15E66),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Save Settings',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message, bool isDark) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isDark ? const Color(0xFF2D2D2D) : const Color(0xFF1A202C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showClearAllDialog(
      bool isDark, NotificationProvider notificationProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          title: Text(
            'Clear All Notifications',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1A202C),
            ),
          ),
          content: Text(
            'Are you sure you want to clear all notifications? This action cannot be undone.',
            style: TextStyle(
              color: isDark ? Colors.grey[300] : const Color(0xFF666666),
            ),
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
                notificationProvider.clearNotifications();
                Navigator.of(context).pop();
                _showSnackBar('All notifications cleared', isDark);
              },
              child: const Text(
                'Clear All',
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

  void _saveSettings() {
    // Here you would save the settings to SharedPreferences or your backend
    // For now, we'll just show a success message
    print('Settings saved:');
    print('Push: $_pushNotifications');
    print('Email: $_emailNotifications');
    print('Booking Updates: $_bookingUpdates');
    print('Chat Messages: $_chatMessages');
    print('Review Notifications: $_reviewNotifications');
    print('Promotion Notifications: $_promotionNotifications');
    print('System Updates: $_systemUpdates');
    print('Quiet Hours: $_quietHoursEnabled');
    print('Weekend Mode: $_weekendMode');
    print('Frequency: $_frequency');
    print('Priority Level: $_priorityLevel');
    print('Group Notifications: $_groupNotifications');
    print('Sort Order: $_sortOrder');
  }

  void _resetToDefaults() {
    setState(() {
      _pushNotifications = true;
      _emailNotifications = true;
      _bookingUpdates = true;
      _chatMessages = true;
      _reviewNotifications = true;
      _promotionNotifications = true;
      _systemUpdates = true;
      _quietHoursEnabled = false;
      _quietStartTime = const TimeOfDay(hour: 22, minute: 0);
      _quietEndTime = const TimeOfDay(hour: 8, minute: 0);
      _weekendMode = false;
      _frequency = 'Direct';
      _priorityLevel = 'All';
      _groupNotifications = true;
      _sortOrder = 'Newest First';
    });
  }
}

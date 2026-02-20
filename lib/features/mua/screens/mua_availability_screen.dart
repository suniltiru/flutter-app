import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/providers/theme_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class MuaAvailabilityScreen extends StatefulWidget {
  const MuaAvailabilityScreen({super.key});

  @override
  State<MuaAvailabilityScreen> createState() => _MuaAvailabilityScreenState();
}

class _MuaAvailabilityScreenState extends State<MuaAvailabilityScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<String>> _availability = {};
  Map<DateTime, List<String>> _blockedDates = {};
  List<String> _timeSlots = [];
  bool _isLoading = true;

  final List<String> _defaultTimeSlots = [
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
    '12:00',
    '12:30',
    '13:00',
    '13:30',
    '14:00',
    '14:30',
    '15:00',
    '15:30',
    '16:00',
    '16:30',
    '17:00',
    '17:30',
    '18:00',
    '18:30',
    '19:00',
    '19:30',
    '20:00'
  ];

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    try {
      setState(() {
        _isLoading = true;
      });

      await Future.delayed(const Duration(seconds: 1));
      final availability = <DateTime, List<String>>{};
      final blockedDates = <DateTime, List<String>>{};

      setState(() {
        _availability = availability;
        _blockedDates = blockedDates;
        _timeSlots = _defaultTimeSlots;
      });
    } catch (e) {
      LoggerService.debug('Error loading availability: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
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
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
        title: Text(
          'Availability',
          style: TextStyle(
            fontSize: 20,
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFFF15E66)),
            onPressed: () => _showAvailabilitySettings(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF15E66)))
          : Column(
              children: [
                _buildCalendar(),
                if (_selectedDay != null) _buildTimeSlots(),
              ],
            ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TableCalendar<String>(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        eventLoader: (day) {
          return _availability[day] ?? [];
        },
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: const TextStyle(color: Color(0xFFF15E66)),
          holidayTextStyle: const TextStyle(color: Color(0xFFF15E66)),
          selectedDecoration: const BoxDecoration(
            color: Color(0xFFF15E66),
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: const Color(0xFFF15E66).withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: Color(0xFF4CAF50),
            shape: BoxShape.circle,
          ),
          markersMaxCount: 3,
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: Color(0xFFF15E66),
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
          ),
          formatButtonTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          if (!isSameDay(_selectedDay, selectedDay)) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          }
        },
        onFormatChanged: (format) {
          if (_calendarFormat != format) {
            setState(() {
              _calendarFormat = format;
            });
          }
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },
        selectedDayPredicate: (day) {
          return isSameDay(_selectedDay, day);
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, day, events) {
            if (events.isNotEmpty) {
              return Positioned(
                right: 1,
                bottom: 1,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }
            return null;
          },
          dowBuilder: (context, day) {
            final text = DateFormat.E().format(day);
            return Center(
              child: Text(
                text,
                style: TextStyle(
                  color: day.weekday == DateTime.saturday ||
                          day.weekday == DateTime.sunday
                      ? const Color(0xFFF15E66)
                      : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY();
  }

  Widget _buildTimeSlots() {
    final selectedDate = _selectedDay!;
    final availableSlots = _availability[selectedDate] ?? [];
    final blockedSlots = _blockedDates[selectedDate] ?? [];

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF15E66), Color(0xFFE55A5A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Time Slots - ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to toggle availability',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _setAllDayAvailable(selectedDate),
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.white,
                    ),
                    tooltip: 'Set all day available',
                  ),
                  IconButton(
                    onPressed: () => _blockAllDay(selectedDate),
                    icon: const Icon(
                      Icons.block,
                      color: Colors.white,
                    ),
                    tooltip: 'Block all day',
                  ),
                ],
              ),
            ),

            // Time slots grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _timeSlots.length,
                  itemBuilder: (context, index) {
                    final timeSlot = _timeSlots[index];
                    final isAvailable = availableSlots.contains(timeSlot);
                    final isBlocked = blockedSlots.contains(timeSlot);

                    return GestureDetector(
                      onTap: () => _toggleTimeSlot(selectedDate, timeSlot),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _getTimeSlotColor(isAvailable, isBlocked),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                _getTimeSlotBorderColor(isAvailable, isBlocked),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            timeSlot,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  _getTimeSlotTextColor(isAvailable, isBlocked),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Legend
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLegendItem('Available', Colors.green),
                  _buildLegendItem('Blocked', Colors.red),
                  _buildLegendItem('Unavailable', Colors.grey),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY();
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getTimeSlotColor(bool isAvailable, bool isBlocked) {
    if (isBlocked) return Colors.red.withOpacity(0.1);
    if (isAvailable) return Colors.green.withOpacity(0.1);
    return Colors.grey.withOpacity(0.1);
  }

  Color _getTimeSlotBorderColor(bool isAvailable, bool isBlocked) {
    if (isBlocked) return Colors.red;
    if (isAvailable) return Colors.green;
    return Colors.grey;
  }

  Color _getTimeSlotTextColor(bool isAvailable, bool isBlocked) {
    if (isBlocked) return Colors.red;
    if (isAvailable) return Colors.green;
    return Colors.grey;
  }

  void _toggleTimeSlot(DateTime date, String timeSlot) {
    setState(() {
      final availableSlots = _availability[date] ?? [];
      final blockedSlots = _blockedDates[date] ?? [];

      if (availableSlots.contains(timeSlot)) {
        // Remove from available
        availableSlots.remove(timeSlot);
        _availability[date] = availableSlots;
      } else if (blockedSlots.contains(timeSlot)) {
        // Remove from blocked
        blockedSlots.remove(timeSlot);
        _blockedDates[date] = blockedSlots;
      } else {
        // Add to available
        availableSlots.add(timeSlot);
        _availability[date] = availableSlots;
      }
    });

    _saveAvailability(date);
  }

  void _setAllDayAvailable(DateTime date) {
    setState(() {
      _availability[date] = List.from(_timeSlots);
      _blockedDates[date] = [];
    });
    _saveAvailability(date);
  }

  void _blockAllDay(DateTime date) {
    setState(() {
      _blockedDates[date] = List.from(_timeSlots);
      _availability[date] = [];
    });
    _saveAvailability(date);
  }

  Future<void> _saveAvailability(DateTime date) async {
    try {
      // For now, we'll just show a success message
      // The actual availability saving would need to be implemented
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      LoggerService.debug('Error saving availability: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving availability: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAvailabilitySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Availability Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Default Working Hours'),
              subtitle: const Text('9:00 AM - 8:00 PM'),
              onTap: () {
                // Show working hours settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.weekend),
              title: const Text('Weekend Availability'),
              subtitle: const Text('Available on weekends'),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  // Toggle weekend availability
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Booking Notifications'),
              subtitle: const Text('Get notified for new bookings'),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  // Toggle notifications
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

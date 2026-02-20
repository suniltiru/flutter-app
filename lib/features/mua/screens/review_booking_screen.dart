import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'payment_screen.dart';
import '../../client/screens/faq_screen.dart';

class ReviewBookingScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedServices;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final String? locationType;
  final String locationAddress;
  final List<Map<String, dynamic>> services;
  final double totalPrice;

  const ReviewBookingScreen({
    Key? key,
    required this.selectedServices,
    required this.selectedDate,
    required this.selectedTime,
    this.locationType,
    required this.locationAddress,
    required this.services,
    required this.totalPrice,
  }) : super(key: key);

  @override
  State<ReviewBookingScreen> createState() => _ReviewBookingScreenState();
}

class _ReviewBookingScreenState extends State<ReviewBookingScreen> {
  bool _isTermsAccepted = false;
  bool _isEditingLocation = false;
  String? _editedLocationType;
  String _editedLocationAddress = '';
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _editedLocationType = widget.locationType;
    _editedLocationAddress = widget.locationAddress;
    _addressController = TextEditingController(text: widget.locationAddress);
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    if (minute == 0) {
      return '${displayHour}${period}';
    } else {
      return '${displayHour}:${minute.toString().padLeft(2, '0')}${period}';
    }
  }

  String _getDayName(DateTime date) {
    const dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return dayNames[date.weekday - 1];
  }

  String _getMonthName(int month) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return monthNames[month - 1];
  }

  void _navigateToDateTimeSelection() {
    // Navigate back to date/time selection screen
    Navigator.pop(context);
  }

  void _navigateToServicesSelection() {
    // Navigate back to services selection screen
    Navigator.pop(context);
  }

  void _toggleLocationEdit() {
    setState(() {
      _isEditingLocation = !_isEditingLocation;
      if (_isEditingLocation) {
        // Initialize edited values
        _editedLocationType = widget.locationType;
        _editedLocationAddress = widget.locationAddress;
        _addressController.text = widget.locationAddress;
      } else {
        // Save changes
        // In a real app, you would update the parent widget's state here
      }
    });
  }

  void _saveLocationChanges() {
    setState(() {
      _editedLocationAddress = _addressController.text;
      _isEditingLocation = false;
      // In a real app, you would update the parent widget's state here
    });
  }

  void _cancelLocationEdit() {
    setState(() {
      _isEditingLocation = false;
      _editedLocationType = widget.locationType;
      _editedLocationAddress = widget.locationAddress;
      _addressController.text = widget.locationAddress;
    });
  }

  void _showTermsAndConditions(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      Icons.description_outlined,
                      color: const Color(0xFFF15E66),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTermsSection(
                        'Booking Terms',
                        'By completing this booking, you agree to the following terms:\n\n'
                            '• A deposit of 20% is required to secure your booking\n'
                            '• The remaining balance is paid directly to the MUA\n'
                            '• Cancellations must be made at least 24 hours in advance\n'
                            '• Late cancellations may result in loss of deposit',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Payment',
                        '• A deposit of 20% is required to secure the booking\n'
                            '• MUA Match applies a 10% service fee on the deposit\n'
                            '• Deposits are non-refundable for late cancellations\n'
                            '• All prices are in EUR and include applicable taxes',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Service Agreement',
                        '• The MUA reserves the right to refuse service\n'
                            '• Results may vary based on individual factors\n'
                            '• Please communicate any allergies or sensitivities beforehand\n'
                            '• Arrive on time to ensure full service delivery',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Liability',
                        '• MUA Match acts as a platform connecting clients and MUAs\n'
                            '• We are not responsible for the quality of services provided\n'
                            '• Disputes should be resolved directly with the MUA\n'
                            '• For assistance, contact our support team',
                        isDark,
                      ),
                      const SizedBox(height: 20),
                      _buildTermsSection(
                        'Privacy',
                        '• Your personal information is protected according to our Privacy Policy\n'
                            '• We do not share your data with third parties without consent\n'
                            '• You can request deletion of your data at any time',
                        isDark,
                      ),
                      const SizedBox(height: 32),
                      // Last updated date
                      Center(
                        child: Text(
                          'Last updated: December 2025',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTermsSection(String title, String content, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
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
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Review Booking',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header - Smaller and simpler
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF15E66),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Almost Done!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Review your booking details below',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Services Section
            _buildSection(
              title: 'Services',
              icon: Icons.spa,
              child: _buildServicesDisplay(isDark),
            ),

            const SizedBox(height: 24),

            // Booking Details Section
            _buildSection(
              title: 'Booking Details',
              icon: Icons.event_note,
              child: Column(
                children: [
                  // Date & Time
                  _buildEditableItem(
                    icon: Icons.event,
                    label: 'Date & Time',
                    value:
                        '${_getDayName(widget.selectedDate)}, ${widget.selectedDate.day} ${_getMonthName(widget.selectedDate.month)} ${widget.selectedDate.year} • ${_formatTime(widget.selectedTime)}',
                    onTap: _navigateToDateTimeSelection,
                  ),

                  const SizedBox(height: 16),

                  // Location - With inline editing
                  _buildLocationEditor(),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Summary Section
            _buildSection(
              title: 'Summary',
              icon: Icons.receipt,
              child: _buildSummarySection(isDark),
            ),

            const SizedBox(height: 24),

            // Terms and Conditions
            Row(
              children: [
                Checkbox(
                  value: _isTermsAccepted,
                  onChanged: (value) {
                    setState(() {
                      _isTermsAccepted = value ?? false;
                    });
                  },
                  activeColor: const Color(0xFFF15E66),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      children: [
                        const TextSpan(text: 'I agree to the '),
                        TextSpan(
                          text: 'Terms & Conditions',
                          style: TextStyle(
                            color: const Color(0xFFF15E66),
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xFFF15E66),
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              _showTermsAndConditions(context, isDark);
                            },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Complete Booking Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isTermsAccepted
                    ? () {
                        // Calculate grand total (with fee)
                        const double fee = 2.00;
                        final double grandTotal = widget.totalPrice + fee;

                        // Navigate to payment screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentScreen(
                              totalAmount: grandTotal,
                              selectedServices: widget.selectedServices,
                              selectedDate: widget.selectedDate,
                              selectedTime: widget.selectedTime,
                              locationType: widget.locationType,
                              locationAddress: widget.locationAddress,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isTermsAccepted
                      ? const Color(0xFFF15E66)
                      : Colors.grey[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: _isTermsAccepted ? 4 : 0,
                ),
                child: Text(
                  'Complete Booking',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFF15E66),
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildEditableItem({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF15E66).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.edit,
                color: const Color(0xFFF15E66),
                size: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesDisplay(bool isDark) {
    return GestureDetector(
      onTap: _navigateToServicesSelection,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Services List
            ...widget.selectedServices.map((service) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF15E66),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        service['name'] ?? 'Service',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '€${service['price']?.toStringAsFixed(2) ?? '0.00'}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF15E66),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection(bool isDark) {
    // Calculate fee (for example, 2% or fixed €2.00)
    const double fee = 2.00;
    final double storeTotal = widget.totalPrice;
    final double grandTotal = storeTotal + fee;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            'Services',
            '${widget.selectedServices.length}',
            isDark,
            isBold: false,
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
            'Fee',
            '€${fee.toStringAsFixed(2)}',
            isDark,
            isBold: false,
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
            'Store total',
            '€${storeTotal.toStringAsFixed(2)}',
            isDark,
            isBold: false,
          ),
          const Divider(height: 24),
          _buildSummaryRow(
            'Grand Total',
            '€${grandTotal.toStringAsFixed(2)}',
            isDark,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    bool isDark, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isDark
                ? (isBold ? Colors.white : Colors.grey[400])
                : (isBold ? Colors.black87 : Colors.grey[600]),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold
                ? const Color(0xFFF15E66)
                : (isDark ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationEditor() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLocationType =
        _isEditingLocation ? _editedLocationType : widget.locationType;
    final currentLocationAddress =
        _isEditingLocation ? _editedLocationAddress : widget.locationAddress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
        ),
      ),
      child: _isEditingLocation
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: const Color(0xFFF15E66),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      onPressed: _cancelLocationEdit,
                      iconSize: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Location Type Selection
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _editedLocationType = 'salon';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _editedLocationType == 'salon'
                                ? const Color(0xFFF15E66).withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _editedLocationType == 'salon'
                                  ? const Color(0xFFF15E66)
                                  : (isDark
                                      ? const Color(0xFF404040)
                                      : Colors.grey[300]!),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.store,
                                color: _editedLocationType == 'salon'
                                    ? const Color(0xFFF15E66)
                                    : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Salon',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _editedLocationType == 'salon'
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _editedLocationType = 'on-location';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _editedLocationType == 'on-location'
                                ? const Color(0xFFF15E66).withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _editedLocationType == 'on-location'
                                  ? const Color(0xFFF15E66)
                                  : (isDark
                                      ? const Color(0xFF404040)
                                      : Colors.grey[300]!),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_on,
                                color: _editedLocationType == 'on-location'
                                    ? const Color(0xFFF15E66)
                                    : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'On-location',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _editedLocationType == 'on-location'
                                      ? const Color(0xFFF15E66)
                                      : (isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_editedLocationType == 'on-location') ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: 'Address',
                      hintText: 'Enter address',
                      filled: true,
                      fillColor:
                          isDark ? const Color(0xFF1A1A1A) : Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? const Color(0xFF404040)
                              : Colors.grey[300]!,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? const Color(0xFF404040)
                              : Colors.grey[300]!,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFF15E66),
                          width: 2,
                        ),
                      ),
                    ),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _editedLocationAddress = value;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 12),
                // Compact action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _cancelLocationEdit,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _saveLocationChanges,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: const Color(0xFFF15E66),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : GestureDetector(
              onTap: _toggleLocationEdit,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      currentLocationType == 'salon'
                          ? Icons.store
                          : Icons.location_on,
                      color: Colors.grey[600],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentLocationType == 'salon'
                              ? 'Salon'
                              : currentLocationAddress.isNotEmpty
                                  ? currentLocationAddress
                                  : 'On-location',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF15E66).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.edit,
                      color: const Color(0xFFF15E66),
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

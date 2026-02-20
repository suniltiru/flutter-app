import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/geodb_service.dart';

class CitySearchDropdown extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isDark;
  final Function(String) onCitySelected;

  const CitySearchDropdown({
    Key? key,
    required this.label,
    required this.icon,
    required this.controller,
    required this.isDark,
    required this.onCitySelected,
  }) : super(key: key);

  @override
  State<CitySearchDropdown> createState() => _CitySearchDropdownState();
}

class _CitySearchDropdownState extends State<CitySearchDropdown> {
  List<City> _cities = [];
  bool _isLoading = false;
  bool _showDropdown = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchCities();
    });
  }

  Future<void> _searchCities() async {
    final query = widget.controller.text.trim();

    if (query.length < 2) {
      setState(() {
        _cities = [];
        _showDropdown = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final cities = await GeoDBService.searchCities(query);
      // Remove duplicates based on city name
      final uniqueCities = <String, City>{};
      for (final city in cities) {
        uniqueCities.putIfAbsent(city.name.toLowerCase(), () => city);
      }
      final filteredCities = uniqueCities.values.toList();

      setState(() {
        _cities = filteredCities;
        _showDropdown = filteredCities.isNotEmpty;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _cities = [];
        _showDropdown = false;
        _isLoading = false;
      });
    }
  }

  void _selectCity(City city) {
    widget.controller.text = city.displayName;
    widget.onCitySelected(city.name);
    setState(() {
      _showDropdown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TextField
        Container(
          decoration: BoxDecoration(
            color: widget.isDark
                ? Colors.grey[800]?.withOpacity(0.3)
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: widget.isDark ? Colors.grey[600]! : Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: TextField(
            controller: widget.controller,
            style: TextStyle(
              color: widget.isDark ? Colors.white : Colors.black87,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              labelStyle: TextStyle(
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                fontSize: 14,
              ),
              prefixIcon: Icon(
                widget.icon,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                size: 20,
              ),
              suffixIcon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _showDropdown
                      ? Icon(
                          Icons.keyboard_arrow_up,
                          color: widget.isDark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        )
                      : Icon(
                          Icons.keyboard_arrow_down,
                          color: widget.isDark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
          ),
        ),

        // Dropdown
        if (_showDropdown && _cities.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.isDark ? Colors.grey[600]! : Colors.grey[300]!,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: _cities.map((city) => _buildCityItem(city)).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildCityItem(City city) {
    return InkWell(
      onTap: () => _selectCity(city),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: widget.isDark ? Colors.grey[700]! : Colors.grey[200]!,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_city,
              size: 16,
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.name,
                    style: TextStyle(
                      color: widget.isDark ? Colors.white : Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    city.region,
                    style: TextStyle(
                      color:
                          widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

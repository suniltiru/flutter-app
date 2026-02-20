import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';

class MuaBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MuaBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Container(
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF1E1E1E) : Colors.white).withOpacity(1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: 'home',
                label: 'Dashboard',
                index: 0,
                isDark: isDark,
              ),
              _buildNavItem(
                icon: 'bookings',
                label: 'Bookings',
                index: 1,
                isDark: isDark,
              ),
              _buildNavItem(
                icon: 'chat',
                label: 'Messages',
                index: 2,
                isDark: isDark,
              ),
              _buildNavItem(
                icon: 'statistics',
                label: 'Earnings',
                index: 3,
                isDark: isDark,
              ),
              _buildNavItem(
                icon: 'profile',
                label: 'Profile',
                index: 4,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Container with Background
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected 
                    ? const Color(0xFFF15E66).withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: SvgPicture.asset(
                  isSelected 
                      ? 'assets/nav-icons/$icon-selected${isDark ? '-white' : ''}.svg'
                      : 'assets/nav-icons/$icon.svg',
                  width: 20,
                  height: 20,
                  colorFilter: isSelected 
                      ? null 
                      : ColorFilter.mode(
                          isDark ? Colors.grey[300]! : Colors.grey[700]!,
                          BlendMode.srcIn,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected 
                    ? const Color(0xFFF15E66)
                    : isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}





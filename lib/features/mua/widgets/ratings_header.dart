import 'package:flutter/material.dart';

/// RatingsHeader - EXACT zoals screenshot
/// Header met "Reviews & Ratings" links en "View All" rechts
class RatingsHeader extends StatelessWidget {
  final VoidCallback? onViewAll;

  const RatingsHeader({
    super.key,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Reviews & Ratings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF000000), // Wit in dark mode, zwart in light mode
            letterSpacing: 0,
            height: 1.2,
          ),
        ),
        GestureDetector(
          onTap: onViewAll ?? () {},
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View All',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE91E63), // Rood
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                color: const Color(0xFFE91E63),
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

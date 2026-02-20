import 'package:flutter/material.dart';

/// ReviewCard - EXACT zoals screenshot
/// Individuele review card met profielfoto, naam, datum, sterren en review tekst
class ReviewCard extends StatelessWidget {
  final String name;
  final String review;
  final int rating;
  final String date;
  final String? imageUrl;

  const ReviewCard({
    super.key,
    required this.name,
    required this.review,
    required this.rating,
    required this.date,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Picture - EXACT zoals screenshot
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? Image.network(
                    imageUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildFallbackAvatar();
                    },
                  )
                : _buildFallbackAvatar(),
          ),
          const SizedBox(width: 12),
          // Review Details - EXACT zoals screenshot
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Naam en datum op dezelfde regel - EXACT zoals screenshot
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF000000), // Exact zwart
                          letterSpacing: 0,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF999999), // Licht grijs
                        fontWeight: FontWeight.normal,
                        letterSpacing: 0,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // 5 GOUDEN sterren - EXACT zoals screenshot
                Row(
                  children: List.generate(
                    5,
                    (index) => const Icon(
                      Icons.star,
                      color: Color(0xFFFFD700), // Goud
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Review tekst - EXACT zoals screenshot (ZWART)
                Text(
                  review,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF000000), // Exact zwart
                    height: 1.4,
                    fontWeight: FontWeight.normal,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackAvatar() {
    return CircleAvatar(
      radius: 24,
      backgroundColor: const Color(0xFFE91E63).withOpacity(0.1),
      child: Text(
        name.split(' ').map((e) => e[0]).join(),
        style: const TextStyle(
          color: Color(0xFFE91E63),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

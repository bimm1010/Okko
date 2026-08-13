import 'package:flutter/material.dart';
import '../../models/stay.dart';
import 'glass_card.dart';
import 'rating_badge.dart';

class StayCard extends StatelessWidget {
  final Stay stay;
  final VoidCallback onTap;

  const StayCard({
    super.key,
    required this.stay,
    required this.onTap,
  });

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'terrain':
        return Icons.terrain_rounded;
      case 'business':
        return Icons.business_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'spa':
        return Icons.spa_rounded;
      default:
        return Icons.home_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        borderRadius: 24.0,
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: stay.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(
                  _getIcon(stay.iconName),
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stay.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stay.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        stay.type,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withValues(alpha: 0.55),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          "•",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                      Text(
                        stay.price,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RatingBadge(rating: stay.rating),
          ],
        ),
      ),
    );
  }
}

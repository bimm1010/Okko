import 'package:flutter/material.dart';
import '../../models/stay.dart';
import 'glass_card.dart';
import 'rating_badge.dart';

class HighlightCard extends StatelessWidget {
  final Stay stay;
  final VoidCallback onTap;

  const HighlightCard({
    super.key,
    required this.stay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        borderRadius: 28.0,
        padding: const EdgeInsets.all(20.0),
        tint: const Color(0x2E85D7BD), // Simulated gradient background via alpha-tinted white/green glass
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Nổi bật hôm nay",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E6059),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stay.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stay.location,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
                RatingBadge(rating: stay.rating),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.house_rounded,
                  size: 14,
                  color: Colors.black.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 4),
                Text(
                  stay.type,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.credit_card_rounded,
                  size: 14,
                  color: Colors.black.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 4),
                Text(
                  stay.price,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              stay.note,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black.withValues(alpha: 0.75),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

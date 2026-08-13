import 'package:flutter/material.dart';
import 'glass_card.dart';

class RatingBadge extends StatelessWidget {
  final double rating;

  const RatingBadge({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 100.0, // Rounded capsule shape
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      tint: Colors.white.withValues(alpha: 0.14),
      blur: 10.0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: Colors.amber,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF101616),
            ),
          ),
        ],
      ),
    );
  }
}

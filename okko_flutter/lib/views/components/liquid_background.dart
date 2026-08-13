import 'dart:ui';
import 'package:flutter/material.dart';

class LiquidBackground extends StatelessWidget {
  const LiquidBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        // Base Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFD1FFFE),
                Color(0xFFF0FAF0),
                Color(0xFFFAF0DC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // Glow Circle 1
        Positioned(
          left: -150 + size.width / 2 - 130,
          top: -280 + size.height / 2 - 130,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3594B8).withValues(alpha: 0.34),
              ),
            ),
          ),
        ),
        // Glow Circle 2
        Positioned(
          left: 150 + size.width / 2 - 115,
          top: 80 + size.height / 2 - 115,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF5A361).withValues(alpha: 0.28),
              ),
            ),
          ),
        ),
        // Glow Circle 3
        Positioned(
          left: -80 + size.width / 2 - 90,
          top: 310 + size.height / 2 - 90,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.42),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

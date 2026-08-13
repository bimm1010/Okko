import 'package:flutter/material.dart';
import 'glass_card.dart';

class CategoryRow extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const CategoryRow({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: Row(
          children: categories.map((category) {
            final isSelected = category == selectedCategory;
            return Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: GestureDetector(
                onTap: () {
                  onSelected(category);
                },
                child: CategoryChip(
                  title: category,
                  isSelected: isSelected,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final String title;
  final bool isSelected;

  const CategoryChip({
    super.key,
    required this.title,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 100.0,
      blur: 8.0,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      tint: isSelected
          ? const Color(0x3D85D7C6) // selected green tint with 0.24 opacity
          : Colors.white.withValues(alpha: 0.10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected
              ? const Color(0xFF144F52)
              : Colors.black.withValues(alpha: 0.72),
        ),
      ),
    );
  }
}

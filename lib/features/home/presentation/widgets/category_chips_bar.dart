import 'package:flutter/material.dart';

import '../../domain/entities/task_category.dart';

/// Horizontal scrollable category chips with glassmorphism styling.
///
/// Matches Stitch design:
/// - Inactive: white/40 bg, blur backdrop, subtle border, muted icon + text
/// - Active: white/60 bg, green border glow, bold text, green icon, bottom bar
/// - Journeys: extra chevron icon
class CategoryChipsBar extends StatelessWidget {
  final TaskCategory selectedCategory;
  final ValueChanged<TaskCategory> onCategorySelected;

  const CategoryChipsBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: TaskCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = TaskCategory.values[index];
          final isActive = category == selectedCategory;
          return _CategoryChip(
            category: category,
            isActive: isActive,
            onTap: () => onCategorySelected(category),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final TaskCategory category;
  final bool isActive;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? const Color(0xFF2EBD6F).withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color:
                        const Color(0xFF2EBD6F).withValues(alpha: 0.15),
                    blurRadius: 15,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  category.icon,
                  size: 18,
                  color: isActive
                      ? const Color(0xFF2EBD6F)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 8),
                Text(
                  category.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF475569),
                  ),
                ),
                // Journeys — extra chevron
                if (category == TaskCategory.journeys) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.expand_more_rounded,
                    size: 16,
                    color: isActive
                        ? const Color(0xFF2EBD6F)
                        : const Color(0xFF94A3B8),
                  ),
                ],
              ],
            ),
            // Active indicator — green bottom bar
            if (isActive)
              Positioned(
                bottom: -6,
                child: Container(
                  width: 24,
                  height: 2,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2EBD6F),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

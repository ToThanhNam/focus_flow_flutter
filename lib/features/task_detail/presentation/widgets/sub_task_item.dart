import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

class SubTaskItem extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final ValueChanged<bool>? onChanged;

  const SubTaskItem({
    super.key,
    required this.title,
    required this.isCompleted,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!isCompleted),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppPalette.cardLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Custom checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? AppPalette.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: isCompleted
                      ? AppPalette.primary
                      : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      isCompleted ? FontWeight.w400 : FontWeight.w500,
                  color: isCompleted
                      ? Colors.grey.shade400
                      : AppPalette.textMain,
                  decoration:
                      isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.grey.shade400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddSubTaskButton extends StatelessWidget {
  final VoidCallback? onTap;

  const AddSubTaskButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add_rounded,
              size: 20,
              color: Colors.grey.shade400,
            ),
            const SizedBox(width: 12),
            Text(
              'Add a sub-task',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

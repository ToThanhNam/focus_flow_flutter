import 'package:flutter/material.dart';

class PriorityBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  final Color? borderColor;
  final IconData? trailingIcon;

  const PriorityBadge({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
    this.borderColor,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor ?? bgColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 2),
            Icon(trailingIcon, size: 14, color: color),
          ],
        ],
      ),
    );
  }
}

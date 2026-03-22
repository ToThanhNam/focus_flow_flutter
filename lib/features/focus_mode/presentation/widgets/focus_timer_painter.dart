import 'dart:math';
import 'package:flutter/material.dart';

import '../cubit/focus_timer_state.dart';

class FocusTimerPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final TimerPhase phase;

  FocusTimerPainter({required this.progress, this.phase = TimerPhase.focus});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    const strokeWidth = 2.0;

    // Ring color based on phase
    final ringColor = phase == TimerPhase.focus
        ? Colors.white
        : const Color(0xFF80CBC4); // Soft teal for breaks

    // Background Circle (faint)
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress Arc
    final progressPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Start from top (-90 degrees)
    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );

    // Glowing Tip (Dot)
    final angle = startAngle + sweepAngle;
    final dotX = center.dx + radius * cos(angle);
    final dotY = center.dy + radius * sin(angle);
    final dotCenter = Offset(dotX, dotY);

    // Glow effect
    final glowPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawCircle(dotCenter, 6.0, glowPaint); // Outer glow

    // Actual dot
    final dotPaint = Paint()..color = ringColor;
    canvas.drawCircle(dotCenter, 3.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant FocusTimerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.phase != phase;
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_flow_flutter/features/journeys/domain/entities/journey_entity.dart';

/// A card for an active journey showing circular progress, title, and next task.
class JourneyCard extends StatelessWidget {
  final JourneyEntity journey;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const JourneyCard({super.key, required this.journey, this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: journey.accentColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: journey.accentColor.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            // Circular progress
            SizedBox(
              width: 72,
              height: 72,
              child: CustomPaint(
                painter: _CircleProgressPainter(
                  progress: journey.progress,
                  color: journey.accentColor,
                  bgColor: const Color(0xFFE2E8F0),
                ),
                child: Center(
                  child: Text(
                    '${journey.progressPercent}%',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF334155),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),

            // Title + next task
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    journey.title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        journey.nextTaskIcon,
                        size: 14,
                        color: journey.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                            ),
                            children: [
                              TextSpan(text: 'Next: ${journey.nextTask}'),
                              if (journey.nextTaskDue != null) ...[
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: '(${journey.nextTaskDue})',
                                  style: TextStyle(
                                    color: journey.accentColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Chevron
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for circular progress ring.
class _CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;

  _CircleProgressPainter({
    required this.progress,
    required this.color,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 6) / 2;

    // Background ring
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircleProgressPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

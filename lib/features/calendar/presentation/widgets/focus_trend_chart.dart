import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// A 4-week focus trend chart with vertical bars and a connecting trend line.
class FocusTrendChart extends StatelessWidget {
  /// Fractional heights (0.0–1.0) for each of the 4 weeks.
  final List<double> weekValues;

  /// Labels for each week (e.g., ['W1', 'W2', 'W3', 'W4']).
  final List<String> weekLabels;

  /// Index of the highlighted (current) week.
  final int highlightedIndex;

  /// Percentage change badge text (e.g., '8.5%').
  final String trendPercentage;

  const FocusTrendChart({
    super.key,
    this.weekValues = const [0.40, 0.65, 0.50, 0.85],
    this.weekLabels = const ['W1', 'W2', 'W3', 'W4'],
    this.highlightedIndex = 3,
    this.trendPercentage = '8.5%',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Focus Trend',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppPalette.textMain,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Last 4 Weeks',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppPalette.textSub,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_upward,
                      size: 12,
                      color: AppPalette.primary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      trendPercentage,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppPalette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Chart
          SizedBox(
            height: 100,
            child: CustomPaint(
              size: const Size(double.infinity, 100),
              painter: _TrendPainter(
                values: weekValues,
                highlightedIndex: highlightedIndex,
                primaryColor: AppPalette.primary,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(weekValues.length, (i) {
                  final isHighlighted = i == highlightedIndex;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Bar
                        Container(
                          width: 6,
                          height: 64 * weekValues[i],
                          decoration: BoxDecoration(
                            color: isHighlighted
                                ? AppPalette.primary
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(3),
                            boxShadow: isHighlighted
                                ? [
                                    BoxShadow(
                                      color: AppPalette.primary
                                          .withValues(alpha: 0.4),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Label
                        Text(
                          weekLabels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isHighlighted
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isHighlighted
                                ? AppPalette.primary
                                : AppPalette.textSub,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter to draw the connecting trend line + dots.
class _TrendPainter extends CustomPainter {
  final List<double> values;
  final int highlightedIndex;
  final Color primaryColor;

  _TrendPainter({
    required this.values,
    required this.highlightedIndex,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final barAreaHeight = size.height - 24; // subtract label space
    final sectionWidth = size.width / values.length;

    // Calculate points (center of each section, y inverted)
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = sectionWidth * i + sectionWidth / 2;
      final y = barAreaHeight - (barAreaHeight * values[i]);
      points.add(Offset(x, y));
    }

    // Draw line
    final linePaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Draw dots
    for (int i = 0; i < points.length; i++) {
      final isHighlighted = i == highlightedIndex;

      // Outer circle (white fill)
      final outerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(points[i], isHighlighted ? 5 : 4, outerPaint);

      // Border circle
      final borderPaint = Paint()
        ..color = isHighlighted ? primaryColor : const Color(0xFFD1D5DB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(points[i], isHighlighted ? 5 : 4, borderPaint);

      // Fill for highlighted
      if (isHighlighted) {
        final fillPaint = Paint()
          ..color = primaryColor
          ..style = PaintingStyle.fill;
        canvas.drawCircle(points[i], 3, fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

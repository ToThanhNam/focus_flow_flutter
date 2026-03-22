import 'package:flutter/material.dart';

/// A single retro flip-clock digit card.
///
/// Matches the Stitch design exactly:
/// - aspect-ratio: 4/5 (0.8)
/// - font-size: clamp(8rem, 25vh, 18rem) — approximated via LayoutBuilder
/// - line-height: 1, font-weight: 600
/// - border-radius: 1.5rem (24px)
/// - horizontal split line at 50%
class FlipCardDigit extends StatelessWidget {
  /// The digit to display ("0"–"9").
  final String digit;

  const FlipCardDigit({super.key, required this.digit});

  static const _charcoal = Color(0xFF1F1F1F);
  static const _digitColor = Color(0xFFD1D1D1);

  @override
  Widget build(BuildContext context) {
    // aspect-ratio: 4/5 from the Stitch design
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        decoration: BoxDecoration(
          color: _charcoal,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.03),
              blurRadius: 1,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Replicate CSS: font-size: clamp(8rem, 25vh, 18rem)
              // 25vh ≈ 25% of screen height; clamp between 128px–288px
              final screenHeight =
                  MediaQuery.of(context).size.height;
              final fontSize =
                  (screenHeight * 0.25).clamp(128.0, 288.0);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // The digit — massive, filling the card
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      digit,
                      style: TextStyle(
                        color: _digitColor,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        height: 1.0, // line-height: 1
                      ),
                    ),
                  ),

                  // Horizontal split line (flip-flap seam)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: constraints.maxHeight / 2 - 1,
                    child: Container(
                      height: 2,
                      color: Colors.black.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';

/// The available clock display themes for fullscreen mode.
enum ClockTheme { flipClock, digital, analog }

/// Glassmorphism dialog for selecting the fullscreen clock theme.
///
/// Responsive: portrait shows a 2-column grid, landscape shows a
/// compact horizontal row of 3 tiles.
class ClockThemeDialog extends StatelessWidget {
  final ClockTheme currentTheme;
  final ValueChanged<ClockTheme> onThemeSelected;

  const ClockThemeDialog({
    super.key,
    required this.currentTheme,
    required this.onThemeSelected,
  });

  static const _brandGreen = Color(0xFF2EBD6F);

  /// Show the dialog as a centered popup.
  static Future<ClockTheme?> show(
    BuildContext context, {
    required ClockTheme currentTheme,
  }) {
    return showDialog<ClockTheme>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => ClockThemeDialog(
        currentTheme: currentTheme,
        onThemeSelected: (theme) => Navigator.pop(context, theme),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Center(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: isLandscape ? 80 : 32,
            vertical: isLandscape ? 24 : 0,
          ),
          padding: EdgeInsets.all(isLandscape ? 20 : 32),
          decoration: BoxDecoration(
            color: const Color(0xFF141414).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(isLandscape ? 28 : 40),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 40,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  'SELECT THEME',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 4.0,
                  ),
                ),
                SizedBox(height: isLandscape ? 16 : 28),

                // Tiles — responsive layout
                isLandscape
                    ? _buildLandscapeTiles()
                    : _buildPortraitTiles(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Portrait: 2-col grid ───────────────────────────────────
  Widget _buildPortraitTiles() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildThemeTile(
                theme: ClockTheme.flipClock,
                label: 'FLIP CLOCK',
                preview: _buildFlipPreview(),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildThemeTile(
                theme: ClockTheme.digital,
                label: 'DIGITAL',
                preview: _buildDigitalPreview(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildThemeTile(
                theme: ClockTheme.analog,
                label: 'ANALOG',
                preview: _buildAnalogPreview(),
              ),
            ),
            const SizedBox(width: 24),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  // ─── Landscape: 3 tiles in a row ────────────────────────────
  Widget _buildLandscapeTiles() {
    return Row(
      children: [
        Expanded(
          child: _buildThemeTile(
            theme: ClockTheme.flipClock,
            label: 'FLIP CLOCK',
            preview: _buildFlipPreview(),
            compact: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildThemeTile(
            theme: ClockTheme.digital,
            label: 'DIGITAL',
            preview: _buildDigitalPreview(),
            compact: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildThemeTile(
            theme: ClockTheme.analog,
            label: 'ANALOG',
            preview: _buildAnalogPreview(),
            compact: true,
          ),
        ),
      ],
    );
  }

  // ─── Theme Tile ─────────────────────────────────────────────
  Widget _buildThemeTile({
    required ClockTheme theme,
    required String label,
    required Widget preview,
    bool compact = false,
  }) {
    final isSelected = currentTheme == theme;

    return GestureDetector(
      onTap: () => onThemeSelected(theme),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: compact ? 1.4 : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(compact ? 12 : 16),
                border: Border.all(
                  color: isSelected
                      ? _brandGreen
                      : Colors.white.withValues(alpha: 0.05),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Center(child: preview),
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? _brandGreen
                  : Colors.white.withValues(alpha: 0.4),
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w400,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Flip Clock Preview ─────────────────────────────────────
  Widget _buildFlipPreview() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _miniFlipCard('2'),
        const SizedBox(width: 4),
        _miniFlipCard('5'),
      ],
    );
  }

  Widget _miniFlipCard(String digit) {
    return Container(
      width: 32,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            digit,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Positioned(
            top: 21,
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              color: Colors.black.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Digital Preview ────────────────────────────────────────
  Widget _buildDigitalPreview() {
    return Text(
      '25:00',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.9),
        fontSize: 26,
        fontWeight: FontWeight.w200,
        letterSpacing: -1,
      ),
    );
  }

  // ─── Analog Preview ─────────────────────────────────────────
  Widget _buildAnalogPreview() {
    return SizedBox(
      width: 52,
      height: 52,
      child: CustomPaint(
        painter: _AnalogPreviewPainter(),
      ),
    );
  }
}

/// Draws a minimal analog clock face for the preview tile.
class _AnalogPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final hourPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      center + const Offset(8, -8),
      hourPaint,
    );

    final minutePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      center + const Offset(0, 15),
      minutePaint,
    );

    canvas.drawCircle(
      center,
      2,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

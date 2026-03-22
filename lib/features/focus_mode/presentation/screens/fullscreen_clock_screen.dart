import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/focus_timer_cubit.dart';
import '../cubit/focus_timer_state.dart';
import '../cubit/mixer_cubit.dart';
import '../cubit/mixer_state.dart';
import '../widgets/clock_theme_dialog.dart';
import '../widgets/flip_card_digit.dart';

/// Fullscreen retro flip-clock display.
///
/// Reads the existing [FocusTimerCubit] (passed via `BlocProvider.value`)
/// so the timer stays perfectly in sync with the normal focus screen.
///
/// Features:
/// - Orientation-aware layout (portrait 2×2, landscape 4-in-row)
/// - Auto-hide controls after 3 s of inactivity
/// - Theme switching (Flip Clock, Digital, Analog)
class FullscreenClockScreen extends StatefulWidget {
  const FullscreenClockScreen({super.key});

  @override
  State<FullscreenClockScreen> createState() => _FullscreenClockScreenState();
}

class _FullscreenClockScreenState extends State<FullscreenClockScreen> {
  ClockTheme _currentTheme = ClockTheme.flipClock;

  // ─── Auto-hide ────────────────────────────────────────────
  bool _showControls = true;
  Timer? _hideTimer;
  static const _autoHideDuration = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _resetHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _resetHideTimer() {
    _hideTimer?.cancel();
    if (!_showControls) {
      setState(() => _showControls = true);
    }
    _hideTimer = Timer(_autoHideDuration, () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _onScreenTap() {
    _resetHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _onScreenTap,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;

            return BlocBuilder<FocusTimerCubit, FocusTimerState>(
              builder: (context, state) {
                final minutes = state.remainingSeconds ~/ 60;
                final seconds = state.remainingSeconds % 60;
                final m1 = (minutes ~/ 10).toString();
                final m2 = (minutes % 10).toString();
                final s1 = (seconds ~/ 10).toString();
                final s2 = (seconds % 10).toString();

                return SafeArea(
                  child: Stack(
                    children: [
                      // Clock display — fills the screen
                      Positioned.fill(
                        child: _buildClockDisplay(
                          state, m1, m2, s1, s2,
                          minutes, seconds, isLandscape,
                        ),
                      ),

                      // Header — auto-hide
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: _showControls ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: IgnorePointer(
                            ignoring: !_showControls,
                            child: _buildHeader(context, state),
                          ),
                        ),
                      ),

                      // Play/Pause — auto-hide
                      Positioned(
                        bottom: isLandscape ? 16 : 48,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: _showControls ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: IgnorePointer(
                            ignoring: !_showControls,
                            child: Center(
                              child:
                                  _buildPlayPauseButton(context, state),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ─── Clock Display (theme + orientation aware) ──────────────
  Widget _buildClockDisplay(
    FocusTimerState state,
    String m1, String m2, String s1, String s2,
    int minutes, int seconds, bool isLandscape,
  ) {
    switch (_currentTheme) {
      case ClockTheme.flipClock:
        return isLandscape
            ? _buildFlipClockLandscape(m1, m2, s1, s2)
            : _buildFlipClockPortrait(m1, m2, s1, s2);
      case ClockTheme.digital:
        return _buildDigitalClock(minutes, seconds, isLandscape);
      case ClockTheme.analog:
        return _buildAnalogClock(
            state.remainingSeconds, state.totalSeconds, isLandscape);
    }
  }

  // ─── Header ─────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, FocusTimerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              // Sound / Master Mute toggle
              BlocBuilder<MixerCubit, MixerState>(
                builder: (context, mixerState) {
                  final isMuted = mixerState.isMasterMuted;
                  return GestureDetector(
                    onTap: () {
                      context.read<MixerCubit>().toggleMasterMute();
                      _resetHideTimer();
                    },
                    child: Icon(
                      isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white.withValues(
                          alpha: isMuted ? 0.4 : 0.8),
                      size: 24,
                    ),
                  );
                },
              ),
              const SizedBox(width: 24),
              // Theme selector
              GestureDetector(
                onTap: () {
                  _resetHideTimer();
                  _showThemeSelector(context);
                },
                child: Icon(
                  Icons.access_time_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 24),
              Icon(
                Icons.settings_outlined,
                color: Colors.white.withValues(alpha: 0.8),
                size: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showThemeSelector(BuildContext context) async {
    final selected = await ClockThemeDialog.show(
      context,
      currentTheme: _currentTheme,
    );
    if (selected != null && selected != _currentTheme) {
      setState(() => _currentTheme = selected);
    }
    _resetHideTimer();
  }

  // ─── Flip Clock — Portrait (2×2) ───────────────────────────
  Widget _buildFlipClockPortrait(
      String m1, String m2, String s1, String s2) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512), // max-w-lg
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Minutes row — gap-4 (16px)
              Row(
                children: [
                  Expanded(child: FlipCardDigit(digit: m1)),
                  const SizedBox(width: 16),
                  Expanded(child: FlipCardDigit(digit: m2)),
                ],
              ),
              // gap-8 (32px) between rows
              const SizedBox(height: 16),
              // Seconds row — gap-4 (16px)
              Row(
                children: [
                  Expanded(child: FlipCardDigit(digit: s1)),
                  const SizedBox(width: 16),
                  Expanded(child: FlipCardDigit(digit: s2)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Flip Clock — Landscape (4 in a row) ───────────────────
  Widget _buildFlipClockLandscape(
      String m1, String m2, String s1, String s2) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: FlipCardDigit(digit: m1)),
          const SizedBox(width: 10),
          Expanded(child: FlipCardDigit(digit: m2)),
          const SizedBox(width: 20), // wider gap between MM and SS
          Expanded(child: FlipCardDigit(digit: s1)),
          const SizedBox(width: 10),
          Expanded(child: FlipCardDigit(digit: s2)),
        ],
      ),
    );
  }

  // ─── Digital Clock ──────────────────────────────────────────
  Widget _buildDigitalClock(
      int minutes, int seconds, bool isLandscape) {
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Center(
      child: Text(
        timeStr,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.9),
          fontSize: isLandscape ? 160 : 120,
          fontWeight: FontWeight.w200,
          letterSpacing: -4,
        ),
      ),
    );
  }

  // ─── Analog Clock ──────────────────────────────────────────
  Widget _buildAnalogClock(
      int remainingSeconds, int totalSeconds, bool isLandscape) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isLandscape ? 16 : 40),
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: _AnalogClockPainter(
              remainingSeconds: remainingSeconds,
              totalSeconds: totalSeconds,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Play / Pause Button ────────────────────────────────────
  Widget _buildPlayPauseButton(
      BuildContext context, FocusTimerState state) {
    final isRunning = state.status == TimerStatus.running;

    return GestureDetector(
      onTap: () {
        final cubit = context.read<FocusTimerCubit>();
        if (isRunning) {
          cubit.pauseTimer();
        } else {
          cubit.resumeTimer();
        }
        _resetHideTimer();
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFF2D2D37),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a minimalist analog clock face.
class _AnalogClockPainter extends CustomPainter {
  final int remainingSeconds;
  final int totalSeconds;

  _AnalogClockPainter({
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer circle
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Tick marks
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * math.pi / 180 - math.pi / 2;
      final outerPoint = center +
          Offset(
            (radius - 8) * math.cos(angle),
            (radius - 8) * math.sin(angle),
          );
      final innerPoint = center +
          Offset(
            (radius - 16) * math.cos(angle),
            (radius - 16) * math.sin(angle),
          );
      canvas.drawLine(
        innerPoint,
        outerPoint,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.15)
          ..strokeWidth = i % 3 == 0 ? 2 : 1
          ..strokeCap = StrokeCap.round,
      );
    }

    final progress = totalSeconds > 0 ? remainingSeconds / totalSeconds : 0.0;

    // Minute hand
    final minuteAngle = 2 * math.pi * (1 - progress) - math.pi / 2;
    final minuteLength = radius * 0.65;
    final minuteEnd = center +
        Offset(
          minuteLength * math.cos(minuteAngle),
          minuteLength * math.sin(minuteAngle),
        );
    canvas.drawLine(
      center,
      minuteEnd,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // Hour hand
    final hourAngle = 2 * math.pi * (1 - progress) / 12 - math.pi / 2;
    final hourLength = radius * 0.4;
    final hourEnd = center +
        Offset(
          hourLength * math.cos(hourAngle),
          hourLength * math.sin(hourAngle),
        );
    canvas.drawLine(
      center,
      hourEnd,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 20),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = const Color(0xFF2EBD6F).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Center dot
    canvas.drawCircle(
      center,
      4,
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );

    // Time text
    final minutes = remainingSeconds ~/ 60;
    final secs = remainingSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final textPainter = TextPainter(
      text: TextSpan(
        text: timeStr,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 18,
          fontWeight: FontWeight.w300,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center + Offset(-textPainter.width / 2, radius * 0.25),
    );
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) =>
      remainingSeconds != oldDelegate.remainingSeconds;
}

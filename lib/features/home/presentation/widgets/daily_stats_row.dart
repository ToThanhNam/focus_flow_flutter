import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/home/presentation/screens/daily_performance_screen.dart';

class DailyStatsRow extends StatelessWidget {
  final int completedToday;
  final int totalToday;
  final int streakDays;

  const DailyStatsRow({
    super.key,
    this.completedToday = 0,
    this.totalToday = 0,
    this.streakDays = 0,
  });

  @override
  Widget build(BuildContext context) {
    final goalPercent =
        totalToday > 0 ? (completedToday / totalToday * 100).round() : 0;
    final progressValue = totalToday > 0 ? completedToday / totalToday : 0.0;

    return SizedBox(
      height: 144,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          // ── Merged Daily Goal card ──────────────────────────
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DailyPerformanceScreen(),
                ),
              );
            },
            child: _StatCard(
              width: 256,
              child: Row(
                children: [
                  // Circular progress
                  SizedBox(
                    height: 80,
                    width: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progressValue,
                          backgroundColor: const Color(0xFFE2E8F0),
                          color: AppPalette.primary,
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                        ),
                        Center(
                          child: Text(
                            '$completedToday',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AppPalette.textMain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Text info
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$goalPercent% of Daily\nGoal',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppPalette.primary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$completedToday of $totalToday tasks finished',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppPalette.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),

          // ── Streak card ────────────────────────────────────
          _StatCard(
            width: 128,
            backgroundColor: const Color(0xFFF0FDF4),
            borderColor: const Color(0xFFDCFCE7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    color: Colors.orange,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.textMain,
                  ),
                ),
                Text(
                  streakDays > 0 ? 'Keep it up!' : 'Start today!',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // ── Focus Time card ────────────────────────────────
          _StatCard(
            width: 128,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '0h',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.textMain,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Focus\nTime',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    color: AppPalette.textSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final Widget child;
  final double width;
  final Color backgroundColor;
  final Color? borderColor;

  const _StatCard({
    required this.child,
    this.width = 120,
    this.backgroundColor = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

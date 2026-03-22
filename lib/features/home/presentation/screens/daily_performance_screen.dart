import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:get_it/get_it.dart';

import '../../../focus_mode/data/repositories/focus_session_repository.dart';
import '../../../task/data/datasources/task_local_data_source.dart';
import '../cubit/daily_performance_cubit.dart';
import '../cubit/daily_performance_state.dart';

/// Daily Performance detail screen — driven by [DailyPerformanceCubit].
/// Pass [date] to view a specific day's performance (defaults to today).
class DailyPerformanceScreen extends StatelessWidget {
  final DateTime? date;

  const DailyPerformanceScreen({super.key, this.date});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DailyPerformanceCubit(
        focusRepo: GetIt.instance<FocusSessionRepository>(),
        taskDataSource: GetIt.instance<TaskLocalDataSource>(),
      )..load(date),
      child: _Body(date: date),
    );
  }
}

class _Body extends StatelessWidget {
  final DateTime? date;
  const _Body({this.date});

  static const _monthAbbr = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get _title {
    if (date == null) return 'Daily Performance';
    final now = DateTime.now();
    final d = date!;
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'Daily Performance';
    }
    return 'Performance — ${_monthAbbr[d.month]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppPalette.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chevron_left,
                  color: AppPalette.textSub,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppPalette.textMain,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<DailyPerformanceCubit, DailyPerformanceState>(
        builder: (context, state) {
          if (state.status == DailyPerformanceStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFocusTimeCard(state),
                const SizedBox(height: 16),
                _buildFocusOverviewCard(state),
                const SizedBox(height: 24),
                _buildAchievementsSection(state),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Total Focus Time Card
  // ═══════════════════════════════════════════════════════════
  Widget _buildFocusTimeCard(DailyPerformanceState state) {
    final hours = state.todayFocusHours;
    final hoursDisplay =
        hours >= 1 ? hours.toStringAsFixed(1) : '${(hours * 60).round()}m';
    final hoursUnit = hours >= 1 ? 'h' : '';
    final pctChange = state.percentChange;
    final isPositive = pctChange >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left — text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL FOCUS TIME',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textSub,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      hoursDisplay,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.textMain,
                      ),
                    ),
                    if (hoursUnit.isNotEmpty)
                      Text(
                        hoursUnit,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textSub,
                        ),
                      ),
                    const SizedBox(width: 10),
                    if (pctChange != 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isPositive
                                  ? AppPalette.primary
                                  : Colors.redAccent)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPositive
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 14,
                              color: isPositive
                                  ? AppPalette.primary
                                  : Colors.redAccent,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${isPositive ? '+' : ''}${pctChange.round()}%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isPositive
                                    ? AppPalette.primary
                                    : Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  state.motivationalText,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPalette.textSub,
                  ),
                ),
              ],
            ),
          ),
          // Right — clock icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppPalette.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.schedule,
              size: 28,
              color: AppPalette.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Focus Overview Card
  // ═══════════════════════════════════════════════════════════
  Widget _buildFocusOverviewCard(DailyPerformanceState state) {
    final pct = (state.completionPercent * 100).round();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Focus Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textMain,
                ),
              ),
              Icon(Icons.more_horiz, color: AppPalette.textSub, size: 20),
            ],
          ),
          const SizedBox(height: 24),

          // Progress ring + bars
          Row(
            children: [
              // Circular progress
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: state.completionPercent,
                            backgroundColor: const Color(0xFFF1F5F9),
                            color: AppPalette.primary,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                          ),
                          Center(
                            child: Text(
                              '$pct%',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppPalette.textMain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatLabel(
                            'COMPLETED', '${state.completedTasks}'),
                        Container(
                          height: 16,
                          width: 1,
                          margin:
                              const EdgeInsets.symmetric(horizontal: 16),
                          color: const Color(0xFFE2E8F0),
                        ),
                        _buildStatLabel('TOTAL', '${state.totalTasks}'),
                      ],
                    ),
                  ],
                ),
              ),

              // Bar chart
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 120,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildBar(
                            'Morning',
                            state.morningFraction,
                            !state.isMoreProductiveInAfternoon,
                          ),
                          const SizedBox(width: 24),
                          _buildBar(
                            'Afternoon',
                            state.afternoonFraction,
                            state.isMoreProductiveInAfternoon,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isMoreProductiveInAfternoon
                          ? 'You are more productive in the afternoon'
                          : 'You are more productive in the morning',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppPalette.textSub,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatLabel(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: AppPalette.textSub,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppPalette.textMain,
          ),
        ),
      ],
    );
  }

  Widget _buildBar(String label, double fillFraction, bool isHighlighted) {
    // Ensure minimum visible height when there's some data
    final clampedFill = fillFraction > 0 && fillFraction < 0.1
        ? 0.1
        : fillFraction;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 48,
          height: 96,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 48,
              height: 96 * clampedFill,
              decoration: BoxDecoration(
                color: isHighlighted
                    ? AppPalette.primary
                    : AppPalette.primary.withValues(alpha: 0.35),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(8),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w500,
            color: isHighlighted ? AppPalette.primary : AppPalette.textSub,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Today's Achievements
  // ═══════════════════════════════════════════════════════════
  Widget _buildAchievementsSection(DailyPerformanceState state) {
    final tasks = state.completedTaskList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Achievements",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.textMain,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'History',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (tasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Complete tasks today to see your achievements here!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppPalette.textSub,
              ),
            ),
          )
        else
          ...tasks.map(_buildAchievementCard),
      ],
    );
  }

  Widget _buildAchievementCard(TaskEntity task) {
    final isHighPriority = task.priority.toUpperCase() == 'HIGH';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Check icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPalette.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.check_circle,
              color: AppPalette.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Center content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tags row
                Row(
                  children: [
                    _buildTag(
                      isHighPriority ? 'HIGH PRIORITY' : 'NORMAL',
                      isHighPriority
                          ? const Color(0xFFFEF2F2)
                          : const Color(0xFFF1F5F9),
                      isHighPriority
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF64748B),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Title
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.textMain,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Drops badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppPalette.backgroundLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop,
                  size: 14,
                  color: AppPalette.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${task.completedDrops}/${task.estimatedDrops}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textMain,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

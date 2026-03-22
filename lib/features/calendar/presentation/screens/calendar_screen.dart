import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:get_it/get_it.dart';

import '../../../focus_mode/data/repositories/focus_session_repository.dart';
import '../../../home/presentation/screens/daily_performance_screen.dart';
import '../../../task/data/datasources/task_local_data_source.dart';
import '../cubit/calendar_cubit.dart';
import '../cubit/calendar_state.dart';
import '../widgets/calendar_day_cell.dart';
import '../widgets/focus_trend_chart.dart';

/// Calendar / Monthly Plan screen — driven by [CalendarCubit].
class CalendarScreen extends StatelessWidget {
  /// If provided, the corresponding project tab will be pre-selected.
  final String? initialProject;

  const CalendarScreen({super.key, this.initialProject});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CalendarCubit(
        focusRepo: GetIt.instance<FocusSessionRepository>(),
        taskDataSource: GetIt.instance<TaskLocalDataSource>(),
      )..load(),
      child: _Body(initialProject: initialProject),
    );
  }
}

class _Body extends StatefulWidget {
  final String? initialProject;
  const _Body({this.initialProject});

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late String _selectedProject;

  static const _projectNames = ['All Projects', 'Design', 'Development'];

  static const _monthNames = [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    _selectedProject = widget.initialProject ?? 'All Projects';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.backgroundLight,
      body: SafeArea(
        child: BlocBuilder<CalendarCubit, CalendarState>(
          builder: (context, state) {
            if (state.status == CalendarStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, state),
                  const SizedBox(height: 20),
                  _buildProjectTabs(),
                  const SizedBox(height: 20),
                  _buildSummaryHeader(),
                  const SizedBox(height: 12),
                  _buildSummaryCards(state),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildTooltip(),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildCalendarGrid(context, state),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildInsightsSection(state),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Header
  // ═══════════════════════════════════════════════════════════
  Widget _buildHeader(BuildContext context, CalendarState state) {
    final monthName = _monthNames[state.selectedMonth.month];
    final year = state.selectedMonth.year;

    return Column(
      children: [
        // Standard header — matching Journey Garden
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppPalette.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: AppPalette.primary,
                    size: 22,
                  ),
                ),
              ),
              Text(
                'Analytics',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
        ),

        // Month navigation row
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () =>
                    context.read<CalendarCubit>().previousMonth(),
                child: const Icon(Icons.chevron_left,
                    size: 20, color: AppPalette.textSub),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showMonthPicker(context, state),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$monthName $year',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.textMain,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppPalette.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () =>
                    context.read<CalendarCubit>().nextMonth(),
                child: const Icon(Icons.chevron_right,
                    size: 20, color: AppPalette.textSub),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Month / Year Picker
  // ═══════════════════════════════════════════════════════════
  void _showMonthPicker(BuildContext context, CalendarState state) {
    int pickerYear = state.selectedMonth.year;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (builderContext, setSheetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Year row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            setSheetState(() => pickerYear--),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.chevron_left,
                              size: 20, color: AppPalette.textSub),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Text(
                        '$pickerYear',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppPalette.textMain,
                        ),
                      ),
                      const SizedBox(width: 24),
                      GestureDetector(
                        onTap: () =>
                            setSheetState(() => pickerYear++),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.chevron_right,
                              size: 20, color: AppPalette.textSub),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 4×3 month grid
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                    children: List.generate(12, (index) {
                      final month = index + 1;
                      final isSelected =
                          pickerYear == state.selectedMonth.year &&
                              month == state.selectedMonth.month;
                      final now = DateTime.now();
                      final isCurrent =
                          pickerYear == now.year && month == now.month;

                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          context
                              .read<CalendarCubit>()
                              .load(DateTime(pickerYear, month, 1));
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppPalette.primary
                                : isCurrent
                                    ? AppPalette.primary
                                        .withValues(alpha: 0.1)
                                    : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: isCurrent && !isSelected
                                ? Border.all(
                                    color: AppPalette.primary, width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              _monthNames[month].substring(0, 3),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isCurrent
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : isCurrent
                                        ? AppPalette.primary
                                        : AppPalette.textMain,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Project Tabs
  // ═══════════════════════════════════════════════════════════
  Widget _buildProjectTabs() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _projectNames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final name = _projectNames[index];
          final isActive = _selectedProject == name;
          return GestureDetector(
            onTap: () => setState(() => _selectedProject = name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? AppPalette.primary
                    : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: isActive
                    ? null
                    : Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppPalette.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? Colors.white : const Color(0xFF64748B),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Summary
  // ═══════════════════════════════════════════════════════════
  Widget _buildSummaryHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'SUMMARY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppPalette.textSub,
              letterSpacing: 1.2,
            ),
          ),
          Icon(Icons.more_horiz, color: const Color(0xFF9CA3AF), size: 18),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(CalendarState state) {
    final goalPct = (state.monthlyGoalPercent * 100).round();
    final focusHours = state.totalFocusHours;
    final focusDisplay = focusHours >= 1
        ? '${focusHours.toStringAsFixed(0)}h'
        : '${(focusHours * 60).round()}m';
    final avgHours = state.avgDailyFocusHours;
    final avgDisplay = avgHours >= 1
        ? '${avgHours.toStringAsFixed(1)}h'
        : '${(avgHours * 60).round()}m';
    final pctChange = state.percentChangeVsLastMonth;
    final isPositive = pctChange >= 0;

    return SizedBox(
      height: 112,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.none,
        children: [
          _buildSummaryCard(
            icon: Icons.check_circle,
            iconColor: AppPalette.primary,
            iconBgColor: AppPalette.primary.withValues(alpha: 0.1),
            value: '$goalPct%',
            label: 'Monthly Goal',
            progressValue: state.monthlyGoalPercent,
            progressColor: AppPalette.primary,
          ),
          const SizedBox(width: 12),
          _buildSummaryCard(
            icon: Icons.timelapse,
            iconColor: Colors.blue,
            iconBgColor: Colors.blue.withValues(alpha: 0.1),
            value: focusDisplay,
            label: 'Total Focus Time',
            subtitle: pctChange != 0
                ? '${isPositive ? '+' : ''}${pctChange.round()}% vs last month'
                : 'Same as last month',
            subtitleColor: isPositive ? AppPalette.primary : Colors.redAccent,
          ),
          const SizedBox(width: 12),
          _buildSummaryCard(
            icon: Icons.bolt,
            iconColor: Colors.purple,
            iconBgColor: Colors.purple.withValues(alpha: 0.1),
            value: avgDisplay,
            label: 'Avg. Daily Focus',
            subtitle: avgHours >= 2
                ? 'Great consistency!'
                : avgHours > 0
                    ? 'Keep it up!'
                    : 'Start focusing!',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String label,
    double? progressValue,
    Color? progressColor,
    String? subtitle,
    Color? subtitleColor,
  }) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.textMain,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppPalette.textSub,
                ),
              ),
              if (progressValue != null) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    backgroundColor: const Color(0xFFF1F5F9),
                    color: progressColor,
                    minHeight: 6,
                  ),
                ),
              ],
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (subtitleColor != null)
                      Icon(
                        subtitleColor == Colors.redAccent
                            ? Icons.trending_down
                            : Icons.trending_up,
                        size: 12,
                        color: subtitleColor,
                      ),
                    if (subtitleColor != null) const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: subtitleColor ?? AppPalette.textSub,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Tooltip
  // ═══════════════════════════════════════════════════════════
  Widget _buildTooltip() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Tap a date to view its Daily Performance report',
          style: TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Calendar Grid — now dynamic from state
  // ═══════════════════════════════════════════════════════════
  Widget _buildCalendarGrid(BuildContext context, CalendarState state) {
    const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final year = state.selectedMonth.year;
    final month = state.selectedMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;

    // First day of month: weekday (1=Mon ... 7=Sun)
    final firstWeekday = DateTime(year, month, 1).weekday;
    // Number of leading "other month" days
    final leadingBlanks = firstWeekday - 1;

    // Previous month days to show
    final prevMonthDays = DateTime(year, month, 0).day; // last day of prev month
    final leadingDays = List.generate(
      leadingBlanks,
      (i) => _DayData(
        prevMonthDays - leadingBlanks + 1 + i,
        CalendarDayState.otherMonth,
      ),
    );

    // Current month days from state
    final currentDays = List.generate(daysInMonth, (i) {
      final day = i + 1;
      final dayState =
          state.dayStates[day] ?? CalendarDayState.future;
      return _DayData(day, dayState);
    });

    final allDays = [...leadingDays, ...currentDays];

    // Trailing days to fill last row
    final remainder = allDays.length % 7;
    if (remainder > 0) {
      final trailingCount = 7 - remainder;
      allDays.addAll(List.generate(
        trailingCount,
        (i) => _DayData(i + 1, CalendarDayState.otherMonth),
      ));
    }

    return Column(
      children: [
        // Weekday headers
        Row(
          children: weekDays
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppPalette.textSub,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),

        // Day rows
        ...List.generate((allDays.length / 7).ceil(), (rowIndex) {
          final start = rowIndex * 7;
          final end = (start + 7).clamp(0, allDays.length);
          final rowDays = allDays.sublist(start, end);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: List.generate(rowDays.length, (i) {
                final d = rowDays[i];
                final globalIdx = start + i;

                // Compute streak connectors for current month days only
                bool connectLeft = false;
                bool connectRight = false;

                if (d.state == CalendarDayState.streak) {
                  // Check left neighbor
                  if (i > 0 &&
                      (rowDays[i - 1].state == CalendarDayState.streak ||
                          rowDays[i - 1].state ==
                              CalendarDayState.completed)) {
                    connectLeft = true;
                  } else if (i == 0 && globalIdx > 0) {
                    // Wrap from previous row
                    final prevDay = allDays[globalIdx - 1];
                    if (prevDay.state == CalendarDayState.streak) {
                      connectLeft = true;
                    }
                  }

                  // Check right neighbor
                  if (i < rowDays.length - 1 &&
                      (rowDays[i + 1].state == CalendarDayState.streak ||
                          rowDays[i + 1].state ==
                              CalendarDayState.completed)) {
                    connectRight = true;
                  } else if (i == rowDays.length - 1 &&
                      globalIdx + 1 < allDays.length) {
                    final nextDay = allDays[globalIdx + 1];
                    if (nextDay.state == CalendarDayState.streak) {
                      connectRight = true;
                    }
                  }
                }

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: CalendarDayCell(
                      day: d.day,
                      state: d.state,
                      connectLeft: connectLeft,
                      connectRight: connectRight,
                      onTap: d.state != CalendarDayState.otherMonth &&
                              d.state != CalendarDayState.future
                          ? () {
                              final selectedDate = DateTime(
                                state.selectedMonth.year,
                                state.selectedMonth.month,
                                d.day,
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DailyPerformanceScreen(
                                    date: selectedDate,
                                  ),
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Monthly Strategic Insights
  // ═══════════════════════════════════════════════════════════
  Widget _buildInsightsSection(CalendarState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Monthly Strategic Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppPalette.textMain,
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Text(
                'View Report',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildProjectTimeBreakdown(),
        const SizedBox(height: 16),
        const FocusTrendChart(),
      ],
    );
  }

  Widget _buildProjectTimeBreakdown() {
    // Static for now — will be data-driven when project categories exist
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Project Time Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.textMain,
                ),
              ),
              Icon(Icons.more_vert, size: 16, color: AppPalette.textSub),
            ],
          ),
          const SizedBox(height: 16),
          _buildProgressRow('Development', 0.45, Colors.blue),
          const SizedBox(height: 12),
          _buildProgressRow('Design', 0.35, AppPalette.primary),
          const SizedBox(height: 12),
          _buildProgressRow('Personal Growth', 0.20, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildProgressRow(String label, double value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.textSub,
                  ),
                ),
              ],
            ),
            Text(
              '${(value * 100).round()}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppPalette.textMain,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: const Color(0xFFF1F5F9),
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _DayData {
  final int day;
  final CalendarDayState state;

  const _DayData(this.day, this.state);
}

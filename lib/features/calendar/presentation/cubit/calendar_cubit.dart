import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../focus_mode/data/models/focus_session_local_model.dart';
import '../../../focus_mode/data/repositories/focus_session_repository.dart';
import '../../../task/data/datasources/task_local_data_source.dart';
import '../widgets/calendar_day_cell.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  final FocusSessionRepository _focusRepo;
  final TaskLocalDataSource _taskDataSource;

  CalendarCubit({
    required FocusSessionRepository focusRepo,
    required TaskLocalDataSource taskDataSource,
  })  : _focusRepo = focusRepo,
        _taskDataSource = taskDataSource,
        super(const CalendarState());

  /// Load data for the given month (defaults to current month).
  Future<void> load([DateTime? month]) async {
    final target = month ?? state.selectedMonth;

    emit(state.copyWith(
      status: CalendarStatus.loading,
      selectedMonth: target,
    ));

    try {
      final year = target.year;
      final mon = target.month;

      // ── Parallel queries ──
      final sessionsFuture = _focusRepo.getFocusSessionsForMonth(year, mon);
      final focusSecondsFuture = _focusRepo.getMonthlyFocusSeconds(year, mon);
      final prevFocusSecondsFuture = _focusRepo.getMonthlyFocusSeconds(
        mon == 1 ? year - 1 : year,
        mon == 1 ? 12 : mon - 1,
      );
      final taskStatsFuture = _loadMonthlyTaskStats(year, mon);

      final sessionsResult = await sessionsFuture;
      final focusSecondsResult = await focusSecondsFuture;
      final prevFocusSecondsResult = await prevFocusSecondsFuture;
      final taskStats = await taskStatsFuture;

      // ── Extract values ──
      int monthlyFocusSeconds = 0;
      int previousMonthFocusSeconds = 0;
      List<FocusSessionLocal> sessions = [];

      focusSecondsResult.fold((_) {}, (v) => monthlyFocusSeconds = v);
      prevFocusSecondsResult.fold(
          (_) {}, (v) => previousMonthFocusSeconds = v);
      sessionsResult.fold((_) {}, (v) => sessions = v);

      // ── Compute day states ──
      final dayStates = _computeDayStates(
        year: year,
        month: mon,
        sessions: sessions,
        taskStats: taskStats,
      );

      emit(state.copyWith(
        status: CalendarStatus.loaded,
        selectedMonth: target,
        monthlyCompletedTasks: taskStats.totalCompleted,
        monthlyTotalTasks: taskStats.totalAll,
        monthlyFocusSeconds: monthlyFocusSeconds,
        previousMonthFocusSeconds: previousMonthFocusSeconds,
        dayStates: dayStates,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CalendarStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Navigate to the previous month.
  void previousMonth() {
    final current = state.selectedMonth;
    final prev = DateTime(
      current.month == 1 ? current.year - 1 : current.year,
      current.month == 1 ? 12 : current.month - 1,
      1,
    );
    load(prev);
  }

  /// Navigate to the next month.
  void nextMonth() {
    final current = state.selectedMonth;
    final next = DateTime(
      current.month == 12 ? current.year + 1 : current.year,
      current.month == 12 ? 1 : current.month + 1,
      1,
    );
    load(next);
  }

  // ─── Private helpers ──────────────────────────────────────

  /// Gather per-day task stats for the month.
  Future<_MonthlyTaskStats> _loadMonthlyTaskStats(
      int year, int month) async {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    int totalCompleted = 0;
    int totalAll = 0;
    final perDayCompleted = <int, int>{}; // day → completed count

    for (int day = 1; day <= daysInMonth; day++) {
      final dateStr =
          '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
      final completed = await _taskDataSource.getCompletedTasksCount(dateStr);
      final total = await _taskDataSource.getTotalTasksCount(dateStr);
      totalCompleted += completed;
      totalAll += total;
      if (completed > 0) {
        perDayCompleted[day] = completed;
      }
    }

    return _MonthlyTaskStats(
      totalCompleted: totalCompleted,
      totalAll: totalAll,
      perDayCompleted: perDayCompleted,
    );
  }

  /// Compute the visual state for each day of the month.
  Map<int, CalendarDayState> _computeDayStates({
    required int year,
    required int month,
    required List<FocusSessionLocal> sessions,
    required _MonthlyTaskStats taskStats,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(year, month + 1, 0).day;

    // Group focus sessions by day
    final focusByDay = <int, int>{}; // day → total seconds
    for (final s in sessions) {
      final day = s.startedAt.day;
      focusByDay[day] = (focusByDay[day] ?? 0) + s.durationSeconds;
    }

    // Phase 1: Assign raw states (completed / missed / today / future)
    final rawStates = <int, CalendarDayState>{};
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final hasFocus = (focusByDay[day] ?? 0) > 0;
      final hasTasks = taskStats.perDayCompleted.containsKey(day);

      if (date.isAtSameMomentAs(today)) {
        rawStates[day] = CalendarDayState.today;
      } else if (date.isAfter(today)) {
        rawStates[day] = CalendarDayState.future;
      } else if (hasFocus || hasTasks) {
        rawStates[day] = CalendarDayState.completed;
      } else {
        rawStates[day] = CalendarDayState.missed;
      }
    }

    // Phase 2: Detect streaks — 3+ consecutive completed days → streak
    final finalStates = Map<int, CalendarDayState>.from(rawStates);

    int streakStart = -1;
    for (int day = 1; day <= daysInMonth + 1; day++) {
      final isCompleted = day <= daysInMonth &&
          rawStates[day] == CalendarDayState.completed;

      if (isCompleted) {
        if (streakStart < 0) streakStart = day;
      } else {
        // End of potential streak
        if (streakStart > 0) {
          final streakLen = day - streakStart;
          if (streakLen >= 3) {
            // Mark all days in this streak
            for (int d = streakStart; d < day; d++) {
              finalStates[d] = CalendarDayState.streak;
            }
          }
          streakStart = -1;
        }
      }
    }

    return finalStates;
  }
}

class _MonthlyTaskStats {
  final int totalCompleted;
  final int totalAll;
  final Map<int, int> perDayCompleted;

  const _MonthlyTaskStats({
    required this.totalCompleted,
    required this.totalAll,
    required this.perDayCompleted,
  });
}

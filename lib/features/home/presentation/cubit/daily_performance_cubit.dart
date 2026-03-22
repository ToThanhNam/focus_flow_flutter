import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../focus_mode/data/models/focus_session_local_model.dart';
import '../../../focus_mode/data/repositories/focus_session_repository.dart';
import '../../../task/data/datasources/task_local_data_source.dart';
import '../../../task/domain/entities/subtask_entity.dart';
import '../../../task/domain/entities/task_entity.dart';
import 'daily_performance_state.dart';

class DailyPerformanceCubit extends Cubit<DailyPerformanceState> {
  final FocusSessionRepository _focusRepo;
  final TaskLocalDataSource _taskDataSource;

  DailyPerformanceCubit({
    required FocusSessionRepository focusRepo,
    required TaskLocalDataSource taskDataSource,
  })  : _focusRepo = focusRepo,
        _taskDataSource = taskDataSource,
        super(const DailyPerformanceState());

  /// Load all daily performance data from local DB.
  /// If [date] is null, defaults to today.
  Future<void> load([DateTime? date]) async {
    emit(state.copyWith(status: DailyPerformanceStatus.loading));

    try {
      final targetDate = date ?? DateTime.now();
      final startOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final startOfPrevDay = startOfDay.subtract(const Duration(days: 1));

      // Fire all queries in parallel with proper types
      final todayFuture = _focusRepo.getFocusSecondsBetween(startOfDay, endOfDay);
      final yesterdayFuture = _focusRepo.getFocusSecondsBetween(startOfPrevDay, startOfDay);
      final sessionsFuture = _focusRepo.getFocusSessionsBetween(startOfDay, endOfDay);
      final taskStatsFuture = _loadTaskStats(startOfDay);

      final todayResult = await todayFuture;
      final yesterdayResult = await yesterdayFuture;
      final sessionsResult = await sessionsFuture;
      final taskStats = await taskStatsFuture;

      // ── Focus time ──
      int todaySeconds = 0;
      int yesterdaySeconds = 0;
      List<FocusSessionLocal> sessions = [];

      todayResult.fold((_) {}, (v) => todaySeconds = v);
      yesterdayResult.fold((_) {}, (v) => yesterdaySeconds = v);
      sessionsResult.fold((_) {}, (v) => sessions = v);

      final todayHours = todaySeconds / 3600.0;

      // % change vs yesterday
      double percentChange = 0.0;
      if (yesterdaySeconds > 0) {
        percentChange =
            ((todaySeconds - yesterdaySeconds) / yesterdaySeconds) * 100;
      } else if (todaySeconds > 0) {
        percentChange = 100.0;
      }

      // Morning / afternoon split (before/after 12:00)
      int morningSeconds = 0;
      int afternoonSeconds = 0;
      for (final s in sessions) {
        if (s.startedAt.hour < 12) {
          morningSeconds += s.durationSeconds;
        } else {
          afternoonSeconds += s.durationSeconds;
        }
      }


      // ── Tasks ──

      // Motivational text
      final motivational = _motivationalText(todayHours);

      emit(state.copyWith(
        status: DailyPerformanceStatus.loaded,
        todayFocusHours: todayHours,
        percentChange: percentChange,
        motivationalText: motivational,
        completedTasks: taskStats.completed,
        totalTasks: taskStats.total,
        morningFocusSeconds: morningSeconds,
        afternoonFocusSeconds: afternoonSeconds,
        completedTaskList: taskStats.completedList,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DailyPerformanceStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<_TaskStats> _loadTaskStats(DateTime dayStart) async {
    final dateStr =
        '${dayStart.year}-${dayStart.month.toString().padLeft(2, '0')}-${dayStart.day.toString().padLeft(2, '0')}';

    final completed = await _taskDataSource.getCompletedTasksCount(dateStr);
    final total = await _taskDataSource.getTotalTasksCount(dateStr);
    final completedTasks =
        await _taskDataSource.getCompletedTasksForDate(dateStr);

    // Convert TaskLocal → TaskEntity
    final entities = completedTasks.map((t) {
      return TaskEntity(
        id: t.id,
        uuid: t.uuid,
        title: t.title,
        description: t.description,
        notes: t.notes,
        priority: t.priority,
        status: t.status,
        estimatedDrops: t.estimatedDrops,
        completedDrops: t.completedDrops,
        estimatedMinutes: t.estimatedMinutes,
        subtasks: const <SubtaskEntity>[],
      );
    }).toList();

    return _TaskStats(
      completed: completed,
      total: total,
      completedList: entities,
    );
  }

  String _motivationalText(double hours) {
    if (hours <= 0) return "Let's get started!";
    if (hours < 1) return 'Good start today!';
    if (hours < 2) return 'Nice momentum!';
    if (hours < 4) return 'Great progress today!';
    return 'Excellent day!';
  }
}

class _TaskStats {
  final int completed;
  final int total;
  final List<TaskEntity> completedList;

  const _TaskStats({
    required this.completed,
    required this.total,
    required this.completedList,
  });
}

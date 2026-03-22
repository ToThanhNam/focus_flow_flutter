import 'package:equatable/equatable.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';

enum DailyPerformanceStatus { loading, loaded, error }

class DailyPerformanceState extends Equatable {
  final DailyPerformanceStatus status;

  // ── Focus Time Card ──
  final double todayFocusHours;
  final double percentChange; // vs yesterday (+/−)
  final String motivationalText;

  // ── Focus Overview Card ──
  final int completedTasks;
  final int totalTasks;
  final int morningFocusSeconds;
  final int afternoonFocusSeconds;

  // ── Achievements ──
  final List<TaskEntity> completedTaskList;

  // ── Error ──
  final String? errorMessage;

  const DailyPerformanceState({
    this.status = DailyPerformanceStatus.loading,
    this.todayFocusHours = 0.0,
    this.percentChange = 0.0,
    this.motivationalText = '',
    this.completedTasks = 0,
    this.totalTasks = 0,
    this.morningFocusSeconds = 0,
    this.afternoonFocusSeconds = 0,
    this.completedTaskList = const [],
    this.errorMessage,
  });

  double get completionPercent =>
      totalTasks > 0 ? completedTasks / totalTasks : 0.0;

  double get morningFraction {
    final total = morningFocusSeconds + afternoonFocusSeconds;
    return total > 0 ? morningFocusSeconds / total : 0.5;
  }

  double get afternoonFraction {
    final total = morningFocusSeconds + afternoonFocusSeconds;
    return total > 0 ? afternoonFocusSeconds / total : 0.5;
  }

  bool get isMoreProductiveInAfternoon =>
      afternoonFocusSeconds >= morningFocusSeconds;

  DailyPerformanceState copyWith({
    DailyPerformanceStatus? status,
    double? todayFocusHours,
    double? percentChange,
    String? motivationalText,
    int? completedTasks,
    int? totalTasks,
    int? morningFocusSeconds,
    int? afternoonFocusSeconds,
    List<TaskEntity>? completedTaskList,
    String? errorMessage,
  }) {
    return DailyPerformanceState(
      status: status ?? this.status,
      todayFocusHours: todayFocusHours ?? this.todayFocusHours,
      percentChange: percentChange ?? this.percentChange,
      motivationalText: motivationalText ?? this.motivationalText,
      completedTasks: completedTasks ?? this.completedTasks,
      totalTasks: totalTasks ?? this.totalTasks,
      morningFocusSeconds: morningFocusSeconds ?? this.morningFocusSeconds,
      afternoonFocusSeconds:
          afternoonFocusSeconds ?? this.afternoonFocusSeconds,
      completedTaskList: completedTaskList ?? this.completedTaskList,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        todayFocusHours,
        percentChange,
        motivationalText,
        completedTasks,
        totalTasks,
        morningFocusSeconds,
        afternoonFocusSeconds,
        completedTaskList,
        errorMessage,
      ];
}

import 'package:equatable/equatable.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final int completedToday;
  final int totalToday;
  final int streakDays;

  const TaskLoaded({
    required this.tasks,
    this.completedToday = 0,
    this.totalToday = 0,
    this.streakDays = 0,
  });

  @override
  List<Object?> get props => [tasks, completedToday, totalToday, streakDays];
}

class TaskError extends TaskState {
  final String message;

  const TaskError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Emitted briefly after a task is created, to allow UI to show success
class TaskCreated extends TaskState {
  final TaskEntity task;

  const TaskCreated({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Emitted briefly after a task is deleted
class TaskDeleted extends TaskState {}

/// Emitted when a task is marked as completed via quick-done
class TaskCompleted extends TaskState {
  final int taskId;

  const TaskCompleted({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

/// Emitted when all tasks for today have been completed
class AllTasksCompleted extends TaskState {
  final int completedCount;
  final int totalCount;

  const AllTasksCompleted({
    required this.completedCount,
    required this.totalCount,
  });

  @override
  List<Object?> get props => [completedCount, totalCount];
}

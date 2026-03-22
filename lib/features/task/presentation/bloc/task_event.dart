import 'package:equatable/equatable.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// Load tasks, optionally filtered by date
class LoadTasks extends TaskEvent {
  final DateTime? dueDate;

  const LoadTasks({this.dueDate});

  @override
  List<Object?> get props => [dueDate];
}

/// Quick-create a task
class QuickCreateTask extends TaskEvent {
  final String title;
  final int estimatedDrops;
  final String priority;
  final DateTime? dueDate;

  const QuickCreateTask({
    required this.title,
    this.estimatedDrops = 1,
    this.priority = 'LOW',
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, estimatedDrops, priority, dueDate];
}

/// Full-update a task
class UpdateTaskEvent extends TaskEvent {
  final int taskId;
  final String? title;
  final String? description;
  final String? notes;
  final String? priority;
  final String? status;
  final int? estimatedDrops;
  final int? estimatedMinutes;
  final DateTime? dueDate;
  final String? dueTime;

  const UpdateTaskEvent({
    required this.taskId,
    this.title,
    this.description,
    this.notes,
    this.priority,
    this.status,
    this.estimatedDrops,
    this.estimatedMinutes,
    this.dueDate,
    this.dueTime,
  });

  @override
  List<Object?> get props => [
        taskId,
        title,
        description,
        notes,
        priority,
        status,
        estimatedDrops,
        dueDate,
        dueTime,
      ];
}

/// Delete a task
class DeleteTaskEvent extends TaskEvent {
  final int taskId;

  const DeleteTaskEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

/// Toggle a subtask's completion
class ToggleSubtaskEvent extends TaskEvent {
  final int taskId;
  final int subtaskId;
  final bool completed;

  const ToggleSubtaskEvent({
    required this.taskId,
    required this.subtaskId,
    required this.completed,
  });

  @override
  List<Object?> get props => [taskId, subtaskId, completed];
}

/// Mark a task as COMPLETED (quick-done from dashboard)
class CompleteTaskEvent extends TaskEvent {
  final int taskId;

  const CompleteTaskEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

/// Quick-create a subtask under a parent task
class CreateSubtaskEvent extends TaskEvent {
  final int taskId;
  final String title;

  const CreateSubtaskEvent({required this.taskId, required this.title});

  @override
  List<Object?> get props => [taskId, title];
}

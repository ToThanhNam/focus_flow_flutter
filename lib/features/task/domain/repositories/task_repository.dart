import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';

abstract interface class TaskRepository {
  /// Get all tasks, optionally filtered by [dueDate]
  Future<Either<Failure, List<TaskEntity>>> getTasks({DateTime? dueDate});

  /// Get a single task by [id]
  Future<Either<Failure, TaskEntity>> getTaskById(int id);

  /// Create a new task
  Future<Either<Failure, TaskEntity>> createTask({
    required String uuid,
    required String title,
    String? description,
    String? notes,
    String? priority,
    int? estimatedDrops,
    DateTime? dueDate,
    String? dueTime,
  });

  /// Full update of a task
  Future<Either<Failure, TaskEntity>> updateTask({
    required int id,
    String? title,
    String? description,
    String? notes,
    String? priority,
    String? status,
    int? estimatedDrops,
    int? estimatedMinutes,
    DateTime? dueDate,
    String? dueTime,
  });

  /// Delete a task by [id]
  Future<Either<Failure, void>> deleteTask(int id);

  /// Create a subtask under a task
  Future<Either<Failure, SubtaskEntity>> createSubtask({
    required int taskId,
    required String uuid,
    required String title,
    int? sortOrder,
  });

  /// Toggle or update a subtask
  Future<Either<Failure, SubtaskEntity>> updateSubtask({
    required int taskId,
    required int subtaskId,
    String? title,
    bool? completed,
    int? sortOrder,
  });

  /// Delete a subtask
  Future<Either<Failure, void>> deleteSubtask({
    required int taskId,
    required int subtaskId,
  });
}

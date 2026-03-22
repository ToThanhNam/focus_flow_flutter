import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';

class UpdateTask implements UseCase<TaskEntity, UpdateTaskParams> {
  final TaskRepository repository;

  UpdateTask(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(UpdateTaskParams params) {
    return repository.updateTask(
      id: params.id,
      title: params.title,
      description: params.description,
      notes: params.notes,
      priority: params.priority,
      status: params.status,
      estimatedDrops: params.estimatedDrops,
      estimatedMinutes: params.estimatedMinutes,
      dueDate: params.dueDate,
      dueTime: params.dueTime,
    );
  }
}

class UpdateTaskParams {
  final int id;
  final String? title;
  final String? description;
  final String? notes;
  final String? priority;
  final String? status;
  final int? estimatedDrops;
  final int? estimatedMinutes;
  final DateTime? dueDate;
  final String? dueTime;

  UpdateTaskParams({
    required this.id,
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
}

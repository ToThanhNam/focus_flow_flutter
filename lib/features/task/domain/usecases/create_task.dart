import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';

class CreateTask implements UseCase<TaskEntity, CreateTaskParams> {
  final TaskRepository repository;

  CreateTask(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(CreateTaskParams params) {
    return repository.createTask(
      uuid: params.uuid,
      title: params.title,
      description: params.description,
      notes: params.notes,
      priority: params.priority,
      estimatedDrops: params.estimatedDrops,
      dueDate: params.dueDate,
      dueTime: params.dueTime,
    );
  }
}

class CreateTaskParams {
  final String uuid;
  final String title;
  final String? description;
  final String? notes;
  final String? priority;
  final int? estimatedDrops;
  final DateTime? dueDate;
  final String? dueTime;

  CreateTaskParams({
    required this.uuid,
    required this.title,
    this.description,
    this.notes,
    this.priority,
    this.estimatedDrops,
    this.dueDate,
    this.dueTime,
  });
}

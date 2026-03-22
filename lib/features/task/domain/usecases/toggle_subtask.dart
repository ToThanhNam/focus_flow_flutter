import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';

class ToggleSubtask implements UseCase<SubtaskEntity, ToggleSubtaskParams> {
  final TaskRepository repository;

  ToggleSubtask(this.repository);

  @override
  Future<Either<Failure, SubtaskEntity>> call(ToggleSubtaskParams params) {
    return repository.updateSubtask(
      taskId: params.taskId,
      subtaskId: params.subtaskId,
      completed: params.completed,
    );
  }
}

class ToggleSubtaskParams {
  final int taskId;
  final int subtaskId;
  final bool completed;

  ToggleSubtaskParams({
    required this.taskId,
    required this.subtaskId,
    required this.completed,
  });
}

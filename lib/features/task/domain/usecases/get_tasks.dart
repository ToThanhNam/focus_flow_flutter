import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';

class GetTasks implements UseCase<List<TaskEntity>, GetTasksParams> {
  final TaskRepository repository;

  GetTasks(this.repository);

  @override
  Future<Either<Failure, List<TaskEntity>>> call(GetTasksParams params) {
    return repository.getTasks(dueDate: params.dueDate);
  }
}

class GetTasksParams {
  final DateTime? dueDate;

  GetTasksParams({this.dueDate});
}

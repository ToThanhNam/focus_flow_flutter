import 'package:dio/dio.dart';
import 'package:focus_flow_flutter/core/errors/exceptions.dart';
import 'package:focus_flow_flutter/features/task/data/models/subtask_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/task_model.dart';

abstract interface class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks({DateTime? dueDate});
  Future<TaskModel> getTaskById(int id);
  Future<TaskModel> createTask(Map<String, dynamic> body);
  Future<TaskModel> updateTask(int id, Map<String, dynamic> body);
  Future<void> deleteTask(int id);
  Future<SubtaskModel> createSubtask(int taskId, Map<String, dynamic> body);
  Future<SubtaskModel> updateSubtask(
      int taskId, int subtaskId, Map<String, dynamic> body);
  Future<void> deleteSubtask(int taskId, int subtaskId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final Dio dio;

  TaskRemoteDataSourceImpl(this.dio);

  @override
  Future<List<TaskModel>> getTasks({DateTime? dueDate}) async {
    try {
      String url = '/api/v1/tasks';
      if (dueDate != null) {
        final dateStr =
            '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
        url += '?dueDate=$dateStr';
      }
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        final list = response.data as List<dynamic>;
        return list
            .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerException('Failed to fetch tasks');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<TaskModel> getTaskById(int id) async {
    try {
      final response = await dio.get('/api/v1/tasks/$id');
      if (response.statusCode == 200) {
        return TaskModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException('Failed to fetch task');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<TaskModel> createTask(Map<String, dynamic> body) async {
    try {
      final response = await dio.post('/api/v1/tasks', data: body);
      if (response.statusCode == 201) {
        return TaskModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException('Failed to create task');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<TaskModel> updateTask(int id, Map<String, dynamic> body) async {
    try {
      final response = await dio.put('/api/v1/tasks/$id', data: body);
      if (response.statusCode == 200) {
        return TaskModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException('Failed to update task');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    try {
      await dio.delete('/api/v1/tasks/$id');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<SubtaskModel> createSubtask(
      int taskId, Map<String, dynamic> body) async {
    try {
      final response =
          await dio.post('/api/v1/tasks/$taskId/subtasks', data: body);
      if (response.statusCode == 201) {
        return SubtaskModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException('Failed to create subtask');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<SubtaskModel> updateSubtask(
      int taskId, int subtaskId, Map<String, dynamic> body) async {
    try {
      final response = await dio.patch(
          '/api/v1/tasks/$taskId/subtasks/$subtaskId',
          data: body);
      if (response.statusCode == 200) {
        return SubtaskModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException('Failed to update subtask');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  @override
  Future<void> deleteSubtask(int taskId, int subtaskId) async {
    try {
      await dio.delete('/api/v1/tasks/$taskId/subtasks/$subtaskId');
    } on DioException catch (e) {
      throw ServerException(_extractMessage(e));
    }
  }

  String _extractMessage(DioException e) {
    if (e.response?.data != null && e.response!.data is Map) {
      return e.response!.data['message']?.toString() ??
          e.message ??
          'Unknown Error';
    }
    return e.message ?? 'Unknown Error';
  }
}

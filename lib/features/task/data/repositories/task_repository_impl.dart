import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/exceptions.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_local_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_remote_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/models/task_local_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/subtask_local_model.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';

/// Offline-first repository: Isar is source of truth, backend syncs opportunistically.
class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource localDataSource;
  final TaskRemoteDataSource remoteDataSource;

  TaskRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  // ─── Read operations (always from Isar) ──────────────────────

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks({DateTime? dueDate}) async {
    try {
      String? dueDateStr;
      if (dueDate != null) {
        dueDateStr =
            '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
      }

      final localTasks = await localDataSource.getAllTasks(dueDate: dueDateStr);

      // Convert local tasks to entities, attaching subtasks
      final entities = <TaskEntity>[];
      for (final localTask in localTasks) {
        final subtasks = await localDataSource.getSubtasksForTask(localTask.id);
        entities.add(
          localTask.toEntity(
            subtasks: subtasks.map((s) => s.toEntity()).toList(),
          ),
        );
      }

      return Right(entities);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> getTaskById(int id) async {
    try {
      final localTask = await localDataSource.getTaskByLocalId(id);
      if (localTask == null) {
        return Left(Failure('Task not found'));
      }
      final subtasks = await localDataSource.getSubtasksForTask(localTask.id);
      return Right(
        localTask.toEntity(
          subtasks: subtasks.map((s) => s.toEntity()).toList(),
        ),
      );
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Create (local-first) ────────────────────────────────────

  @override
  Future<Either<Failure, TaskEntity>> createTask({
    required String uuid,
    required String title,
    String? description,
    String? notes,
    String? priority,
    int? estimatedDrops,
    DateTime? dueDate,
    String? dueTime,
  }) async {
    try {
      // 1. Write to Isar immediately
      final localTask = TaskLocal()
        ..uuid = uuid
        ..title = title
        ..description = description
        ..notes = notes
        ..priority = priority ?? 'MEDIUM'
        ..status = 'PENDING'
        ..estimatedDrops = estimatedDrops ?? 1
        ..dueDate = dueDate != null
            ? '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}'
            : null
        ..dueTime = dueTime
        ..isSynced = false;

      final saved = await localDataSource.upsertTask(localTask);
      final entity = saved.toEntity();

      // 2. Try backend in background (non-blocking)
      _tryRemoteCreate(saved);

      return Right(entity);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Update (local-first) ────────────────────────────────────

  @override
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
  }) async {
    try {
      // Find the local task — first try by localId, then by remoteId
      TaskLocal? localTask = await localDataSource.getTaskByLocalId(id);
      localTask ??= await _findByRemoteId(id);

      if (localTask == null) {
        return Left(Failure('Task not found'));
      }

      // Apply changes
      if (title != null) localTask.title = title;
      if (description != null) localTask.description = description;
      if (notes != null) localTask.notes = notes;
      if (priority != null) localTask.priority = priority;
      if (status != null) localTask.status = status;
      if (estimatedDrops != null) localTask.estimatedDrops = estimatedDrops;
      if (estimatedMinutes != null) localTask.estimatedMinutes = estimatedMinutes;
      if (dueDate != null) {
        localTask.dueDate =
            '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
      }
      if (dueTime != null) localTask.dueTime = dueTime;

      localTask.isSynced = false;
      final saved = await localDataSource.upsertTask(localTask);

      final subtasks = await localDataSource.getSubtasksForTask(saved.id);
      final entity = saved.toEntity(
        subtasks: subtasks.map((s) => s.toEntity()).toList(),
      );

      // Try backend in background
      _tryRemoteUpdate(saved);

      return Right(entity);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Delete (local-first) ────────────────────────────────────

  @override
  Future<Either<Failure, void>> deleteTask(int id) async {
    try {
      // Find the local task
      TaskLocal? localTask = await localDataSource.getTaskByLocalId(id);
      localTask ??= await _findByRemoteId(id);

      if (localTask == null) {
        return const Right(null); // Already gone
      }

      // Soft-delete locally
      await localDataSource.softDeleteTask(localTask.id);

      // Try backend in background
      _tryRemoteDelete(localTask);

      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Subtask operations (local-first) ────────────────────────

  @override
  Future<Either<Failure, SubtaskEntity>> createSubtask({
    required int taskId,
    required String uuid,
    required String title,
    int? sortOrder,
  }) async {
    try {
      // Find parent task locally
      TaskLocal? parentTask = await localDataSource.getTaskByLocalId(taskId);
      parentTask ??= await _findByRemoteId(taskId);

      if (parentTask == null) {
        return Left(Failure('Parent task not found'));
      }

      final subtask = SubtaskLocal()
        ..uuid = uuid
        ..taskLocalId = parentTask.id
        ..title = title
        ..sortOrder = sortOrder ?? 0
        ..isSynced = false;

      final saved = await localDataSource.upsertSubtask(subtask);
      final entity = saved.toEntity();

      // Try backend in background
      _tryRemoteCreateSubtask(parentTask, saved);

      return Right(entity);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SubtaskEntity>> updateSubtask({
    required int taskId,
    required int subtaskId,
    String? title,
    bool? completed,
    int? sortOrder,
  }) async {
    try {
      // Find parent task
      TaskLocal? parentTask = await localDataSource.getTaskByLocalId(taskId);
      parentTask ??= await _findByRemoteId(taskId);

      if (parentTask == null) {
        return Left(Failure('Parent task not found'));
      }

      // Find subtask — try by localId first
      SubtaskLocal? subtask;
      final subtasks =
          await localDataSource.getSubtasksForTask(parentTask.id);
      subtask = subtasks.where((s) => s.id == subtaskId).firstOrNull;
      subtask ??=
          subtasks.where((s) => s.remoteId == subtaskId).firstOrNull;

      if (subtask == null) {
        return Left(Failure('Subtask not found'));
      }

      if (title != null) subtask.title = title;
      if (completed != null) subtask.isCompleted = completed;
      if (sortOrder != null) subtask.sortOrder = sortOrder;
      subtask.isSynced = false;

      final saved = await localDataSource.upsertSubtask(subtask);
      final entity = saved.toEntity();

      // Try backend in background
      _tryRemoteUpdateSubtask(parentTask, saved);

      return Right(entity);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSubtask({
    required int taskId,
    required int subtaskId,
  }) async {
    try {
      await localDataSource.softDeleteSubtask(subtaskId);

      // Try backend in background
      TaskLocal? parentTask = await localDataSource.getTaskByLocalId(taskId);
      parentTask ??= await _findByRemoteId(taskId);
      if (parentTask?.remoteId != null) {
        // Find the remote subtask ID
        final subtasks =
            await localDataSource.getSubtasksForTask(parentTask!.id);
        final subtask = subtasks
            .where((s) => s.id == subtaskId || s.remoteId == subtaskId)
            .firstOrNull;
        if (subtask?.remoteId != null) {
          _tryRemoteDeleteSubtask(parentTask.remoteId!, subtask!.remoteId!,
              subtask.id);
        }
      }

      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Private helpers: find task by remote ID ─────────────────

  Future<TaskLocal?> _findByRemoteId(int remoteId) async {
    final allTasks = await localDataSource.getAllTasks();
    return allTasks.where((t) => t.remoteId == remoteId).firstOrNull;
  }

  // ─── Private helpers: background sync ────────────────────────

  Future<void> _tryRemoteCreate(TaskLocal localTask) async {
    try {
      final body = <String, dynamic>{
        'uuid': localTask.uuid,
        'title': localTask.title,
        if (localTask.description != null) 'description': localTask.description,
        if (localTask.notes != null) 'notes': localTask.notes,
        'priority': localTask.priority,
        'status': localTask.status,
        'estimatedDrops': localTask.estimatedDrops,
        'completedDrops': localTask.completedDrops,
        if (localTask.dueDate != null) 'dueDate': localTask.dueDate,
        if (localTask.dueTime != null) 'dueTime': localTask.dueTime,
      };
      final remoteTask = await remoteDataSource.createTask(body);
      if (remoteTask.id != null) {
        await localDataSource.markTaskSynced(localTask.id, remoteTask.id!);
      }
    } catch (_) {
      // Offline or error — stays unsynced, will retry later
    }
  }

  Future<void> _tryRemoteUpdate(TaskLocal localTask) async {
    try {
      if (localTask.remoteId == null) return; // Can't update remotely yet
      final body = <String, dynamic>{
        'title': localTask.title,
        if (localTask.description != null) 'description': localTask.description,
        if (localTask.notes != null) 'notes': localTask.notes,
        'priority': localTask.priority,
        'status': localTask.status,
        'estimatedDrops': localTask.estimatedDrops,
        if (localTask.dueDate != null) 'dueDate': localTask.dueDate,
        if (localTask.dueTime != null) 'dueTime': localTask.dueTime,
      };
      await remoteDataSource.updateTask(localTask.remoteId!, body);
      await localDataSource.markTaskSynced(localTask.id, localTask.remoteId!);
    } catch (_) {
      // Will retry during sync
    }
  }

  Future<void> _tryRemoteDelete(TaskLocal localTask) async {
    try {
      if (localTask.remoteId == null) {
        // Never synced — just hard delete locally
        await localDataSource.hardDeleteTask(localTask.id);
        return;
      }
      await remoteDataSource.deleteTask(localTask.remoteId!);
      await localDataSource.hardDeleteTask(localTask.id);
    } catch (_) {
      // Will retry during sync
    }
  }

  Future<void> _tryRemoteCreateSubtask(
      TaskLocal parentTask, SubtaskLocal subtask) async {
    try {
      if (parentTask.remoteId == null) return;
      final body = <String, dynamic>{
        'uuid': subtask.uuid,
        'title': subtask.title,
        if (subtask.sortOrder > 0) 'sortOrder': subtask.sortOrder,
      };
      final remote =
          await remoteDataSource.createSubtask(parentTask.remoteId!, body);
      if (remote.id != null) {
        await localDataSource.markSubtaskSynced(subtask.id, remote.id!);
      }
    } catch (_) {
      // Will retry during sync
    }
  }

  Future<void> _tryRemoteUpdateSubtask(
      TaskLocal parentTask, SubtaskLocal subtask) async {
    try {
      if (parentTask.remoteId == null || subtask.remoteId == null) return;
      final body = <String, dynamic>{
        'title': subtask.title,
        'completed': subtask.isCompleted,
        'sortOrder': subtask.sortOrder,
      };
      await remoteDataSource.updateSubtask(
          parentTask.remoteId!, subtask.remoteId!, body);
      await localDataSource.markSubtaskSynced(subtask.id, subtask.remoteId!);
    } catch (_) {
      // Will retry during sync
    }
  }

  Future<void> _tryRemoteDeleteSubtask(
      int remoteTaskId, int remoteSubtaskId, int localSubtaskId) async {
    try {
      await remoteDataSource.deleteSubtask(remoteTaskId, remoteSubtaskId);
      await localDataSource.hardDeleteSubtask(localSubtaskId);
    } catch (_) {
      // Will retry during sync
    }
  }
}

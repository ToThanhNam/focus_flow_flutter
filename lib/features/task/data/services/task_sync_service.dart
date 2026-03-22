import 'package:focus_flow_flutter/features/task/data/datasources/task_local_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_remote_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/models/task_local_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/subtask_local_model.dart';

/// Service responsible for syncing local Isar tasks with the remote backend.
///
/// Push: Upload unsynced local changes to backend.
/// Pull: Download latest from backend, merge into Isar.
class TaskSyncService {
  final TaskLocalDataSource localDataSource;
  final TaskRemoteDataSource remoteDataSource;

  TaskSyncService({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  /// Full sync: push local changes, then pull remote updates.
  Future<void> fullSync() async {
    await pushSync();
    await pullSync();
  }

  // ─── Push sync: local → remote ───────────────────────────────

  /// Upload all unsynced creates/updates, then process soft-deletes.
  Future<void> pushSync() async {
    await _pushUnsyncedTasks();
    await _pushDeletedTasks();
    await _pushUnsyncedSubtasks();
    await _pushDeletedSubtasks();
  }

  Future<void> _pushUnsyncedTasks() async {
    try {
      final unsyncedTasks = await localDataSource.getUnsyncedTasks();

      for (final localTask in unsyncedTasks) {
        try {
          if (localTask.remoteId == null) {
            // New task — create on backend
            final body = _taskToCreateBody(localTask);
            final remoteTask = await remoteDataSource.createTask(body);
            if (remoteTask.id != null) {
              await localDataSource.markTaskSynced(
                  localTask.id, remoteTask.id!);
              // Safety: if task was modified after initial creation (e.g. marked done),
              // send an immediate update to ensure all fields are in sync
              if (localTask.status != 'PENDING') {
                final updateBody = _taskToUpdateBody(localTask);
                await remoteDataSource.updateTask(remoteTask.id!, updateBody);
              }
            }
          } else {
            // Existing task — update on backend
            final body = _taskToUpdateBody(localTask);
            await remoteDataSource.updateTask(localTask.remoteId!, body);
            await localDataSource.markTaskSynced(
                localTask.id, localTask.remoteId!);
          }
        } catch (_) {
          // Skip this task, will retry on next sync
          continue;
        }
      }
    } catch (_) {
      // Silently fail — will retry later
    }
  }

  Future<void> _pushDeletedTasks() async {
    try {
      final deletedTasks = await localDataSource.getDeletedTasks();

      for (final localTask in deletedTasks) {
        try {
          if (localTask.remoteId != null) {
            await remoteDataSource.deleteTask(localTask.remoteId!);
          }
          // Hard delete locally after backend confirms (or if never synced)
          await localDataSource.hardDeleteTask(localTask.id);
        } catch (_) {
          continue;
        }
      }
    } catch (_) {}
  }

  Future<void> _pushUnsyncedSubtasks() async {
    try {
      final unsyncedSubtasks = await localDataSource.getUnsyncedSubtasks();

      for (final subtask in unsyncedSubtasks) {
        try {
          // Find the parent task's remote ID
          final parentTask =
              await localDataSource.getTaskByLocalId(subtask.taskLocalId);
          if (parentTask == null || parentTask.remoteId == null) continue;

          if (subtask.remoteId == null) {
            final body = <String, dynamic>{
              'uuid': subtask.uuid,
              'title': subtask.title,
              if (subtask.sortOrder > 0) 'sortOrder': subtask.sortOrder,
            };
            final remote = await remoteDataSource.createSubtask(
                parentTask.remoteId!, body);
            if (remote.id != null) {
              await localDataSource.markSubtaskSynced(subtask.id, remote.id!);
            }
          } else {
            final body = <String, dynamic>{
              'title': subtask.title,
              'completed': subtask.isCompleted,
              'sortOrder': subtask.sortOrder,
            };
            await remoteDataSource.updateSubtask(
                parentTask.remoteId!, subtask.remoteId!, body);
            await localDataSource.markSubtaskSynced(
                subtask.id, subtask.remoteId!);
          }
        } catch (_) {
          continue;
        }
      }
    } catch (_) {}
  }

  Future<void> _pushDeletedSubtasks() async {
    try {
      final deletedSubtasks = await localDataSource.getDeletedSubtasks();

      for (final subtask in deletedSubtasks) {
        try {
          if (subtask.remoteId != null) {
            final parentTask =
                await localDataSource.getTaskByLocalId(subtask.taskLocalId);
            if (parentTask?.remoteId != null) {
              await remoteDataSource.deleteSubtask(
                  parentTask!.remoteId!, subtask.remoteId!);
            }
          }
          await localDataSource.hardDeleteSubtask(subtask.id);
        } catch (_) {
          continue;
        }
      }
    } catch (_) {}
  }

  // ─── Pull sync: remote → local ──────────────────────────────

  /// Download all tasks from the backend and merge into Isar.
  /// Uses UUID matching to avoid duplicates. Last-write-wins for conflicts.
  Future<void> pullSync() async {
    try {
      final remoteTasks = await remoteDataSource.getTasks();

      for (final remoteTask in remoteTasks) {
        try {
          // Look for existing local task by UUID
          final existingLocal =
              await localDataSource.getTaskByUuid(remoteTask.uuid);

          if (existingLocal != null) {
            // Task already exists locally — update if remote is newer
            // and if local wasn't modified since last sync
            if (existingLocal.isSynced) {
              // Local hasn't been modified since last sync — safe to overwrite
              _applyRemoteToLocal(existingLocal, remoteTask);
              existingLocal.isSynced = true;
              await localDataSource.upsertTask(existingLocal);

              // Sync subtasks for this task
              await _pullSubtasksForTask(existingLocal, remoteTask);
            }
            // If local has unsynced changes, skip (push will handle it)
          } else {
            // New task from backend — create locally
            final localTask = TaskLocal()
              ..remoteId = remoteTask.id
              ..uuid = remoteTask.uuid
              ..title = remoteTask.title
              ..description = remoteTask.description
              ..notes = remoteTask.notes
              ..priority = remoteTask.priority
              ..status = remoteTask.status
              ..estimatedDrops = remoteTask.estimatedDrops
              ..completedDrops = remoteTask.completedDrops
              ..estimatedMinutes = remoteTask.estimatedMinutes
              ..dueDate = remoteTask.dueDate != null
                  ? '${remoteTask.dueDate!.year}-${remoteTask.dueDate!.month.toString().padLeft(2, '0')}-${remoteTask.dueDate!.day.toString().padLeft(2, '0')}'
                  : null
              ..dueTime = remoteTask.dueTime
              ..isSynced = true
              ..isDeleted = false;

            final savedTask = await localDataSource.upsertTask(localTask);

            // Sync subtasks
            await _pullSubtasksForNewTask(savedTask, remoteTask);
          }
        } catch (_) {
          continue;
        }
      }
    } catch (_) {
      // Pull failed (offline) — not a problem, local data still works
    }
  }

  // ─── Private helpers ─────────────────────────────────────────

  void _applyRemoteToLocal(TaskLocal local, dynamic remote) {
    local
      ..remoteId = remote.id
      ..title = remote.title
      ..description = remote.description
      ..notes = remote.notes
      ..priority = remote.priority
      ..status = remote.status
      ..estimatedDrops = remote.estimatedDrops
      ..completedDrops = remote.completedDrops
      ..estimatedMinutes = remote.estimatedMinutes
      ..dueDate = remote.dueDate != null
          ? '${remote.dueDate!.year}-${remote.dueDate!.month.toString().padLeft(2, '0')}-${remote.dueDate!.day.toString().padLeft(2, '0')}'
          : null
      ..dueTime = remote.dueTime;
  }

  Future<void> _pullSubtasksForTask(
      TaskLocal localTask, dynamic remoteTask) async {
    if (remoteTask.subtasks == null) return;
    for (final remoteSubtask in remoteTask.subtasks) {
      final existingSubtasks =
          await localDataSource.getSubtasksForTask(localTask.id);
      final existing = existingSubtasks
          .where((s) => s.uuid == remoteSubtask.uuid)
          .firstOrNull;

      if (existing != null && existing.isSynced) {
        existing
          ..remoteId = remoteSubtask.id
          ..title = remoteSubtask.title
          ..isCompleted = remoteSubtask.isCompleted
          ..sortOrder = remoteSubtask.sortOrder
          ..isSynced = true;
        await localDataSource.upsertSubtask(existing);
      } else if (existing == null) {
        final subtask = SubtaskLocal()
          ..remoteId = remoteSubtask.id
          ..uuid = remoteSubtask.uuid
          ..taskLocalId = localTask.id
          ..title = remoteSubtask.title
          ..isCompleted = remoteSubtask.isCompleted
          ..sortOrder = remoteSubtask.sortOrder
          ..isSynced = true;
        await localDataSource.upsertSubtask(subtask);
      }
    }
  }

  Future<void> _pullSubtasksForNewTask(
      TaskLocal localTask, dynamic remoteTask) async {
    if (remoteTask.subtasks == null) return;
    for (final remoteSubtask in remoteTask.subtasks) {
      final subtask = SubtaskLocal()
        ..remoteId = remoteSubtask.id
        ..uuid = remoteSubtask.uuid
        ..taskLocalId = localTask.id
        ..title = remoteSubtask.title
        ..isCompleted = remoteSubtask.isCompleted
        ..sortOrder = remoteSubtask.sortOrder
        ..isSynced = true;
      await localDataSource.upsertSubtask(subtask);
    }
  }

  Map<String, dynamic> _taskToCreateBody(TaskLocal task) {
    return <String, dynamic>{
      'uuid': task.uuid,
      'title': task.title,
      if (task.description != null) 'description': task.description,
      if (task.notes != null) 'notes': task.notes,
      'priority': task.priority,
      'status': task.status,
      'estimatedDrops': task.estimatedDrops,
      'completedDrops': task.completedDrops,
      if (task.dueDate != null) 'dueDate': task.dueDate,
      if (task.dueTime != null) 'dueTime': task.dueTime,
    };
  }

  Map<String, dynamic> _taskToUpdateBody(TaskLocal task) {
    return <String, dynamic>{
      'title': task.title,
      if (task.description != null) 'description': task.description,
      if (task.notes != null) 'notes': task.notes,
      'priority': task.priority,
      'status': task.status,
      'estimatedDrops': task.estimatedDrops,
      if (task.dueDate != null) 'dueDate': task.dueDate,
      if (task.dueTime != null) 'dueTime': task.dueTime,
    };
  }
}

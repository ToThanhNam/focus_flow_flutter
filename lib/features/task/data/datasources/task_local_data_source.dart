import 'package:isar_community/isar.dart';
import 'package:focus_flow_flutter/features/task/data/models/task_local_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/subtask_local_model.dart';

/// Data source for local Isar DB operations on tasks and subtasks.
abstract class TaskLocalDataSource {
  // ─── Task operations ─────────────────────────────────────────
  Future<List<TaskLocal>> getAllTasks({String? dueDate});
  Future<TaskLocal?> getTaskByLocalId(int localId);
  Future<TaskLocal?> getTaskByUuid(String uuid);
  Future<TaskLocal> upsertTask(TaskLocal task);
  Future<void> softDeleteTask(int localId);
  Future<List<TaskLocal>> getUnsyncedTasks();
  Future<List<TaskLocal>> getDeletedTasks();
  Future<void> markTaskSynced(int localId, int remoteId);
  Future<void> hardDeleteTask(int localId);

  // ─── Stats queries ─────────────────────────────────────────
  Future<int> getCompletedTasksCount(String dueDate);
  Future<int> getTotalTasksCount(String dueDate);
  Future<List<TaskLocal>> getCompletedTasksForDate(String dueDate);
  Future<int> getStreakDays();

  // ─── Subtask operations ──────────────────────────────────────
  Future<List<SubtaskLocal>> getSubtasksForTask(int taskLocalId);
  Future<SubtaskLocal> upsertSubtask(SubtaskLocal subtask);
  Future<void> softDeleteSubtask(int localId);
  Future<List<SubtaskLocal>> getUnsyncedSubtasks();
  Future<List<SubtaskLocal>> getDeletedSubtasks();
  Future<void> markSubtaskSynced(int localId, int remoteId);
  Future<void> hardDeleteSubtask(int localId);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Isar _isar;

  TaskLocalDataSourceImpl(this._isar);

  // ─── Task operations ─────────────────────────────────────────

  @override
  Future<List<TaskLocal>> getAllTasks({String? dueDate}) async {
    if (dueDate != null) {
      return _isar.taskLocals
          .filter()
          .isDeletedEqualTo(false)
          .not()
          .statusEqualTo('COMPLETED')
          .dueDateEqualTo(dueDate)
          .sortByDueTime()
          .findAll();
    }
    return _isar.taskLocals
        .filter()
        .isDeletedEqualTo(false)
        .not()
        .statusEqualTo('COMPLETED')
        .sortByLastModifiedAt()
        .findAll();
  }

  @override
  Future<TaskLocal?> getTaskByLocalId(int localId) async {
    return _isar.taskLocals.get(localId);
  }

  @override
  Future<TaskLocal?> getTaskByUuid(String uuid) async {
    return _isar.taskLocals.filter().uuidEqualTo(uuid).findFirst();
  }

  @override
  Future<TaskLocal> upsertTask(TaskLocal task) async {
    task.lastModifiedAt = DateTime.now();
    await _isar.writeTxn(() async {
      task.id = await _isar.taskLocals.put(task);
    });
    return task;
  }

  @override
  Future<void> softDeleteTask(int localId) async {
    await _isar.writeTxn(() async {
      final task = await _isar.taskLocals.get(localId);
      if (task != null) {
        task
          ..isDeleted = true
          ..isSynced = false
          ..lastModifiedAt = DateTime.now();
        await _isar.taskLocals.put(task);
      }
    });
  }

  @override
  Future<List<TaskLocal>> getUnsyncedTasks() async {
    return _isar.taskLocals
        .filter()
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();
  }

  @override
  Future<List<TaskLocal>> getDeletedTasks() async {
    return _isar.taskLocals
        .filter()
        .isDeletedEqualTo(true)
        .findAll();
  }

  @override
  Future<void> markTaskSynced(int localId, int remoteId) async {
    await _isar.writeTxn(() async {
      final task = await _isar.taskLocals.get(localId);
      if (task != null) {
        task
          ..remoteId = remoteId
          ..isSynced = true;
        await _isar.taskLocals.put(task);
      }
    });
  }

  @override
  Future<void> hardDeleteTask(int localId) async {
    await _isar.writeTxn(() async {
      // Also delete associated subtasks
      final subtasks = await _isar.subtaskLocals
          .filter()
          .taskLocalIdEqualTo(localId)
          .findAll();
      for (final subtask in subtasks) {
        await _isar.subtaskLocals.delete(subtask.id);
      }
      await _isar.taskLocals.delete(localId);
    });
  }

  // ─── Stats queries ─────────────────────────────────────────

  @override
  Future<int> getCompletedTasksCount(String dueDate) async {
    return _isar.taskLocals
        .filter()
        .isDeletedEqualTo(false)
        .statusEqualTo('COMPLETED')
        .dueDateEqualTo(dueDate)
        .count();
  }

  @override
  Future<int> getTotalTasksCount(String dueDate) async {
    return _isar.taskLocals
        .filter()
        .isDeletedEqualTo(false)
        .dueDateEqualTo(dueDate)
        .count();
  }

  @override
  Future<List<TaskLocal>> getCompletedTasksForDate(String dueDate) async {
    return _isar.taskLocals
        .filter()
        .isDeletedEqualTo(false)
        .statusEqualTo('COMPLETED')
        .dueDateEqualTo(dueDate)
        .findAll();
  }

  @override
  Future<int> getStreakDays() async {
    int streak = 0;
    DateTime day = DateTime.now();
    while (true) {
      final dateStr =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      final completed = await getCompletedTasksCount(dateStr);
      if (completed > 0) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  // ─── Subtask operations ──────────────────────────────────────

  @override
  Future<List<SubtaskLocal>> getSubtasksForTask(int taskLocalId) async {
    return _isar.subtaskLocals
        .filter()
        .taskLocalIdEqualTo(taskLocalId)
        .isDeletedEqualTo(false)
        .sortBySortOrder()
        .findAll();
  }

  @override
  Future<SubtaskLocal> upsertSubtask(SubtaskLocal subtask) async {
    subtask.lastModifiedAt = DateTime.now();
    await _isar.writeTxn(() async {
      subtask.id = await _isar.subtaskLocals.put(subtask);
    });
    return subtask;
  }

  @override
  Future<void> softDeleteSubtask(int localId) async {
    await _isar.writeTxn(() async {
      final subtask = await _isar.subtaskLocals.get(localId);
      if (subtask != null) {
        subtask
          ..isDeleted = true
          ..isSynced = false
          ..lastModifiedAt = DateTime.now();
        await _isar.subtaskLocals.put(subtask);
      }
    });
  }

  @override
  Future<List<SubtaskLocal>> getUnsyncedSubtasks() async {
    return _isar.subtaskLocals
        .filter()
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();
  }

  @override
  Future<List<SubtaskLocal>> getDeletedSubtasks() async {
    return _isar.subtaskLocals
        .filter()
        .isDeletedEqualTo(true)
        .findAll();
  }

  @override
  Future<void> markSubtaskSynced(int localId, int remoteId) async {
    await _isar.writeTxn(() async {
      final subtask = await _isar.subtaskLocals.get(localId);
      if (subtask != null) {
        subtask
          ..remoteId = remoteId
          ..isSynced = true;
        await _isar.subtaskLocals.put(subtask);
      }
    });
  }

  @override
  Future<void> hardDeleteSubtask(int localId) async {
    await _isar.writeTxn(() async {
      await _isar.subtaskLocals.delete(localId);
    });
  }
}

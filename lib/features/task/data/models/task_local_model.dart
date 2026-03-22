import 'package:isar_community/isar.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';

part 'task_local_model.g.dart';

@Collection()
class TaskLocal {
  Id id = Isar.autoIncrement;

  /// Backend ID (null until synced successfully)
  int? remoteId;

  /// Client-generated UUID for cross-device matching
  late String uuid;

  late String title;

  String? description;

  String? notes;

  /// HIGH, MEDIUM, LOW
  String priority = 'MEDIUM';

  /// PENDING, IN_PROGRESS, COMPLETED
  String status = 'PENDING';

  int estimatedDrops = 1;

  int completedDrops = 0;

  int? estimatedMinutes;

  /// Stored as ISO date string "yyyy-MM-dd" for Isar compatibility
  String? dueDate;

  /// "HH:mm" format
  String? dueTime;

  /// Whether this record has been synced to the backend
  bool isSynced = false;

  /// Soft-delete flag — marked true locally, synced to backend later
  bool isDeleted = false;

  /// Timestamp of last local modification (for conflict resolution)
  DateTime lastModifiedAt = DateTime.now();

  /// Convert to domain entity
  TaskEntity toEntity({List<SubtaskEntity> subtasks = const []}) {
    return TaskEntity(
      id: remoteId ?? id,
      uuid: uuid,
      title: title,
      description: description,
      notes: notes,
      priority: priority,
      status: status,
      estimatedDrops: estimatedDrops,
      completedDrops: completedDrops,
      estimatedMinutes: estimatedMinutes,
      dueDate: dueDate != null ? DateTime.parse(dueDate!) : null,
      dueTime: dueTime,
      subtasks: subtasks,
    );
  }
}

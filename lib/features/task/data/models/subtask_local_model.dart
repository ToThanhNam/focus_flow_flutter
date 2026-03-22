import 'package:isar_community/isar.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';

part 'subtask_local_model.g.dart';

@Collection()
class SubtaskLocal {
  Id id = Isar.autoIncrement;

  /// Backend ID (null until synced successfully)
  int? remoteId;

  /// Client-generated UUID for cross-device matching
  late String uuid;

  /// Local Isar ID of the parent TaskLocal
  late int taskLocalId;

  late String title;

  bool isCompleted = false;

  int sortOrder = 0;

  /// Whether this record has been synced to the backend
  bool isSynced = false;

  /// Soft-delete flag
  bool isDeleted = false;

  /// Timestamp of last local modification
  DateTime lastModifiedAt = DateTime.now();

  /// Convert to domain entity
  SubtaskEntity toEntity() {
    return SubtaskEntity(
      id: remoteId ?? id,
      uuid: uuid,
      title: title,
      isCompleted: isCompleted,
      sortOrder: sortOrder,
    );
  }
}

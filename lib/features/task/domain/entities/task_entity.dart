import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';

class TaskEntity {
  final int? id;
  final String uuid;
  final String title;
  final String? description;
  final String? notes;
  final String priority; // HIGH, MEDIUM, LOW
  final String status; // PENDING, IN_PROGRESS, COMPLETED
  final int estimatedDrops;
  final int completedDrops;
  final int? estimatedMinutes;
  final DateTime? dueDate;
  final String? dueTime; // "HH:mm" format
  final List<SubtaskEntity> subtasks;

  const TaskEntity({
    this.id,
    required this.uuid,
    required this.title,
    this.description,
    this.notes,
    this.priority = 'MEDIUM',
    this.status = 'PENDING',
    this.estimatedDrops = 1,
    this.completedDrops = 0,
    this.estimatedMinutes,
    this.dueDate,
    this.dueTime,
    this.subtasks = const [],
  });

  double get progress =>
      estimatedDrops > 0 ? completedDrops / estimatedDrops : 0.0;

  TaskEntity copyWith({
    int? id,
    String? uuid,
    String? title,
    String? description,
    String? notes,
    String? priority,
    String? status,
    int? estimatedDrops,
    int? completedDrops,
    int? estimatedMinutes,
    DateTime? dueDate,
    String? dueTime,
    List<SubtaskEntity>? subtasks,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      estimatedDrops: estimatedDrops ?? this.estimatedDrops,
      completedDrops: completedDrops ?? this.completedDrops,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}

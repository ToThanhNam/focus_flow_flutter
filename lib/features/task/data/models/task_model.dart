import 'package:focus_flow_flutter/features/task/data/models/subtask_model.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    super.id,
    required super.uuid,
    required super.title,
    super.description,
    super.notes,
    super.priority,
    super.status,
    super.estimatedDrops,
    super.completedDrops,
    super.estimatedMinutes,
    super.dueDate,
    super.dueTime,
    super.subtasks,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int?,
      uuid: json['uuid'] as String? ?? '',
      title: json['title'] as String,
      description: json['description'] as String?,
      notes: json['notes'] as String?,
      priority: json['priority'] as String? ?? 'MEDIUM',
      status: json['status'] as String? ?? 'PENDING',
      estimatedDrops: json['estimatedDrops'] as int? ?? 1,
      completedDrops: json['completedDrops'] as int? ?? 0,
      estimatedMinutes: json['estimatedMinutes'] as int?,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      dueTime: json['dueTime'] as String?,
      subtasks: (json['subtasks'] as List<dynamic>?)
              ?.map((s) => SubtaskModel.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'uuid': uuid,
      'title': title,
      if (description != null) 'description': description,
      if (notes != null) 'notes': notes,
      'priority': priority,
      'status': status,
      'estimatedDrops': estimatedDrops,
      'completedDrops': completedDrops,
      if (estimatedMinutes != null) 'estimatedMinutes': estimatedMinutes,
      if (dueDate != null)
        'dueDate':
            '${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}',
      if (dueTime != null) 'dueTime': dueTime,
    };
  }
}

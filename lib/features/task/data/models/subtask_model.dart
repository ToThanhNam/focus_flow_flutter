import 'package:focus_flow_flutter/features/task/domain/entities/subtask_entity.dart';

class SubtaskModel extends SubtaskEntity {
  const SubtaskModel({
    super.id,
    required super.uuid,
    required super.title,
    super.isCompleted,
    super.sortOrder,
  });

  factory SubtaskModel.fromJson(Map<String, dynamic> json) {
    return SubtaskModel(
      id: json['id'] as int?,
      uuid: json['uuid'] as String,
      title: json['title'] as String,
      isCompleted: json['completed'] as bool? ?? false,
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'uuid': uuid,
      'title': title,
      'completed': isCompleted,
      'sortOrder': sortOrder,
    };
  }
}

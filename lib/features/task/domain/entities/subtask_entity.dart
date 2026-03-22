class SubtaskEntity {
  final int? id;
  final String uuid;
  final String title;
  final bool isCompleted;
  final int sortOrder;

  const SubtaskEntity({
    this.id,
    required this.uuid,
    required this.title,
    this.isCompleted = false,
    this.sortOrder = 0,
  });

  SubtaskEntity copyWith({
    int? id,
    String? uuid,
    String? title,
    bool? isCompleted,
    int? sortOrder,
  }) {
    return SubtaskEntity(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

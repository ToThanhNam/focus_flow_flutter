import 'package:uuid/uuid.dart';

/// A single distraction captured during a focus session.
/// Lives in-memory only — resets when the session ends.
class DistractionItem {
  final String id;
  final String text;
  final bool isDone;
  final DateTime createdAt;

  DistractionItem({
    String? id,
    required this.text,
    this.isDone = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  DistractionItem copyWith({bool? isDone}) {
    return DistractionItem(
      id: id,
      text: text,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }
}

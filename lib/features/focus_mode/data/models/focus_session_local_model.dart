import 'package:isar_community/isar.dart';

part 'focus_session_local_model.g.dart';

@Collection()
class FocusSessionLocal {
  Id id = Isar.autoIncrement;

  /// Backend ID (null until synced successfully)
  int? remoteId;

  /// Associated task ID (nullable for general focus sessions)
  int? taskId;

  /// Actual focused seconds (updated on end/finish-early)
  int durationSeconds = 0;

  /// When the session was started
  DateTime startedAt = DateTime.now();

  /// When the session ended (null while still active)
  DateTime? endedAt;

  /// 'focus', 'shortBreak', 'longBreak'
  String phase = 'focus';

  /// 1-based session number within the Pomodoro cycle
  int sessionNumber = 1;

  /// Whether this record has been synced to the backend
  bool isSynced = false;

  /// Whether the session has been completed (timer reached 0 or finish-early)
  bool isCompleted = false;
}

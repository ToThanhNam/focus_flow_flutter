import 'package:isar_community/isar.dart';
import '../models/focus_session_local_model.dart';

/// Data source for local Isar DB operations on focus sessions.
abstract class FocusSessionLocalDataSource {
  /// Create a new session record in the local DB.
  Future<FocusSessionLocal> createSession({
    int? taskId,
    required String phase,
    required int sessionNumber,
  });

  /// Mark a session as completed and record its duration.
  Future<void> completeSession(int localId, int durationSeconds);

  /// Get all sessions that haven't been synced to the backend.
  Future<List<FocusSessionLocal>> getUnsyncedSessions();

  /// Mark a session as synced with the given backend (remote) ID.
  Future<void> markSynced(int localId, int remoteId);

  /// Get total focused seconds for today (only completed focus phases).
  Future<int> getTodayFocusSeconds();

  /// Get all completed focus sessions for today (for morning/afternoon split).
  Future<List<FocusSessionLocal>> getTodayFocusSessions();

  /// Get total focused seconds between [start] (inclusive) and [end] (exclusive).
  Future<int> getFocusSecondsBetween(DateTime start, DateTime end);

  /// Get all completed focus sessions in a given month (for per-day breakdown).
  Future<List<FocusSessionLocal>> getFocusSessionsForMonth(int year, int month);

  /// Get completed focus sessions between [start] (inclusive) and [end] (exclusive).
  Future<List<FocusSessionLocal>> focusSessionsBetween(DateTime start, DateTime end);
}

class FocusSessionLocalDataSourceImpl implements FocusSessionLocalDataSource {
  final Isar _isar;

  FocusSessionLocalDataSourceImpl(this._isar);

  @override
  Future<FocusSessionLocal> createSession({
    int? taskId,
    required String phase,
    required int sessionNumber,
  }) async {
    final session = FocusSessionLocal()
      ..taskId = taskId
      ..phase = phase
      ..sessionNumber = sessionNumber
      ..startedAt = DateTime.now()
      ..isSynced = false
      ..isCompleted = false
      ..durationSeconds = 0;

    await _isar.writeTxn(() async {
      session.id = await _isar.focusSessionLocals.put(session);
    });

    return session;
  }

  @override
  Future<void> completeSession(int localId, int durationSeconds) async {
    await _isar.writeTxn(() async {
      final session = await _isar.focusSessionLocals.get(localId);
      if (session != null) {
        session
          ..durationSeconds = durationSeconds
          ..endedAt = DateTime.now()
          ..isCompleted = true;
        await _isar.focusSessionLocals.put(session);
      }
    });
  }

  @override
  Future<List<FocusSessionLocal>> getUnsyncedSessions() async {
    return _isar.focusSessionLocals
        .filter()
        .isSyncedEqualTo(false)
        .isCompletedEqualTo(true)
        .findAll();
  }

  @override
  Future<void> markSynced(int localId, int remoteId) async {
    await _isar.writeTxn(() async {
      final session = await _isar.focusSessionLocals.get(localId);
      if (session != null) {
        session
          ..remoteId = remoteId
          ..isSynced = true;
        await _isar.focusSessionLocals.put(session);
      }
    });
  }

  @override
  Future<int> getTodayFocusSeconds() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getFocusSecondsBetween(startOfDay, endOfDay);
  }

  @override
  Future<List<FocusSessionLocal>> getTodayFocusSessions() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _isar.focusSessionLocals
        .filter()
        .phaseEqualTo('focus')
        .isCompletedEqualTo(true)
        .startedAtBetween(startOfDay, endOfDay)
        .findAll();
  }

  @override
  Future<int> getFocusSecondsBetween(DateTime start, DateTime end) async {
    final sessions = await _isar.focusSessionLocals
        .filter()
        .phaseEqualTo('focus')
        .isCompletedEqualTo(true)
        .startedAtBetween(start, end)
        .findAll();

    return sessions.fold<int>(
      0,
      (sum, session) => sum + session.durationSeconds,
    );
  }

  @override
  Future<List<FocusSessionLocal>> getFocusSessionsForMonth(
      int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1); // first day of next month

    return _isar.focusSessionLocals
        .filter()
        .phaseEqualTo('focus')
        .isCompletedEqualTo(true)
        .startedAtBetween(start, end)
        .findAll();
  }

  @override
  Future<List<FocusSessionLocal>> focusSessionsBetween(
      DateTime start, DateTime end) async {
    return _isar.focusSessionLocals
        .filter()
        .phaseEqualTo('focus')
        .isCompletedEqualTo(true)
        .startedAtBetween(start, end)
        .findAll();
  }
}

import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import '../datasources/focus_session_local_data_source.dart';
import '../datasources/focus_session_remote_data_source.dart';
import '../models/focus_session_local_model.dart';

/// Offline-first repository: Isar is source of truth, backend syncs opportunistically.
class FocusSessionRepository {
  final FocusSessionLocalDataSource _localDataSource;
  final FocusSessionRemoteDataSource _remoteDataSource;

  FocusSessionRepository({
    required FocusSessionLocalDataSource localDataSource,
    required FocusSessionRemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  /// Start a focus session:
  /// 1. Save to Isar immediately (always succeeds)
  /// 2. Try the backend — if success, mark synced; if fail, queue for later
  Future<Either<Failure, FocusSessionLocal>> startSession({
    int? taskId,
    required String phase,
    required int sessionNumber,
  }) async {
    try {
      // 1. Write to local DB immediately
      final localSession = await _localDataSource.createSession(
        taskId: taskId,
        phase: phase,
        sessionNumber: sessionNumber,
      );

      // 2. Try remote in the background — don't block on failure
      _tryRemoteStart(localSession);

      return Right(localSession);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// End a focus session:
  /// 1. Update Isar with duration and completion status
  /// 2. Try the backend
  Future<Either<Failure, void>> endSession(
    int localId,
    int durationSeconds,
  ) async {
    try {
      // 1. Update local DB
      await _localDataSource.completeSession(localId, durationSeconds);

      // 2. Try remote sync (non-blocking)
      _tryRemoteEnd(localId);

      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get today's total focused seconds from local DB.
  Future<Either<Failure, int>> getTodayFocusSeconds() async {
    try {
      final seconds = await _localDataSource.getTodayFocusSeconds();
      return Right(seconds);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get yesterday's total focused seconds from local DB.
  Future<Either<Failure, int>> getYesterdayFocusSeconds() async {
    try {
      final now = DateTime.now();
      final startOfYesterday = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1));
      final endOfYesterday = DateTime(now.year, now.month, now.day);
      final seconds = await _localDataSource.getFocusSecondsBetween(
        startOfYesterday,
        endOfYesterday,
      );
      return Right(seconds);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get today's completed focus sessions (for morning/afternoon analysis).
  Future<Either<Failure, List<FocusSessionLocal>>> getTodayFocusSessions() async {
    try {
      final sessions = await _localDataSource.getTodayFocusSessions();
      return Right(sessions);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get total focused seconds between [start] (inclusive) and [end] (exclusive).
  Future<Either<Failure, int>> getFocusSecondsBetween(
      DateTime start, DateTime end) async {
    try {
      final seconds =
          await _localDataSource.getFocusSecondsBetween(start, end);
      return Right(seconds);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get completed focus sessions between [start] and [end].
  Future<Either<Failure, List<FocusSessionLocal>>> getFocusSessionsBetween(
      DateTime start, DateTime end) async {
    try {
      final sessions = await _localDataSource.focusSessionsBetween(start, end);
      return Right(sessions);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get all completed focus sessions for a given month.
  Future<Either<Failure, List<FocusSessionLocal>>> getFocusSessionsForMonth(
      int year, int month) async {
    try {
      final sessions =
          await _localDataSource.getFocusSessionsForMonth(year, month);
      return Right(sessions);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Get total focused seconds for a given month.
  Future<Either<Failure, int>> getMonthlyFocusSeconds(
      int year, int month) async {
    try {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 1);
      final seconds =
          await _localDataSource.getFocusSecondsBetween(start, end);
      return Right(seconds);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  /// Sync all pending (unsynced, completed) sessions to the backend.
  /// Called on app startup and when connectivity changes.
  Future<void> syncPendingSessions() async {
    try {
      final unsyncedSessions = await _localDataSource.getUnsyncedSessions();

      for (final session in unsyncedSessions) {
        try {
          // Start on remote
          final response = await _remoteDataSource.startSession(
            taskId: session.taskId,
          );
          final remoteId = response['id'] as int;

          // End on remote (session is already completed locally)
          await _remoteDataSource.endSession(remoteId);

          // Mark as synced
          await _localDataSource.markSynced(session.id, remoteId);
        } catch (_) {
          // Skip this session, will retry on next sync
          continue;
        }
      }
    } catch (_) {
      // Silently fail — will retry later
    }
  }

  // ─── Private sync helpers ──────────────────────────────────────

  Future<void> _tryRemoteStart(FocusSessionLocal localSession) async {
    try {
      final response = await _remoteDataSource.startSession(
        taskId: localSession.taskId,
      );
      final remoteId = response['id'] as int;
      await _localDataSource.markSynced(localSession.id, remoteId);
    } catch (_) {
      // Offline or error — session stays unsynced, will retry later
    }
  }

  Future<void> _tryRemoteEnd(int localId) async {
    try {
      final sessions = await _localDataSource.getUnsyncedSessions();
      final session = sessions.where((s) => s.id == localId).firstOrNull;

      // Only try remote end if session was already synced (has a remoteId)
      if (session?.remoteId != null) {
        await _remoteDataSource.endSession(session!.remoteId!);
        await _localDataSource.markSynced(localId, session.remoteId!);
      }
    } catch (_) {
      // Will retry during syncPendingSessions
    }
  }
}

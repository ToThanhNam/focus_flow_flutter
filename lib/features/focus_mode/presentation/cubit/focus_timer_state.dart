import 'package:equatable/equatable.dart';

import '../../domain/entities/distraction_item.dart';

/// The current phase of the Pomodoro cycle.
enum TimerPhase { focus, shortBreak, longBreak }

/// The current status of the countdown timer.
enum TimerStatus { initial, running, paused, finished }

class FocusTimerState extends Equatable {
  /// Current Pomodoro phase.
  final TimerPhase phase;

  /// Current timer status.
  final TimerStatus status;

  /// Total seconds for the current phase (e.g. 1500 for 25 min).
  final int totalSeconds;

  /// Remaining seconds in the countdown.
  final int remainingSeconds;

  /// 1-based session number within the Pomodoro cycle.
  final int currentSession;

  /// Total number of focus sessions before a long break (default 4).
  final int totalSessions;

  /// Accumulated focused seconds across all completed focus phases.
  final int totalFocusedSeconds;

  /// Local Isar session ID (for the current active session).
  final int? localSessionId;

  /// Error message, if any.
  final String? errorMessage;

  /// User-chosen focus duration in minutes (persists across phase transitions).
  final int customFocusDurationMinutes;

  /// In-memory distraction items for the current session.
  final List<DistractionItem> distractions;

  const FocusTimerState({
    this.phase = TimerPhase.focus,
    this.status = TimerStatus.initial,
    this.totalSeconds = 25 * 60, // 1500s = 25 min
    this.remainingSeconds = 25 * 60,
    this.currentSession = 1,
    this.totalSessions = 4,
    this.totalFocusedSeconds = 0,
    this.localSessionId,
    this.errorMessage,
    this.customFocusDurationMinutes = 25,
    this.distractions = const [],
  });

  /// Progress for the ring painter (0.0 = just started, 1.0 = done).
  double get progress =>
      totalSeconds > 0 ? 1.0 - (remainingSeconds / totalSeconds) : 0.0;

  /// Formatted mm:ss string for the timer display.
  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Human-readable phase label.
  String get phaseLabel {
    switch (phase) {
      case TimerPhase.focus:
        return 'Focus';
      case TimerPhase.shortBreak:
        return 'Short Break';
      case TimerPhase.longBreak:
        return 'Long Break';
    }
  }

  /// Formatted total focused time string (e.g. "23m", "1h 5m").
  String get formattedTotalFocused {
    final totalMinutes = totalFocusedSeconds ~/ 60;
    if (totalMinutes < 60) {
      return '${totalMinutes}m';
    }
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }

  FocusTimerState copyWith({
    TimerPhase? phase,
    TimerStatus? status,
    int? totalSeconds,
    int? remainingSeconds,
    int? currentSession,
    int? totalSessions,
    int? totalFocusedSeconds,
    int? localSessionId,
    String? errorMessage,
    int? customFocusDurationMinutes,
    List<DistractionItem>? distractions,
    bool clearError = false,
    bool clearSessionId = false,
    bool clearDistractions = false,
  }) {
    return FocusTimerState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      currentSession: currentSession ?? this.currentSession,
      totalSessions: totalSessions ?? this.totalSessions,
      totalFocusedSeconds: totalFocusedSeconds ?? this.totalFocusedSeconds,
      localSessionId:
          clearSessionId ? null : (localSessionId ?? this.localSessionId),
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
      customFocusDurationMinutes:
          customFocusDurationMinutes ?? this.customFocusDurationMinutes,
      distractions:
          clearDistractions ? const [] : (distractions ?? this.distractions),
    );
  }

  @override
  List<Object?> get props => [
        phase,
        status,
        totalSeconds,
        remainingSeconds,
        currentSession,
        totalSessions,
        totalFocusedSeconds,
        localSessionId,
        errorMessage,
        customFocusDurationMinutes,
        distractions,
      ];
}

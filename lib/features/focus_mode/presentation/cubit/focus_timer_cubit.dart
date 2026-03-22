import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/focus_session_repository.dart';
import '../../domain/entities/distraction_item.dart';
import '../services/timer_sound_service.dart';
import 'focus_timer_state.dart';

/// Manages the Pomodoro timer lifecycle with:
/// - DateTime-based accuracy (survives app backgrounding)
/// - Offline-first session persistence via [FocusSessionRepository]
/// - Finish-early support for manual task completion
class FocusTimerCubit extends Cubit<FocusTimerState>
    with WidgetsBindingObserver {
  final FocusSessionRepository _repository;
  final int? _taskId;
  final TimerSoundService _soundService = TimerSoundService();

  Timer? _timer;

  /// Absolute time when the current phase started (for focus-second accounting).
  DateTime? _phaseStartTime;

  /// Absolute time when the countdown should hit zero.
  DateTime? _phaseTargetTime;

  /// Cached remaining seconds when paused (so we can reconstruct target on resume).
  int _pausedRemainingSeconds = 0;

  // ─── Durations (seconds) ─────────────────────────────────────
  late final int focusDuration;
  static const int shortBreakDuration = 5 * 60; // 300s
  static const int longBreakDuration = 15 * 60; // 900s
  static const int sessionsBeforeLongBreak = 4;

  FocusTimerCubit({
    required FocusSessionRepository repository,
    int? taskId,
    int totalSessions = 4,
    int focusDurationMinutes = 25,
  })  : _repository = repository,
        _taskId = taskId,
        focusDuration = focusDurationMinutes * 60,
        super(FocusTimerState(
          totalSessions: totalSessions,
          totalSeconds: focusDurationMinutes * 60,
          remainingSeconds: focusDurationMinutes * 60,
          customFocusDurationMinutes: focusDurationMinutes,
        )) {
    WidgetsBinding.instance.addObserver(this);
  }

  // ─── Public API ──────────────────────────────────────────────

  /// Set custom focus duration (only when timer hasn't started).
  void setCustomDuration(int minutes) {
    if (state.status != TimerStatus.initial) return;
    final seconds = minutes * 60;
    emit(state.copyWith(
      totalSeconds: seconds,
      remainingSeconds: seconds,
      customFocusDurationMinutes: minutes,
    ));
  }

  /// Start the timer from the initial state.
  /// Creates a local session record and begins the countdown.
  Future<void> startTimer() async {
    if (state.status == TimerStatus.running) return;

    // Create a local session record
    final result = await _repository.startSession(
      taskId: _taskId,
      phase: _phaseString(state.phase),
      sessionNumber: state.currentSession,
    );

    int? localId;
    result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
      (session) {
        localId = session.id;
      },
    );

    _phaseStartTime = DateTime.now();
    _phaseTargetTime =
        _phaseStartTime!.add(Duration(seconds: state.remainingSeconds));

    emit(state.copyWith(
      status: TimerStatus.running,
      localSessionId: localId,
      clearError: true,
    ));

    _startPeriodicTimer();
  }

  /// Pause the countdown, preserving remaining time.
  void pauseTimer() {
    if (state.status != TimerStatus.running) return;

    _timer?.cancel();
    _pausedRemainingSeconds =
        max(0, _phaseTargetTime!.difference(DateTime.now()).inSeconds);

    // Accumulate focus time for the elapsed portion of this running segment
    if (state.phase == TimerPhase.focus && _phaseStartTime != null) {
      final elapsed = DateTime.now().difference(_phaseStartTime!).inSeconds;
      emit(state.copyWith(
        status: TimerStatus.paused,
        remainingSeconds: _pausedRemainingSeconds,
        totalFocusedSeconds: state.totalFocusedSeconds + elapsed,
      ));
      // Reset phase start so we don't double-count when resuming
      _phaseStartTime = null;
    } else {
      emit(state.copyWith(
        status: TimerStatus.paused,
        remainingSeconds: _pausedRemainingSeconds,
      ));
    }
  }

  /// Resume from paused state.
  void resumeTimer() {
    if (state.status != TimerStatus.paused) return;

    _phaseStartTime = DateTime.now();
    _phaseTargetTime =
        _phaseStartTime!.add(Duration(seconds: _pausedRemainingSeconds));

    emit(state.copyWith(status: TimerStatus.running));
    _startPeriodicTimer();
  }

  /// Skip to the next phase (the "..." button).
  void skipPhase() {
    _timer?.cancel();

    // If currently in a focus phase, save the time spent so far
    if (state.phase == TimerPhase.focus && _phaseStartTime != null) {
      final elapsed = DateTime.now().difference(_phaseStartTime!).inSeconds;
      emit(state.copyWith(
        totalFocusedSeconds: state.totalFocusedSeconds + elapsed,
      ));
    }

    // End the current session in the repo
    _endCurrentSession();

    _transitionToNextPhase();
  }

  // ─── Distractions ─────────────────────────────────────────

  /// Add a new distraction to the parking lot.
  void addDistraction(String text) {
    if (text.trim().isEmpty) return;
    final updated = [...state.distractions, DistractionItem(text: text.trim())];
    emit(state.copyWith(distractions: updated));
  }

  /// Toggle done/undone state of a distraction.
  void toggleDistraction(String id) {
    final updated = state.distractions.map((d) {
      if (d.id == id) return d.copyWith(isDone: !d.isDone);
      return d;
    }).toList();
    emit(state.copyWith(distractions: updated));
  }

  /// Remove a distraction by ID.
  void removeDistraction(String id) {
    final updated = state.distractions.where((d) => d.id != id).toList();
    emit(state.copyWith(distractions: updated));
  }

  /// Finish the focus task early — stop timer, record actual time, mark finished.
  Future<void> finishTaskEarly() async {
    if (state.status != TimerStatus.running &&
        state.status != TimerStatus.paused) return;

    _timer?.cancel();

    int actualFocusedThisPhase = 0;
    if (state.phase == TimerPhase.focus && _phaseStartTime != null) {
      actualFocusedThisPhase =
          DateTime.now().difference(_phaseStartTime!).inSeconds;
    }

    final totalFocused = state.totalFocusedSeconds + actualFocusedThisPhase;

    // End the session in the repository with actual duration
    await _endCurrentSession(durationOverride: actualFocusedThisPhase);

    emit(state.copyWith(
      status: TimerStatus.finished,
      totalFocusedSeconds: totalFocused,
      remainingSeconds: 0,
      clearDistractions: true,
    ));
  }

  /// End the entire Pomodoro session and clean up.
  Future<void> endSession() async {
    _timer?.cancel();

    int additionalFocused = 0;
    if (state.status == TimerStatus.running &&
        state.phase == TimerPhase.focus &&
        _phaseStartTime != null) {
      additionalFocused =
          DateTime.now().difference(_phaseStartTime!).inSeconds;
    }

    await _endCurrentSession(durationOverride: additionalFocused);

    emit(state.copyWith(
      status: TimerStatus.finished,
      totalFocusedSeconds: state.totalFocusedSeconds + additionalFocused,
      remainingSeconds: 0,
      clearDistractions: true,
    ));
  }

  // ─── App Lifecycle ───────────────────────────────────────────

  @override
  void didChangeAppLifecycleState(AppLifecycleState appLifecycleState) {
    if (appLifecycleState == AppLifecycleState.resumed) {
      _onAppResumed();
    }
  }

  void _onAppResumed() {
    if (state.status != TimerStatus.running || _phaseTargetTime == null) return;

    // Recalculate remaining from DateTime.now() — this is the key to background accuracy
    final now = DateTime.now();
    final remaining = _phaseTargetTime!.difference(now).inSeconds;

    if (remaining <= 0) {
      // Timer expired while backgrounded — handle phase transition
      _timer?.cancel();

      // Accumulate focus time for the full phase
      if (state.phase == TimerPhase.focus) {
        final phaseDuration = state.totalSeconds;
        emit(state.copyWith(
          totalFocusedSeconds: state.totalFocusedSeconds + phaseDuration,
          remainingSeconds: 0,
        ));
      } else {
        emit(state.copyWith(remainingSeconds: 0));
      }

      _endCurrentSession();
      _transitionToNextPhase();
    } else {
      // Timer still running — just update the display
      emit(state.copyWith(remainingSeconds: remaining));
    }
  }

  // ─── Internal Timer Mechanics ────────────────────────────────

  void _startPeriodicTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_phaseTargetTime == null) return;

    final now = DateTime.now();
    final remaining = max(0, _phaseTargetTime!.difference(now).inSeconds);

    if (remaining <= 0) {
      _timer?.cancel();

      // Play appropriate sound based on the phase that just ended
      if (state.phase == TimerPhase.focus) {
        _soundService.playFocusEndSound();
        emit(state.copyWith(
          remainingSeconds: 0,
          totalFocusedSeconds: state.totalFocusedSeconds + state.totalSeconds,
        ));
      } else {
        _soundService.playBreakEndSound();
        emit(state.copyWith(remainingSeconds: 0));
      }

      _endCurrentSession();
      _transitionToNextPhase();
    } else {
      emit(state.copyWith(remainingSeconds: remaining));
    }
  }

  void _transitionToNextPhase() {
    final currentPhase = state.phase;
    final currentSession = state.currentSession;

    TimerPhase nextPhase;
    int nextSession = currentSession;
    int nextDuration;

    if (currentPhase == TimerPhase.focus) {
      // After focus → check if we need a long break
      if (currentSession % sessionsBeforeLongBreak == 0) {
        nextPhase = TimerPhase.longBreak;
        nextDuration = longBreakDuration;
      } else {
        nextPhase = TimerPhase.shortBreak;
        nextDuration = shortBreakDuration;
      }
    } else {
      // After any break → start next focus session
      nextPhase = TimerPhase.focus;
      nextSession = currentSession + 1;
      nextDuration = state.customFocusDurationMinutes * 60;
    }

    // Don't auto-start — wait for user to tap "Start Break" / "Start to Focus"
    _phaseStartTime = null;
    _phaseTargetTime = null;

    emit(state.copyWith(
      phase: nextPhase,
      status: TimerStatus.initial,
      totalSeconds: nextDuration,
      remainingSeconds: nextDuration,
      currentSession: nextSession,
      clearSessionId: true,
    ));
  }

  Future<void> _createSessionForCurrentPhase(
      TimerPhase phase, int session) async {
    final result = await _repository.startSession(
      taskId: _taskId,
      phase: _phaseString(phase),
      sessionNumber: session,
    );

    result.fold(
      (_) {}, // Silently handle errors
      (localSession) =>
          emit(state.copyWith(localSessionId: localSession.id)),
    );
  }

  Future<void> _endCurrentSession({int? durationOverride}) async {
    final sessionId = state.localSessionId;
    if (sessionId == null) return;

    final duration = durationOverride ?? state.totalSeconds;
    await _repository.endSession(sessionId, duration);
  }

  String _phaseString(TimerPhase phase) {
    switch (phase) {
      case TimerPhase.focus:
        return 'focus';
      case TimerPhase.shortBreak:
        return 'shortBreak';
      case TimerPhase.longBreak:
        return 'longBreak';
    }
  }

  // ─── Cleanup ─────────────────────────────────────────────────

  @override
  Future<void> close() {
    _timer?.cancel();
    _soundService.dispose();
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
